<div align="center">

<h1>picorv32</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-verilog-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>YosysHQ's size-optimised RV32 core, taken as a black box.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>maskedIrq</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter maskedIrq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>latchedIrq</code></small></td><td align="center" valign="middle"><small><code>4294967295</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter latchedIrq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>progaddrReset</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter progaddrReset</small></td></tr>
<tr><td align="center" valign="middle"><small><code>progaddrIrq</code></small></td><td align="center" valign="middle"><small><code>16</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter progaddrIrq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>stackaddr</code></small></td><td align="center" valign="middle"><small><code>4294967295</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter stackaddr</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableCounters</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableCounters</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableCounters64</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableCounters64</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableRegs1631</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableRegs1631</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableRegsDualport</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableRegsDualport</small></td></tr>
<tr><td align="center" valign="middle"><small><code>twoStageShift</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle twoStageShift</small></td></tr>
<tr><td align="center" valign="middle"><small><code>barrelShifter</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle barrelShifter</small></td></tr>
<tr><td align="center" valign="middle"><small><code>twoCycleCompare</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle twoCycleCompare</small></td></tr>
<tr><td align="center" valign="middle"><small><code>twoCycleAlu</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle twoCycleAlu</small></td></tr>
<tr><td align="center" valign="middle"><small><code>compressedIsa</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle compressedIsa</small></td></tr>
<tr><td align="center" valign="middle"><small><code>catchMisalign</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle catchMisalign</small></td></tr>
<tr><td align="center" valign="middle"><small><code>catchIllinsn</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle catchIllinsn</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enablePcpi</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enablePcpi</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableMul</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableMul</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableFastMul</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableFastMul</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableDiv</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableDiv</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableIrq</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableIrq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableIrqQregs</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableIrqQregs</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableIrqTimer</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableIrqTimer</small></td></tr>
<tr><td align="center" valign="middle"><small><code>enableTrace</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle enableTrace</small></td></tr>
<tr><td align="center" valign="middle"><small><code>regsInitZero</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle regsInitZero</small></td></tr>
</table>
</div>

<hr>

<h3>Usage</h3>

```console
$ ran lint picorv32
$ ran test picorv32
$ ran export picorv32 -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
