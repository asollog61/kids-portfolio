@echo off
rem ONE-OFF: strips every old copy of prices_dividends_adjusted.xlsx out of the
rem repo history (local + GitHub). The workbook on this PC is not touched.
cd /d "%~dp0"

echo This rewrites the kids-portfolio history on GitHub (force push) to drop
echo all old copies of the 85 MB price workbook. Ctrl+C to cancel, or
pause

set "PY=python"
if exist "%~dp0..\..\venv\Scripts\python.exe" set "PY=%~dp0..\..\venv\Scripts\python.exe"
"%PY%" -m pip install --quiet git-filter-repo pandas pyarrow openpyxl || goto :fail

echo [1/5] Building slim Parquet data...
"%PY%" build_web_data.py || goto :fail

echo [2/5] Committing the new setup...
git rm --cached --quiet data/prices_dividends_adjusted.xlsx
git add -A
git commit -m "Ship slim Parquet price data instead of the 85 MB workbook"

echo [3/5] Removing the workbook from all history...
"%PY%" -m git_filter_repo --invert-paths --path data/prices_dividends_adjusted.xlsx --force || goto :fail

echo [4/5] Force-pushing cleaned history to GitHub...
git remote add origin https://github.com/asollog61/kids-portfolio.git 2>nul
git push --force -u origin main || goto :fail

echo [5/5] Freeing local disk space...
git reflog expire --expire=now --all
git gc --prune=now
git count-objects -vH
echo.
echo Done! Streamlit Cloud will redeploy in ~1 minute. You can delete this .bat.
pause
exit /b 0

:fail
echo.
echo Something failed above - stopped before anything else ran.
pause
exit /b 1
