@echo off
setlocal
set "LAZ_BIN=%~1"
set "FPC_BINARY=%~2"
if not defined FPC_BINARY set "FPC_BINARY=%FPC%"
if not defined LAZ_BIN set "LAZ_BIN=%LAZARUS_HOME%"
if not exist "%LAZ_BIN%\lazbuild.exe" (
  echo Usage: build.cmd "C:\lazarus"
  exit /b 1
)
pushd "%~dp0" || exit /b 1
set "LCL_CONFIG=%CD%\.lazarus-config"
call :Build --add-package-link prntoolruntime.lpk
if errorlevel 1 goto failed
call :Build --add-package-link prntooldesign.lpk
if errorlevel 1 goto failed
call :Build -B prntoolruntime.lpk
if errorlevel 1 goto failed
call :Build -B prntooldesign.lpk
if errorlevel 1 goto failed
call :Build -B tests\core_checks.lpi
if errorlevel 1 goto failed
call :Build -B tests\render_checks.lpi
if errorlevel 1 goto failed
call :Build -B examples\prntool_demo.lpi
if errorlevel 1 goto failed
echo Build completed. Execute core_checks and render_checks in the target build folder.
popd
exit /b 0
:failed
popd
exit /b 1
:Build
if defined FPC_BINARY (
  "%LAZ_BIN%\lazbuild.exe" "--pcp=%LCL_CONFIG%" "--lazarusdir=%LAZ_BIN%" "--compiler=%FPC_BINARY%" --ws=win32 %*
) else (
  "%LAZ_BIN%\lazbuild.exe" "--pcp=%LCL_CONFIG%" "--lazarusdir=%LAZ_BIN%" --ws=win32 %*
)
exit /b %ERRORLEVEL%
