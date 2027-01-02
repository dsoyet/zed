param([int]$Jobs=6)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $env:ZED_UPDATE_EXPLANATION='This Zed fork is updated through Scoop: scoop update dev/zed'
    $env:RELEASE_VERSION='1.33.0'
    $env:CARGO_PROFILE_RELEASE_LTO='false'
    $env:CARGO_PROFILE_RELEASE_DEBUG='0'
    $env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS='16'
    $env:CARGO_INCREMENTAL='0'
    $env:ZED_COMMIT_SHA=(git rev-parse HEAD).Trim()
    if($LASTEXITCODE -ne 0){throw 'Cannot determine commit'}
    $about = & cargo about --version 2>$null
    if($LASTEXITCODE -ne 0 -or $about -notmatch 'cargo-about 0\.8\.2'){
        & cargo install --locked cargo-about --version 0.8.2
        if($LASTEXITCODE -ne 0){throw 'cargo-about installation failed'}
    }
    & "$PSScriptRoot\generate-licenses.ps1"
    if(-not (Test-Path "$root\assets\licenses.md") -or (Get-Item "$root\assets\licenses.md").Length -lt 10000){throw 'Generated license notices missing or unexpectedly small'}
    & cargo build --locked --release --package zed --package cli -j $Jobs
    if($LASTEXITCODE -ne 0){throw 'Release build failed'}
    $target = if($env:CARGO_TARGET_DIR){$env:CARGO_TARGET_DIR}else{Join-Path $root 'target'}
    Write-Output "Release output: $target\release"
} finally { Pop-Location }