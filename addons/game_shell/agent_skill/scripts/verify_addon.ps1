param(
    [string]$GodotExe = "f:\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
    [string]$ProjectPath = "f:\Godot\Projects\MenuManager"
)

Write-Host "[1/2] Importing project resources..." -ForegroundColor Cyan
& $GodotExe --headless --path $ProjectPath --import
if ($LASTEXITCODE -ne 0) {
    Write-Error "Godot headless import failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}

Write-Host "[2/2] Running automated GameShell test suite..." -ForegroundColor Cyan
& $GodotExe --headless --path $ProjectPath --script "res://tests/run_tests.gd"
if ($LASTEXITCODE -ne 0) {
    Write-Error "GameShell tests failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}

Write-Host "Verification completed cleanly." -ForegroundColor Green
exit 0
