[CmdletBinding()]
param(
    [ValidateSet("stable", "insiders", "codium")]
    [string]$Product = "stable",

    [string]$Cli,

    [string]$UserDataDir
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot

function Test-Platform {
    param([string]$Name)

    $platform = [System.Runtime.InteropServices.OSPlatform]::$Name
    [System.Runtime.InteropServices.RuntimeInformation]::IsOSPlatform($platform)
}

function Get-DefaultCli {
    switch ($Product) {
        "stable" { "code" }
        "insiders" { "code-insiders" }
        "codium" { "codium" }
    }
}

function Get-DefaultUserDataDir {
    if (Test-Platform "Windows") {
        if ([string]::IsNullOrWhiteSpace($env:APPDATA)) {
            throw "APPDATA is not set."
        }

        switch ($Product) {
            "stable" { return Join-Path $env:APPDATA "Code\User" }
            "insiders" { return Join-Path $env:APPDATA "Code - Insiders\User" }
            "codium" { return Join-Path $env:APPDATA "VSCodium\User" }
        }
    }

    if (Test-Platform "OSX") {
        switch ($Product) {
            "stable" { return Join-Path $HOME "Library/Application Support/Code/User" }
            "insiders" { return Join-Path $HOME "Library/Application Support/Code - Insiders/User" }
            "codium" { return Join-Path $HOME "Library/Application Support/VSCodium/User" }
        }
    }

    switch ($Product) {
        "stable" { return Join-Path $HOME ".config/Code/User" }
        "insiders" { return Join-Path $HOME ".config/Code - Insiders/User" }
        "codium" { return Join-Path $HOME ".config/VSCodium/User" }
    }
}

if ([string]::IsNullOrWhiteSpace($Cli)) {
    $Cli = Get-DefaultCli
}

if ([string]::IsNullOrWhiteSpace($UserDataDir)) {
    $UserDataDir = Get-DefaultUserDataDir
}

$userDir = [System.IO.Path]::GetFullPath($UserDataDir)
New-Item -ItemType Directory -Path $userDir -Force | Out-Null

$stamp = Get-Date -Format "yyyyMMddHHmmss"

foreach ($name in @("settings.json", "keybindings.json")) {
    $source = Join-Path $repoRoot $name
    $target = Join-Path $userDir $name

    if (Test-Path -LiteralPath $target) {
        Copy-Item -LiteralPath $target -Destination "$target.bak.$stamp" -Force
    }

    Copy-Item -LiteralPath $source -Destination $target -Force
    Write-Host "Installed $name to $target"
}

$extensionsPath = Join-Path $repoRoot "extensions.txt"

if (Test-Path -LiteralPath $extensionsPath) {
    foreach ($line in Get-Content -LiteralPath $extensionsPath) {
        $extension = $line.Trim()

        if ($extension.Length -eq 0 -or $extension.StartsWith("#")) {
            continue
        }

        Write-Host "Installing $extension"
        & $Cli --install-extension $extension

        if ($LASTEXITCODE -ne 0) {
            throw "Extension install failed: $extension"
        }
    }
}
