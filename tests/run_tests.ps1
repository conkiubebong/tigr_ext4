# Runs every test of tigr_ext4 from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH]
# The on-disk tests need tigr_fs and tigr_win32; they are installed into a scratch project.
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path ([IO.Path]::GetTempPath()) ('tigr_ext4-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $out | Out-Null
$failed = 0

# In-memory API: runs in the interpreter.
foreach ($name in 'test_ext4', 'test_writer') {
    & $Daomai run --path $root --path $PSScriptRoot (Join-Path $PSScriptRoot "$name.tg")
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $name"; $failed++ }
}

# On-disk API: needs the file system module and a native build.
Push-Location $out
try {
    & $Daomai install tigr_fs-0.2.2
    & $Daomai install tigr_win32-0.2.2
    if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED installing dependencies'; $failed++ }
    else {
        foreach ($name in 'test_files', 'test_pack', 'test_features') {
            $exe = Join-Path $out "$name.exe"
            & $Daomai build (Join-Path $PSScriptRoot "$name.tg") --path $root --path $PSScriptRoot --path (Join-Path $out 'modules\tigr_fs') --path (Join-Path $out 'modules\tigr_win32') --target=windows -o $exe
            if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $name (build)"; $failed++ }
            else {
                & $exe
                if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $name (exit $LASTEXITCODE)"; $failed++ }
            }
        }
    }
} finally { Pop-Location }

Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed step(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0
