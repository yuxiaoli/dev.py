# scripts/setup_dev_tools.ps1

$apps = @("pyenv", "uv", "ruff")
$failed = $false

function Test-Command ($cmd) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Write-Host "✅ $cmd is installed."
        return $true
    } else {
        Write-Host "❌ $cmd is NOT installed."
        return $false
    }
}

# 1. Setup Phase
Write-Host "--- Setup Phase ---"

# Check/Install pyenv
if (-not (Test-Command "pyenv")) {
    Write-Host "Installing pyenv..."
    # Installation logic for pyenv-win
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/pyenv-win/pyenv-win/master/pyenv-win/install-pyenv-win.ps1" -OutFile "$PSScriptRoot/install-pyenv-win.ps1"
        &"$PSScriptRoot/install-pyenv-win.ps1"
        Remove-Item "$PSScriptRoot/install-pyenv-win.ps1"
        # Refresh env vars for current session (approximate)
        $env:PATH = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")
    } catch {
        Write-Error "Failed to install pyenv: $_"
    }
}

# Check/Install uv
if (-not (Test-Command "uv")) {
    Write-Host "Installing uv..."
    try {
        irm https://astral.sh/uv/install.ps1 | iex
        # Refresh env vars
        $env:PATH = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")
    } catch {
        Write-Error "Failed to install uv: $_"
    }
}

# Check/Install ruff
if (-not (Test-Command "ruff")) {
    Write-Host "Installing ruff..."
    if (Test-Command "uv") {
        try {
            uv tool install ruff
            # Refresh env vars
            $env:PATH = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")
        } catch {
             Write-Error "Failed to install ruff: $_"
        }
    } else {
        Write-Host "Cannot install ruff because uv is missing."
        $failed = $true
    }
}

# 2. Verification Phase
Write-Host "`n--- Verification Phase ---"
foreach ($app in $apps) {
    if (Test-Command $app) {
        # Try running version command
        try {
            $version = & $app --version 2>&1
            Write-Host "  $app version: $version"
        } catch {
            Write-Host "  Warning: Could not get version for $app"
        }
    } else {
        Write-Host "  Failed to verify $app"
        $failed = $true
    }
}

if ($failed) {
    Write-Error "Setup failed for one or more applications."
    exit 1
} else {
    Write-Host "All applications are configured correctly."
    exit 0
}
