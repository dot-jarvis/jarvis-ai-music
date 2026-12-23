param(
    [string]$Lmms = (Join-Path $env:LOCALAPPDATA 'JARVIS-Music-DTM/LMMS/lmms.exe'),
    [string]$Build = (Join-Path $PSScriptRoot 'build'),
    [string]$AssetDirectory = '',
    [switch]$PrepareOnly
)
$ErrorActionPreference = 'Stop'
$Build = [IO.Path]::GetFullPath($Build)
if (-not $AssetDirectory) { $AssetDirectory = Join-Path $Build 'cc0' }
$AssetDirectory = [IO.Path]::GetFullPath($AssetDirectory)
New-Item -ItemType Directory -Path $Build, $AssetDirectory -Force | Out-Null
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'assets-manifest.json') -Raw | ConvertFrom-Json
foreach ($entry in $manifest) {
    $local = Join-Path $AssetDirectory $entry.local
    if (-not (Test-Path -LiteralPath $local)) {
        $escapedPath = ($entry.source.Split('/') | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/'
        $url = 'https://raw.githubusercontent.com/LMMS/assets/' + $entry.commit + '/' + $escapedPath
        Invoke-WebRequest -Uri $url -OutFile $local -TimeoutSec 60
    }
    $bytes = [IO.File]::ReadAllBytes($local)
    $header = [Text.Encoding]::ASCII.GetBytes('blob ' + $bytes.Length + [char]0)
    $blob = [Convert]::ToHexString([Security.Cryptography.SHA1]::HashData([byte[]]($header + $bytes))).ToLowerInvariant()
    if ($bytes.Length -ne $entry.size -or $blob -ne $entry.blob) { throw "Asset hash/size mismatch: $($entry.local)" }
}
$template = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'score.mmp') -Raw
[xml]$project = $template
$samplePath = $AssetDirectory.Replace('\','/')
foreach ($attribute in $project.SelectNodes('//@src')) {
    if ($attribute.Value.StartsWith('__ASSET_DIR__/')) {
        $attribute.Value = $attribute.Value.Replace('__ASSET_DIR__', $samplePath)
    }
}
$projectFile = Join-Path $Build 'copper-skylines.mmp'
$project.Save($projectFile)
Write-Output "Prepared editable LMMS project: $projectFile"
if ($PrepareOnly) { exit 0 }
if (-not (Test-Path -LiteralPath $Lmms)) { throw 'Specify the installed LMMS executable with -Lmms.' }
$audio = Join-Path $Build 'copper-skylines.wav'
if (Test-Path -LiteralPath $audio) { throw "Choose a fresh build directory before rendering." }
$config = Join-Path $Build 'lmmsrc.xml'
$argsArray = @('-c', ('"' + $config + '"'), 'render', ('"' + $projectFile + '"'), '-o', ('"' + $audio + '"'), '-f', 'wav', '-s', '44100', '-x', '2')
$p = Start-Process -FilePath $Lmms -ArgumentList $argsArray -WindowStyle Hidden -PassThru -Wait
if ($p.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $audio)) { throw "Render failed: exit $($p.ExitCode)" }
Write-Output "WAV (local build only): $audio"
