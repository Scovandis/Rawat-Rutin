# RawatRutin — One-Command Verification Gate (Definition of Done)
# Menjalankan: flutter gen-l10n -> cek kamus l10n -> flutter analyze -> flutter test
# Cara pakai: powershell -ExecutionPolicy Bypass -File .\tool\verify.ps1

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot

try {
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host " [1/4] Generating localizations (gen-l10n)" -ForegroundColor Cyan
    Write-Host "==========================================" -ForegroundColor Cyan
    flutter gen-l10n
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] flutter gen-l10n gagal dijalankan." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "`n==========================================" -ForegroundColor Cyan
    Write-Host " [2/4] Checking untranslated messages" -ForegroundColor Cyan
    Write-Host "==========================================" -ForegroundColor Cyan
    $untranslatedPath = Join-Path $repoRoot "lib\l10n\untranslated.json"
    if (Test-Path $untranslatedPath) {
        $rawContent = (Get-Content $untranslatedPath -Raw).Trim()
        if ($rawContent -ne "{}" -and $rawContent -ne "") {
            Write-Host "[FAIL] Masih ada key lokalisasi yang belum diterjemahkan di lib/l10n/untranslated.json:" -ForegroundColor Red
            Write-Host $rawContent -ForegroundColor Yellow
            exit 1
        }
    }
    Write-Host "Semua kamus lokalisasi lengkap (0 untranslated keys)." -ForegroundColor Green

    Write-Host "`n==========================================" -ForegroundColor Cyan
    Write-Host " [3/4] Running strict static analysis" -ForegroundColor Cyan
    Write-Host "==========================================" -ForegroundColor Cyan
    flutter analyze
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] flutter analyze menemukan masalah." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "`n==========================================" -ForegroundColor Cyan
    Write-Host " [4/4] Running automated test suite" -ForegroundColor Cyan
    Write-Host "==========================================" -ForegroundColor Cyan
    flutter test
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] flutter test gagal." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "`n==========================================" -ForegroundColor Green
    Write-Host " [PASS] Semua Quality Gate lolos! Siap commit." -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green
    exit 0
}
finally {
    Pop-Location
}
