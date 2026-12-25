param(
    [string]$Type = "patch",      # "patch", "minor", "major" ou une version ex: "0.2.0"
    [string]$Message = ""         # Message de commit optionnel
)

$ErrorActionPreference = "Stop"
$pubspecPath = "pubspec.yaml"

if (-not (Test-Path $pubspecPath)) {
    Write-Error "pubspec.yaml introuvable. Lance ce script depuis la racine du projet."
}

# 1. Lire la version actuelle dans pubspec.yaml
$content = Get-Content $pubspecPath -Raw
if ($content -notmatch '(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$') {
    Write-Error "Format de version invalide dans pubspec.yaml (attendu: version: X.Y.Z+N)."
}

$major = [int]$matches[1]
$minor = [int]$matches[2]
$patch = [int]$matches[3]
$build = [int]$matches[4]
$oldVersion = "$major.$minor.$patch+$build"

# 2. Calculer la nouvelle version
switch ($Type) {
    "major" { $major++; $minor = 0; $patch = 0 }
    "minor" { $minor++; $patch = 0 }
    "patch" { $patch++ }
    default {
        if ($Type -match '^(\d+)\.(\d+)\.(\d+)$') {
            $major = [int]$matches[1]
            $minor = [int]$matches[2]
            $patch = [int]$matches[3]
        } else {
            Write-Error "Paramètre invalide : utilise patch, minor, major ou X.Y.Z"
        }
    }
}
$build++
$newVersionName = "$major.$minor.$patch"
$newVersionFull = "$newVersionName+$build"
$tag = "v$newVersionName"

# 3. Modifier pubspec.yaml
$newContent = $content -replace '(?m)^version:\s*\d+\.\d+\.\d+\+\d+\s*$', "version: $newVersionFull"
Set-Content -Path $pubspecPath -Value $newContent -NoNewline
Write-Host "Version mise à jour : $oldVersion -> $newVersionFull" -ForegroundColor Green

# 4. Commit, Push et Tag (ce qui déclenche la Release GitHub Actions)
if ([string]::IsNullOrWhiteSpace($Message)) {
    $Message = "chore: release $tag"
}

git add .
git commit -m $Message
git push
git tag $tag
git push --tags

Write-Host "`nRelease $tag envoyée sur GitHub !" -ForegroundColor Cyan
Write-Host "Suivi du build : https://github.com/rakou-fr/galerie-inventaire/actions" -ForegroundColor Yellow