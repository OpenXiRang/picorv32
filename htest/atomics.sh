#!/usr/bin/env bash
# picorv32a 的自检：htest/atomics/test.S 逐条核对原子指令，在测试台上跑两遍——预留记在核这一侧、预留在总线那一头。
# 再埋三处错，每处都要红：有符号的比较当成无符号的、总线没让写却不重来、条件写之后预留不清。
# 用法：atomics.sh <输出目录>
set -u
cd "$(dirname "$0")/.."
O=$(realpath -m "$1")
X=${CROSS:-riscv64-unknown-elf-}
mkdir -p "$O"
"${X}gcc" -march=rv32imac -mabi=ilp32 -nostdlib -Wl,-Ttext=0 -o "$O/test.elf" htest/atomics/test.S || exit 1
"${X}objcopy" -O binary "$O/test.elf" "$O/test.bin"
python3 - "$O/test.bin" "$O/test.hex" <<'EOF'
import pathlib, struct, sys
b = pathlib.Path(sys.argv[1]).read_bytes()
b += b"\0" * (-len(b) % 4)
pathlib.Path(sys.argv[2]).write_text("".join(f"{w:08x}\n" for (w,) in struct.iter_unpack("<I", b)))
EOF

# $1 是放 RTL 的目录，$2 是预留在哪一侧（1 核这一侧，0 总线那一头），$3 是结果文件
run() {
  iverilog -g2012 -P tb.LOCAL="$2" -o "$3.vvp" htest/atomics/tb.v "$1/picorv32a.v" "$1/picorv32_pcpi_atomics.v" \
    third_party/picorv32/picorv32.v 2> "$3.err" || { cat "$3.err"; return 1; }
  vvp -n "$3.vvp" +hex="$O/test.hex" > "$3" 2>&1
  grep -q '^PASS' "$3"
}

bad=0
for l in 1 0; do
  if run hwsrc $l "$O/clean$l.log"; then echo "预留在$([ $l = 1 ] && echo 核这一侧 || echo 总线那一头)：$(grep -a '^PASS' "$O/clean$l.log")"
  else
    echo "原样没过（LOCAL=$l）：$(tail -n 1 "$O/clean$l.log")"
    bad=1
  fi
done
[ $bad = 0 ] || exit 1

# 名字~sed 表达式~在哪种预留下跑
FAULTS='signed~s/\$signed(old) < \$signed(pcpi_rs2)/old < pcpi_rs2/~1
retry~s/st <= (LOCAL_RESERVATION || mem_exokay) ? DONE : IDLE;/st <= DONE;/~0
stale~/^            rsv_v <= 1.b0;$/d~1'
while IFS='~' read -r name expr l; do
  m=$O/mut-$name
  rm -rf "$m" && mkdir -p "$m"
  cp hwsrc/*.v "$m"/
  sed -i -e "$expr" "$m/picorv32_pcpi_atomics.v"
  if cmp -s "$m/picorv32_pcpi_atomics.v" hwsrc/picorv32_pcpi_atomics.v; then
    echo "$name 没埋上"
    bad=1
  elif run "$m" "$l" "$O/mut-$name.log"; then
    echo "$name 埋了错还是过"
    bad=1
  else
    echo "$name 红了：$(grep -a 'FAIL' "$O/mut-$name.log" | head -n 1)"
  fi
done <<< "$FAULTS"
[ $bad = 0 ] || { echo "有埋错没被抓到"; exit 1; }
echo "原子指令两种预留都过，三处埋错都红"
