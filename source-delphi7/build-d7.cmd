@echo off
setlocal
set "D7_BIN=%~1"
if not defined D7_BIN set "D7_BIN=%D7_HOME%\Bin"
if not exist "%D7_BIN%\dcc32.exe" (
  echo Usage: build-d7.cmd "E:\Program Files\Borland\Delphi7\Bin"
  echo Or set D7_HOME to your Delphi 7 installation directory.
  exit /b 1
)
set "PATH=%D7_BIN%;%PATH%"
pushd "%~dp0" || exit /b 1
if not exist build mkdir build
if exist "%D7_BIN%\brcc32.exe" (
  "%D7_BIN%\brcc32.exe" -foPT_PrintToolReg.dcr PT_PrintToolReg.rc
  if errorlevel 1 goto failed
) else (
  if not exist PT_PrintToolReg.dcr goto failed
)
"%D7_BIN%\dcc32.exe" -Q -B -Nbuild -Ebuild RegressionChecks.dpr
if errorlevel 1 goto failed
build\RegressionChecks.exe
if errorlevel 1 goto failed
"%D7_BIN%\dcc32.exe" -Q -B -Nbuild -LEbuild -LNbuild PRNToolsRuntimeD7.dpk
if errorlevel 1 goto failed
"%D7_BIN%\dcc32.exe" -Q -B -Nbuild -LEbuild -LNbuild -Ubuild PRNToolsDesignD7.dpk
if errorlevel 1 goto failed
"%D7_BIN%\dcc32.exe" -Q -Nbuild -Ebuild -Ubuild -LUrtl;vcl;vclx;vclsmp;PRNToolsRuntimeD7 PackageChecks.dpr
if errorlevel 1 goto failed
build\PackageChecks.exe
if errorlevel 1 goto failed
echo Delphi 7 build and checks completed successfully.
popd
exit /b 0
:failed
echo Delphi 7 build or checks failed.
popd
exit /b 1
