@echo off
setlocal
set "VERSION=2026.1223.54"
set "ARCHIVE=uBOLite_%VERSION%.edge.zip"
set "EXPECTED_SHA256=AAFC18859C7945EB4D1C93D6833C2E8F97A9328867B6DC0105EFF4CD9235BEF7"
set "UBOL_ROOT=%LOCALAPPDATA%\HaulMP-Tablet-uBlock"
set "UBOL_EXTENSION=%UBOL_ROOT%\%VERSION%"
set "UBOL_KEY=HKCU\Software\Policies\Microsoft\Edge\WebView2\AdditionalBrowserArguments"
set "UBOL_MACHINE_KEY=HKLM\Software\Policies\Microsoft\Edge\WebView2\AdditionalBrowserArguments"

if /i "%~1"=="status" goto status
if /i "%~1"=="remove" goto remove
if /i not "%~1"=="install" exit /b 2
if not exist "%LOCALAPPDATA%\HaulMP\HaulMP.exe" (
    echo HaulMP was not found for this Windows account.
    exit /b 1
)

call :validate_policies
if errorlevel 1 exit /b 1
if not exist "%UBOL_EXTENSION%\manifest.json" (
    call :install_extension
    if errorlevel 1 exit /b 1
)

set "ADDED_ACCOUNTS="
call :check HaulMP.Accounts.exe
if errorlevel 2 (
    call :set HaulMP.Accounts.exe
    if errorlevel 1 goto registry_error
    set "ADDED_ACCOUNTS=1"
)

call :check HaulMP.Tablet.exe
if errorlevel 2 (
    call :set HaulMP.Tablet.exe
    if errorlevel 1 (
        if defined ADDED_ACCOUNTS reg delete "%UBOL_KEY%" /v HaulMP.Accounts.exe /f >nul
        goto registry_error
    )
)

echo Installed. Close ETS2 and HaulMP, then use your usual HaulMP shortcut.
exit /b 0

:remove
powershell.exe -NoProfile -Command "if (Get-Process -Name eurotrucks2,HaulMP,HaulMP.Launcher,HaulMP.Tablet,HaulMP.Accounts -ErrorAction SilentlyContinue) { Write-Host 'Close ETS2 and HaulMP before uninstalling.'; exit 1 }; exit 0"
if errorlevel 1 exit /b 1
call :remove_one HaulMP.Accounts.exe
if errorlevel 1 goto registry_error
call :remove_one HaulMP.Tablet.exe
if errorlevel 1 goto registry_error
call :remove_extension
if errorlevel 1 exit /b 1
echo Removed the startup options and the installed extension files.
exit /b 0

:status
for %%H in (HaulMP.Accounts.exe HaulMP.Tablet.exe) do call :show_status %%H
if exist "%UBOL_EXTENSION%\manifest.json" echo Extension files: present
exit /b 0

:validate_policies
powershell.exe -NoProfile -Command "$machine=Get-Item -LiteralPath ($env:UBOL_MACHINE_KEY.Replace('HKLM\','HKLM:\')) -ErrorAction SilentlyContinue; $user=Get-Item -LiteralPath ($env:UBOL_KEY.Replace('HKCU\','HKCU:\')) -ErrorAction SilentlyContinue; if ($machine) { foreach ($name in '*','HaulMP.Accounts.exe','HaulMP.Tablet.exe') { if ($machine.GetValueNames() -contains $name) { Write-Host ('A machine-wide WebView2 policy already exists for ' + $name); exit 1 } } }; if ($user -and ($user.GetValueNames() -contains '*')) { Write-Host 'This user already has a wildcard WebView2 policy.'; exit 1 }; exit 0"
if errorlevel 1 exit /b 1
for %%H in (HaulMP.Accounts.exe HaulMP.Tablet.exe) do (
    call :check %%H
    if errorlevel 3 exit /b 1
    if not errorlevel 2 if errorlevel 1 (
        echo A different WebView2 policy for %%H already exists.
        exit /b 1
    )
)
exit /b 0

