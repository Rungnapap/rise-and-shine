# Builds the file you upload to Google Play (docs/STORE_BUILD.md).
#   cd "C:\Digital Product\Rise and Shine App\app"; .\tool\build_store.ps1
# Before each upload, raise the number after "+" in pubspec.yaml (1.0.0+1 -> 1.0.1+2).

$ErrorActionPreference = 'Stop'
$app = Split-Path $PSScriptRoot -Parent
$keyFile = Join-Path $app 'android\key.properties'
if (-not (Test-Path $keyFile)) {
    Write-Host 'No android\key.properties: the upload key is not set up. See docs/STORE_BUILD.md.' -ForegroundColor Red
    exit 1
}

Push-Location $app
try {
    $version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value
    Write-Host "Building version $version for Google Play..."
    # The reviewer code for Google's app review (lib/features/unlock/review_code.dart).
    # The code lives only in the git-ignored file review_code.txt; the app gets its SHA-256.
    $defines = @()
    $codeFile = Join-Path $app 'review_code.txt'
    if (Test-Path $codeFile) {
        $code = ((Get-Content $codeFile -Raw) -replace '\s', '').ToUpperInvariant()
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($code)
        $hash = -join ([System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') })
        $defines += "--dart-define=REVIEW_CODE_SHA256=$hash"
        Write-Host 'Reviewer code: on (from review_code.txt).'
    } else {
        Write-Host 'Reviewer code: off (no review_code.txt).' -ForegroundColor Yellow
    }
    # No FAKE_STORE here: the store build uses the real Google Play payment.
    & C:\src\flutter\bin\flutter.bat build appbundle --release @defines
    # Flutter can report "failed to strip debug symbols" when Android's
    # command-line tools are missing, even though the file is fine. Check the file instead.
    $aab = Join-Path $app 'build\app\outputs\bundle\release\app-release.aab'
    if (-not (Test-Path $aab) -or (Get-Item $aab).LastWriteTime -lt (Get-Date).AddMinutes(-30)) {
        Write-Host 'The build did not make a new file.' -ForegroundColor Red
        exit 1
    }
    $signer = (& 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe' -printcert -jarfile $aab 2>&1 | Select-String 'Owner:' | Select-Object -First 1)
    $out = Join-Path (Split-Path $app -Parent) "store-upload\rise-and-shine-$($version.Replace('+', '-build')).aab"
    New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
    Copy-Item $aab $out -Force
    Write-Host "Done: $out" -ForegroundColor Green
    if ($signer) { Write-Host "Signed by: $($signer.Line.Trim())" }
} finally {
    Pop-Location
}
