@echo off
cd /d "%~dp0"

rem Prefer the OpenClawAS venv if present, else python on PATH
set "PY=python"
if exist "%~dp0..\..\venv\Scripts\python.exe" set "PY=%~dp0..\..\venv\Scripts\python.exe"
"%PY%" -c "import pandas, pyarrow, openpyxl" 2>nul || "%PY%" -m pip install --quiet pandas pyarrow openpyxl

echo Building slim price data for the web app...
"%PY%" build_web_data.py
if errorlevel 1 (
  echo Data build FAILED - not pushing.
  pause
  exit /b 1
)

echo Pushing Kids Portfolio updates to GitHub...
git add -A
git commit -m "Update %date% %time%"
git push
echo.
echo Done! Streamlit Cloud will auto-redeploy in ~1 minute.
pause
