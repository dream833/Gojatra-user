# PowerShell equivalent of mera_push.sh
$ErrorActionPreference = "Stop"

Write-Host "-----------------------------------------"
Write-Host "   Git Push + Split APK Auto Version"
Write-Host "-----------------------------------------"


$APP_NAME = "GoJatra-User"

# Helper: Select from list using fzf if available, else numbered menu
function Select-Option {
    param(
        [string[]]$Items,
        [string]$Prompt,
        [string]$DefaultItem = ""
    )

    if ($Items.Count -eq 1 -and [string]::IsNullOrEmpty($DefaultItem)) {
        return $Items[0]
    }

    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $selected = $Items | fzf --prompt="$Prompt"
        if ([string]::IsNullOrWhiteSpace($selected) -and -not [string]::IsNullOrEmpty($DefaultItem)) {
            return $DefaultItem
        }
        return $selected
    }

    Write-Host ""
    for ($i = 0; $i -lt $Items.Count; $i++) {
        Write-Host ("  [{0}] {1}" -f ($i + 1), $Items[$i])
    }
    $choice = Read-Host "$Prompt"
    if ([string]::IsNullOrWhiteSpace($choice)) {
        if (-not [string]::IsNullOrEmpty($DefaultItem)) { return $DefaultItem }
        return $Items[0]
    }
    $idx = 0
    if ([int]::TryParse($choice, [ref]$idx) -and $idx -ge 1 -and $idx -le $Items.Count) {
        return $Items[$idx - 1]
    }
    return $choice
}

# =====================================
# CHECK GIT REPO
# =====================================
git rev-parse --is-inside-work-tree 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Not inside git repo" -ForegroundColor Red
    exit 1
}

# =====================================
# VERSION AUTO INCREMENT
# =====================================
$PUBSPEC = "pubspec.yaml"
if (-not (Test-Path $PUBSPEC)) {
    Write-Host "pubspec.yaml not found" -ForegroundColor Red
    exit 1
}

$pubspecLines = Get-Content $PUBSPEC
$versionLine = $pubspecLines | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
if (-not $versionLine) {
    Write-Host "version line not found in pubspec.yaml" -ForegroundColor Red
    exit 1
}

$currentVersion = ($versionLine -replace '^version:\s*', '').Trim()
$parts = $currentVersion -split '\+'
$versionName = $parts[0]
$buildNumber = if ($parts.Count -gt 1) { [int]$parts[1] } else { 0 }

$verParts = $versionName -split '\.'
$major = [int]$verParts[0]
$minor = [int]$verParts[1]
$patch = [int]$verParts[2] + 1
$buildNumber = if ($buildNumber -le 0) { 1 } else { $buildNumber + 1 }

$newVersion = "$major.$minor.$patch+$buildNumber"

Write-Host ""
Write-Host "Current Version : $currentVersion"
Write-Host "New Version     : $newVersion"

# =====================================
# UPDATE PUBSPEC VERSION
# =====================================
$updatedLines = $pubspecLines | ForEach-Object {
    if ($_ -match '^version:\s*') { "version: $newVersion" } else { $_ }
}
$updatedLines | Set-Content -Path $PUBSPEC -Encoding UTF8
Write-Host "pubspec.yaml updated" -ForegroundColor Green

$apkVersion = "$major.$minor.$patch"

