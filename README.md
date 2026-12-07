<div align="center">

<h1>pinmux</h1>

<a href="https://github.com/Tape-Out/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v0.3-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BSV-4C6A92?style=flat-square">
<img alt="bus" src="https://img.shields.io/badge/bus-flat-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Pin multiplexing and pad control.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>pins</code></small></td><td align="center" valign="middle"><small><code>32</code></small></td><td align="center" valign="middle"><small><code>[1, 128]</code></small></td><td align="center" valign="middle"><small>Parameter pins</small></td></tr>
<tr><td align="center" valign="middle"><small><code>funcs</code></small></td><td align="center" valign="middle"><small><code>4</code></small></td><td align="center" valign="middle"><small><code>[2, 16]</code></small></td><td align="center" valign="middle"><small>Parameter funcs</small></td></tr>
<tr><td align="center" valign="middle"><small><code>padctl</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle padctl</small></td></tr>
<tr><td align="center" valign="middle"><small><code>lock</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle lock</small></td></tr>
</table>
</div>

<details>
<summary><sub>Register Map</sub></summary>

<br />

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Offset</small></th><th align="center" valign="middle"><small>Register</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>0x000</code></small></td><td align="center" valign="middle"><small><code>sel</code></small></td><td align="center" valign="middle"><small>function select per pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x400</code></small></td><td align="center" valign="middle"><small><code>pad</code></small></td><td align="center" valign="middle"><small>pad control per pin, mirrors what the PBMUX cell offers</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x800</code></small></td><td align="center" valign="middle"><small><code>lock_key</code></small></td><td align="center" valign="middle"><small>write lock key (PINL=lock, PINU=unlock, PINP=permanent lock)</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x804</code></small></td><td align="center" valign="middle"><small><code>lock_sts</code></small></td><td align="center" valign="middle"><small>write lock status</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0xFF4</code></small></td><td align="center" valign="middle"><small><code>arch_id</code></small></td><td align="center" valign="middle"><small>architecture identifier</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0xFF8</code></small></td><td align="center" valign="middle"><small><code>cap</code></small></td><td align="center" valign="middle"><small>hardware capability mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0xFFC</code></small></td><td align="center" valign="middle"><small><code>version</code></small></td><td align="center" valign="middle"><small>IP revision identifier</small></td></tr>
</table>
</div>

</details>

<hr>

<h3>Usage</h3>

```console
$ ran lint pinmux
$ ran test pinmux
$ ran export pinmux -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
