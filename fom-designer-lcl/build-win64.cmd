@echo off
setlocal
set "LAZ_BIN=%~1"
set "FPC_BINARY=%~2"
if not defined FPC_BINARY set "FPC_BINARY=%FPC%"
if not defined LAZ_BIN set "LAZ_BIN=%LAZARUS_HOME%"
if not exist "%LAZ_BIN%\lazbuild.exe" (
  echo Usage: build-win64.cmd "C:\lazarus" "C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe"
  exit /b 1
)
pushd "%~dp0" || exit /b 1
set "LCL_CONFIG=%CD%\.lazarus-config-win64"
call :Build --add-package-link ..\source-lcl\prntoolruntime.lpk
if errorlevel 1 goto failed
call :Build FomDesignerLCL.lpi
if errorlevel 1 goto failed
call :Build ModelChecks.lpi
if errorlevel 1 goto failed
echo Build completed. Execute ModelChecks and FomDesignerLCL in the target build folder.
popd
exit /b 0
:failed
popd
exit /b 1
:Build
if defined FPC_BINARY (
  "%LAZ_BIN%\lazbuild.exe" "--pcp=%LCL_CONFIG%" "--lazarusdir=%LAZ_BIN%" "--compiler=%FPC_BINARY%" --cpu=x86_64 --os=win64 --ws=win32 %*
) else (
  "%LAZ_BIN%\lazbuild.exe" "--pcp=%LCL_CONFIG%" "--lazarusdir=%LAZ_BIN%" --cpu=x86_64 --os=win64 --ws=win32 %*
)
exit /b %ERRORLEVEL%