:check
set "UBOL_HOST=%~1"
powershell.exe -NoProfile -Command "$keyPath=$env:UBOL_KEY.Replace('HKCU\','HKCU:\'); $key=Get-Item -LiteralPath $keyPath -ErrorAction SilentlyContinue; if (!$key) { exit 2 }; $value=$key.GetValue($env:UBOL_HOST,$null); if ($null -eq $value) { exit 2 }; $expected='--embedded-browser-webview-enable-extension --load-extension=' + [char]34 + $env:UBOL_EXTENSION + [char]34; if ($value -ceq $expected) { exit 0 }; exit 1"
exit /b %errorlevel%

:set
reg add "%UBOL_KEY%" /v "%~1" /t REG_SZ /d "--embedded-browser-webview-enable-extension --load-extension=\"%UBOL_EXTENSION%\"" /f >nul
exit /b %errorlevel%

:remove_one
call :check %~1
if errorlevel 1 exit /b 0
reg delete "%UBOL_KEY%" /v "%~1" /f >nul
exit /b %errorlevel%

:remove_extension
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $parent=(Resolve-Path -LiteralPath $env:LOCALAPPDATA).ProviderPath; $expected=Join-Path $parent 'HaulMP-Tablet-uBlock'; if ([IO.Path]::GetFullPath($env:UBOL_ROOT) -ine $expected) { throw 'Unexpected extension directory.' }; if (!(Test-Path -LiteralPath $expected)) { exit 0 }; $root=(Resolve-Path -LiteralPath $expected).ProviderPath; if ($root -ine $expected) { throw 'Unexpected extension directory.' }; foreach ($pair in @(@($env:UBOL_KEY,'HKCU\','HKCU:\'),@($env:UBOL_MACHINE_KEY,'HKLM\','HKLM:\'))) { $path=$pair[0].Replace($pair[1],$pair[2]); if (!(Test-Path -LiteralPath $path)) { continue }; $key=Get-Item -LiteralPath $path; foreach ($name in $key.GetValueNames()) { if (([string]$key.GetValue($name)).IndexOf($root,[StringComparison]::OrdinalIgnoreCase) -ge 0) { throw ('Extension files are still referenced by a WebView2 setting: ' + $name) } } }; $pending=New-Object 'System.Collections.Generic.Stack[string]'; $pending.Push($root); while ($pending.Count -gt 0) { $item=Get-Item -LiteralPath ($pending.Pop()) -Force; if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ('Unexpected link in the extension directory: ' + $item.FullName) }; if ($item.PSIsContainer) { foreach ($child in Get-ChildItem -LiteralPath $item.FullName -Force) { $pending.Push($child.FullName) } } }; Remove-Item -LiteralPath $root -Recurse -Force"
exit /b %errorlevel%

:show_status
call :check %~1
if errorlevel 2 (
    echo %~1: not configured
) else if errorlevel 1 (
    echo %~1: a different value is configured
) else (
    echo %~1: configured
)
exit /b 0

:install_extension
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $stage=Join-Path $env:UBOL_ROOT ([guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $stage -Force | Out-Null; try { $zip=Join-Path $stage $env:ARCHIVE; $url='https://github.com/uBlockOrigin/uBOL-home/releases/download/'+$env:VERSION+'/'+$env:ARCHIVE; Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip; if (([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([IO.File]::ReadAllBytes($zip))).Replace('-','')) -ne $env:EXPECTED_SHA256) { throw 'Extension archive SHA-256 mismatch.' }; $folder=Join-Path $stage 'extension'; Add-Type -AssemblyName System.IO.Compression.FileSystem; [IO.Compression.ZipFile]::ExtractToDirectory($zip,$folder); $manifest=Get-Content -LiteralPath (Join-Path $folder 'manifest.json') -Raw | ConvertFrom-Json; if ($manifest.version -ne $env:VERSION) { throw 'Unexpected extension version.' }; if (Test-Path -LiteralPath $env:UBOL_EXTENSION) { throw 'An incomplete extension directory already exists. Move it before reinstalling.' }; Move-Item -LiteralPath $folder -Destination $env:UBOL_EXTENSION } finally { $resolved=(Resolve-Path -LiteralPath $stage).Path; if ((Split-Path -Parent $resolved) -eq (Resolve-Path -LiteralPath $env:UBOL_ROOT).Path) { Remove-Item -LiteralPath $resolved -Recurse -Force } }"
exit /b %errorlevel%

:registry_error
echo Windows denied the registry change. Run the setup as administrator from your HaulMP account.
exit /b 1
