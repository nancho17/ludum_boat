# tests/run_tests.ps1 — wrapper de la tubería de tests de Basket Multi.
#
# Uso:  .\tests\run_tests.ps1            (import + tubería)
#       .\tests\run_tests.ps1 -NoImport  (solo tubería, corrida rápida)
#
# Salida: imprime TESTS PASSED (verde) o TESTS FAILED (rojo) al final.
# Exit code: 0 = todo pasó, 1 = hubo un FAIL, 2 = ni arrancó (godot/import).

param(
    [switch]$NoImport   # saltear el import (para corridas repetidas)
)

# Si godot no está en el PATH, poner acá el ejecutable completo:
$Godot = "godot"

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if (-not (Get-Command $Godot -ErrorAction SilentlyContinue)) {
    Write-Host "No encuentro '$Godot' en el PATH." -ForegroundColor Red
    exit 2
}

if (-not $NoImport) {
    Write-Host "== Import ==" -ForegroundColor Cyan
    $importOut = & $Godot --headless --path $projectRoot --import 2>&1
    if ($LASTEXITCODE -ne 0) {
        $importOut | ForEach-Object { Write-Host $_ }
        Write-Host "FALLO el import" -ForegroundColor Red
        exit 2
    }
}

Write-Host "== Tuberia de tests ==" -ForegroundColor Cyan
& $Godot --headless --path $projectRoot -s res://tests/run_tests.gd
$code = $LASTEXITCODE

Write-Host ""
if ($code -eq 0) {
    Write-Host "TESTS PASSED" -ForegroundColor Green
} else {
    Write-Host "TESTS FAILED" -ForegroundColor Red
}
exit $code
