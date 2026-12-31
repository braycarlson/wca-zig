# wca-zig

<p align="center">
    <em>A library for the Windows Core Audio API.</em>
</p>

<p align="center">
    <a href="build.zig.zon"><img alt="zig" src="https://img.shields.io/badge/zig-0.17.1%2B-blue.svg?style=flat-square"></a>
    <a href="build.zig"><img alt="platform" src="https://img.shields.io/badge/platform-windows-blue.svg?style=flat-square"></a>
    <a href="LICENSE"><img alt="license" src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square"></a>
</p>

<p align="center">
    <a href="examples"><strong>Examples</strong></a>
</p>

<br>

wca-zig wraps the COM interfaces of the Windows Core Audio API in Zig. The library provides device enumeration, endpoint and session volume, peak meters, shared-mode playback and capture, loopback capture and device notifications. The raw API requires verbose boilerplate, and its documentation assumes prior COM knowledge.
