@echo off
setlocal
set "D7_BIN=%~1"
if not defined D7_BIN set "D7_BIN=%D7_HOME%\Bin"
if not exist "%D7_BIN%\dcc32.exe" (
  echo Usage: build-d7.cmd "E:\Program Files\Borland\Delphi7\Bin"
  exit /b 1
)
pushd "%~dp0" || exit /b 1
if not exist build mkdir build
"%D7_BIN%\dcc32.exe" -Q -B -Nbuild -Ebuild -$R+ ModelChecks.dpr
if errorlevel 1 goto failed
build\ModelChecks.exe
if errorlevel 1 goto failed
"%D7_BIN%\dcc32.exe" -Q -B -U..\source-delphi7 -Nbuild -Ebuild FomDesignerD7.dpr
if errorlevel 1 goto failed
start "" /wait build\FomDesignerD7.exe --selftest "%CD%\examples\quickstart.fom"
if errorlevel 1 goto failed
type build\editor-selftest.log
echo Build and checks completed successfully.
popd
exit /b 0
:failed
echo Build or checks failed.
popd
exit /b 1