# =====================================
# REMOTE
# =====================================
$remotes = @(git remote | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
if ($remotes.Count -eq 0) {
    $rname = Read-Host "Remote name (origin)"
    if ([string]::IsNullOrWhiteSpace($rname)) { $rname = "origin" }
    $rurl = Read-Host "Remote URL"
    git remote add $rname $rurl
    $remote = $rname
} else {
    $remote = Select-Option -Items $remotes -Prompt "Select remote (Enter = $($remotes[0])): " -DefaultItem $remotes[0]
}
Write-Host "Using remote: $remote"

# =====================================
# BRANCH
# =====================================
$branches = @(git branch 2>$null | ForEach-Object { $_.Substring(2).Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
if ($branches.Count -eq 0) {
    Write-Host "No branch exists" -ForegroundColor Yellow
    $branch = Read-Host "Create branch name (main)"
    if ([string]::IsNullOrWhiteSpace($branch)) { $branch = "main" }
    git checkout -b $branch
    Write-Host "Created branch: $branch"
} else {
    $current = (git rev-parse --abbrev-ref HEAD).Trim()
    Write-Host ""
    Write-Host "Current branch: $current"
    $branch = Select-Option -Items $branches -Prompt "Select branch (Enter = current): " -DefaultItem $current
    git checkout $branch
}
Write-Host "Using branch: $branch"

# =====================================
# COMMIT
# =====================================
Write-Host ""
$commit = Read-Host "Commit message"
if ([string]::IsNullOrWhiteSpace($commit)) {
    Write-Host "Commit message required" -ForegroundColor Red
    exit 1
}

$addTime = Read-Host "Add timestamp suffix? (Y/n)"
if ([string]::IsNullOrWhiteSpace($addTime)) { $addTime = "Y" }
if ($addTime -match '^[Yy]$') {
    $timeStr = Get-Date -Format "hh:mm:ss tt"
    $commit = "$commit | $timeStr"
}

# =====================================
# FLUTTER BUILD SPLIT APK
# =====================================
Write-Host ""
Write-Host "Cleaning project..."
flutter clean

Write-Host ""
Write-Host "Getting packages..."
flutter pub get

Write-Host ""
Write-Host "Building Split APK..."
flutter build apk --split-per-abi
if ($LASTEXITCODE -ne 0) {
    Write-Host "APK Build Failed" -ForegroundColor Red
    exit 1
}

# =====================================
# RENAME APK FILES
# =====================================
$APK_DIR = "build/app/outputs/flutter-apk"
Write-Host ""
Write-Host "Renaming APK files..."

$arm64Apk = Get-ChildItem -Path $APK_DIR -Filter "*arm64-v8a*.apk" -ErrorAction SilentlyContinue | Select-Object -First 1
$arm32Apk = Get-ChildItem -Path $APK_DIR -Filter "*armeabi-v7a*.apk" -ErrorAction SilentlyContinue | Select-Object -First 1

if ($arm64Apk) {
    $dest64 = Join-Path $APK_DIR "$APP_NAME-v$apkVersion-arm64.apk"
    Copy-Item $arm64Apk.FullName $dest64 -Force
    Write-Host "64-bit APK (New phones) : $APP_NAME-v$apkVersion-arm64.apk" -ForegroundColor Green
}

if ($arm32Apk) {
    $dest32 = Join-Path $APK_DIR "$APP_NAME-v$apkVersion-arm32.apk"
    Copy-Item $arm32Apk.FullName $dest32 -Force
    Write-Host "32-bit APK (Budget Redmi): $APP_NAME-v$apkVersion-arm32.apk" -ForegroundColor Green
}

# Build Universal APK
Write-Host ""
Write-Host "Building Universal APK (works on all devices)..."
flutter build apk --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "Universal APK Build Failed" -ForegroundColor Red
    exit 1
}

$universalSrc = Join-Path $APK_DIR "app-release.apk"
if (Test-Path $universalSrc) {
    Copy-Item $universalSrc (Join-Path $APK_DIR "$APP_NAME-v$apkVersion.apk") -Force
    Copy-Item $universalSrc (Join-Path $APK_DIR "$APP_NAME-v$apkVersion-universal.apk") -Force
    Write-Host "Universal APK (All phones): $APP_NAME-v$apkVersion.apk" -ForegroundColor Green
}

# =====================================
# GIT PUSH
# =====================================
git add .

git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
    Write-Host "Nothing to commit" -ForegroundColor Yellow
    exit 0
}

git commit -m "$commit"
git push -u $remote $branch

Write-Host ""
Write-Host "-----------------------------------------"
Write-Host "Code pushed -> $remote/$branch"
Write-Host "Split APK Build Complete"
Write-Host "Version: $newVersion"
Write-Host "APK Folder: $APK_DIR"
Write-Host "-----------------------------------------"
