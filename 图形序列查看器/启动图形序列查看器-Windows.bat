@echo off
setlocal
set "APP_DIR=%~dp0"
set "PY_CHECK="
set "PY_GUI="
set "PY_ARGS="
set "IS_SMOKE="
if /I "%~1"=="--smoke-test" set "IS_SMOKE=1"

if exist "%APP_DIR%.venv\Scripts\python.exe" if exist "%APP_DIR%.venv\Scripts\pythonw.exe" (
    call :try_runtime "%APP_DIR%.venv\Scripts\python.exe" "%APP_DIR%.venv\Scripts\pythonw.exe" ""
    if defined PY_CHECK goto :selected
)

where python >nul 2>&1
if not errorlevel 1 (
    where pythonw >nul 2>&1
    if not errorlevel 1 (
        call :try_runtime "python" "pythonw" ""
        if defined PY_CHECK goto :selected
    )
)

where py >nul 2>&1
if not errorlevel 1 (
    where pyw >nul 2>&1
    if not errorlevel 1 (
        call :try_runtime "py" "pyw" "-3"
        if defined PY_CHECK goto :selected
    )
)

if defined IS_SMOKE goto :missing_dependency
echo [ERROR] Python 3.11 or newer with pythonw, Tkinter, and Pillow was not found.
echo Install Python from https://www.python.org/ and enable Add Python to PATH.
pause
exit /b 1

:try_runtime
set "CAND_CHECK=%~1"
set "CAND_GUI=%~2"
set "CAND_ARGS=%~3"
"%CAND_CHECK%" %CAND_ARGS% -c "import sys, tkinter; from PIL import Image; assert sys.version_info.__ge__((3, 11))" >nul 2>&1
if not errorlevel 1 (
    set "PY_CHECK=%CAND_CHECK%"
    set "PY_GUI=%CAND_GUI%"
    set "PY_ARGS=%CAND_ARGS%"
)
exit /b 0

:selected
if defined IS_SMOKE goto :smoke_test

start "" "%PY_GUI%" %PY_ARGS% "%APP_DIR%main.py" %*
exit /b 0

:smoke_test
"%PY_CHECK%" %PY_ARGS% "%APP_DIR%main.py" %*
exit /b %errorlevel%

:missing_dependency
echo [ERROR] Python 3.11+, Tkinter, or Pillow is unavailable.
if not defined IS_SMOKE pause
exit /b 1
