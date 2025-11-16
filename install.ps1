# Layrr Installer Script for Windows
# Usage: Invoke-WebRequest -Uri https://raw.githubusercontent.com/thetronjohnson/layrr/main/install.ps1 -OutFile install.ps1; .\install.ps1
# Or: iwr -useb https://layrr.dev/install.ps1 | iex

param(
    [string]$InstallDir = "$env:LOCALAPPDATA\Programs\layrr"
)

# Set error action preference
$ErrorActionPreference = "Stop"

# Colors for output
function Write-ColorOutput($ForegroundColor, $Message) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    Write-Output $Message
    $host.UI.RawUI.ForegroundColor = $fc
}

Write-Output ""
Write-ColorOutput Blue "┌──────────────────────────────────────┐"
Write-ColorOutput Blue "│                                      │"
Write-Output "│         LAYRR - Visual Editor        │"
Write-ColorOutput Blue "│                                      │"
Write-ColorOutput Blue "└──────────────────────────────────────┘"
Write-Output ""

# Detect architecture
$arch = $env:PROCESSOR_ARCHITECTURE
if ($arch -eq "AMD64") {
    $archName = "amd64"
    $archDisplay = "x64"
} elseif ($arch -eq "ARM64") {
    $archName = "arm64"
    $archDisplay = "ARM64"
} else {
    Write-ColorOutput Red "✗ Error: Unsupported architecture: $arch"
    exit 1
}

Write-ColorOutput Blue "ℹ Detected: Windows $archDisplay"
Write-Output ""

# GitHub repository
$repo = "thetronjohnson/layrr"
$binaryName = "layrr-windows-$archName.exe"

# Get latest release version
Write-ColorOutput Yellow "→ Fetching latest release..."
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest"
    $version = $release.tag_name
    Write-ColorOutput Green "✓ Latest version: $version"
} catch {
    Write-ColorOutput Red "✗ Failed to fetch latest version"
    Write-ColorOutput Yellow "  Tip: Check your internet connection or GitHub API limits"
    exit 1
}

# Download URL
$downloadUrl = "https://github.com/$repo/releases/download/$version/$binaryName"

# Create temp directory
$tempDir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([System.IO.Path]::GetRandomFileName()))

try {
    # Download binary
    Write-ColorOutput Yellow "→ Downloading layrr..."
    $tempBinary = Join-Path $tempDir "layrr.exe"

    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile $tempBinary
        Write-ColorOutput Green "✓ Downloaded"
    } catch {
        Write-ColorOutput Red "✗ Download failed"
        Write-ColorOutput Yellow "  Tried: $downloadUrl"
        exit 1
    }

    # Create install directory if it doesn't exist
    if (!(Test-Path $InstallDir)) {
        Write-ColorOutput Yellow "  Creating $InstallDir..."
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }

    # Install
    Write-ColorOutput Yellow "→ Installing to $InstallDir\layrr.exe..."
    Copy-Item $tempBinary -Destination "$InstallDir\layrr.exe" -Force
    Write-ColorOutput Green "✓ Installed"
    Write-Output ""

    # Add to PATH if not already there
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*$InstallDir*") {
        Write-ColorOutput Yellow "→ Adding to PATH..."
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$InstallDir", "User")
        Write-ColorOutput Green "✓ Added to PATH"
        Write-ColorOutput Yellow "  Note: You may need to restart your terminal for PATH changes to take effect"
    }

    Write-Output ""
    Write-ColorOutput Green "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-ColorOutput Green "✓ Layrr installed successfully!"
    Write-ColorOutput Green "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Output ""
    Write-ColorOutput Blue "Quick Start:"
    Write-Output "  1. Restart your terminal (to load PATH changes)"
    Write-Output "  2. Start your dev server (e.g., npm run dev)"
    Write-Output "  3. Run: layrr"
    Write-Output "  4. Open: http://localhost:9999"
    Write-Output ""
    Write-ColorOutput Yellow "Note: Layrr requires Claude Code to be installed"
    Write-ColorOutput Blue "      Get it from: https://docs.claude.com/claude-code"
    Write-Output ""

} finally {
    # Cleanup
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
