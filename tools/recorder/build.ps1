param(
    [Parameter(Mandatory=$true)][string]$Zig,
    [string]$Godot,
    [string]$OutputDirectory
)
$ErrorActionPreference="Stop"
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..\..")).Path
if(!$Godot){$Godot=Join-Path $project "tools\bin\godot\Godot_v4.8-stable_win64_console.exe"}
if(!$OutputDirectory){$OutputDirectory=Join-Path $project ("qa\recorder_"+[DateTime]::Now.ToString("yyyyMMddHHmmss"))}
$exe=(Resolve-Path -LiteralPath $Godot).Path
$cc=(Resolve-Path -LiteralPath $Zig).Path
if([string](& $cc version) -ne '0.13.0'){throw 'Use Zig 0.13.0 x64 for the verified build.'}
if(Test-Path -LiteralPath $OutputDirectory){throw 'Specify a new output directory.'}
$out=(New-Item -ItemType Directory -Path $OutputDirectory).FullName
$src=Join-Path $PSScriptRoot 'stream.c'
Push-Location -LiteralPath $out
try {
    & $exe --headless --dump-extension-api --dump-gdextension-interface
    if($LASTEXITCODE -ne 0){throw 'Engine headers unavailable.'}
    $version=(Get-Content -LiteralPath extension_api.json -Raw -Encoding UTF8 | ConvertFrom-Json).header
    if($version.version_major -ne 4 -or $version.version_minor -ne 8){throw 'Requires Godot 4.8.'}
    & $cc cc -std=c11 -O2 -shared -Wall -Werror -I. $src -s -o TestimonyFilm.x86_64.dll
    if($LASTEXITCODE -ne 0){throw 'Compilation failed.'}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "stream.gdextension") -Destination $out
    Get-FileHash -LiteralPath .\TestimonyFilm.x86_64.dll
} finally {
    Pop-Location
}

