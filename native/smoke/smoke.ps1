# Loads the built C library (sharplibm.dll / sharplibm.so) and calls a few
# exports through P/Invoke. CI runs it on each platform after the publish:
#
#   pwsh native/smoke/smoke.ps1 <path to sharplibm.dll or .so>
#
# The exit code is the result.

param([Parameter(Mandatory)] [string] $Library)

$ErrorActionPreference = 'Stop'
$lib = (Resolve-Path $Library).Path
Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public static class SharpLibmNative
{
    [DllImport(@"$lib")] public static extern double fmod(double x, double y);
    [DllImport(@"$lib")] public static extern double floor(double x);
    [DllImport(@"$lib")] public static extern double exp(double x);
    [DllImport(@"$lib")] public static extern double pow(double x, double y);
    [DllImport(@"$lib")] public static extern double sin(double x);
    [DllImport(@"$lib")] public static extern float expf(float x);
    [DllImport(@"$lib")] public static extern double j0(double x);
}
"@

$failures = 0
function Check([string] $what, [double] $got, [double] $want) {
    $ok = [BitConverter]::DoubleToInt64Bits($got) -eq [BitConverter]::DoubleToInt64Bits($want)
    Write-Host ("{0} {1} = {2:R} (want {3:R})" -f ($(if ($ok) { 'ok  ' } else { 'FAIL' })), $what, $got, $want)
    if (-not $ok) { $script:failures++ }
}

Check 'fmod(7.5, 2)' ([SharpLibmNative]::fmod(7.5, 2)) 1.5
Check 'floor(-0.5)'  ([SharpLibmNative]::floor(-0.5)) -1.0
Check 'exp(1)'       ([SharpLibmNative]::exp(1)) ([Math]::E)
Check 'pow(2, 0.5)'  ([SharpLibmNative]::pow(2, 0.5)) ([Math]::Sqrt(2))
Check 'sin(pi/6)'    ([SharpLibmNative]::sin([Math]::PI / 6)) 0.49999999999999994
Check 'expf(0)'      ([SharpLibmNative]::expf(0)) 1.0
Check 'j0(0)'        ([SharpLibmNative]::j0(0)) 1.0

exit $failures
