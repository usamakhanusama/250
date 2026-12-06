---

### **২. `PUSH_DAY7_TO_GITHUB_2.bat`** (উইন্ডোজের জন্য ব্যাচ ফাইল)
```bat
@echo off
REM SUST CSE 250 - Usama's Day 7 push script for Windows
REM Usage: double-click, or  PUSH_DAY7_TO_GITHUB.bat C:\path\to\proj250
setlocal
set "HERE=%~dp0"
set "REPO=%~1"
if "%REPO%"=="" set /p "REPO=Path to your cloned proj250 repository: "
cd /d "%REPO%" || (echo Folder not found & pause & exit /b 1)
if not exist ".git" (echo This is not the proj250 repository & pause & exit /b 1)
git diff --quiet || (echo You have uncommitted changes. Commit or stash them first. & pause & exit /b 1)
git diff --cached --quiet || (echo You have staged changes. Commit or stash them first. & pause & exit /b 1)

echo 1. Getting Afif's latest work from GitHub (main)...
git checkout main || goto fail
git pull origin main || goto fail
if not exist "backend\internal\classroom" (echo Afif's Day 7 is not on main yet. Ask Afif to push first. & pause & exit /b 1)

echo 2. Setting your Git name/email...
set "EMAIL="
set /p "EMAIL=Your GitHub email (press Enter for editingshop005@gmail.com): "
if "%EMAIL%"=="" set "EMAIL=editingshop005@gmail.com"
git config user.name "usamakhanusama"
git config user.email "%EMAIL%"

echo 3. Creating branch usama/day7-cr-panel...
git checkout -B usama/day7-cr-panel || goto fail

if exist "backend\internal\reset" (
  echo 4a. Day 6 is already on main: skipping it.
) else (
  echo 4a. Day 6 password reset is not on main yet: adding it first...
  git am -3 "%HERE%patches\0001-day6-password-reset.patch" || goto amfail
  git commit --amend --reset-author --no-edit -q || goto fail
)
echo 4b. Adding Day 7 lab booking + discussion...
git am -3 "%HERE%patches\0002-day7-cr-panel.patch" || goto amfail
git commit --amend --reset-author --no-edit -q || goto fail

where go >nul 2>nul
if %errorlevel%==0 (
  echo 5. Running Go tests...
  pushd backend
  go test ./... || (popd & goto fail)
  popd
) else (
  echo 5. Go not installed: skipping tests
)

echo 6. Pushing to GitHub...
git push -u origin usama/day7-cr-panel || goto fail
echo ==========================================================
echo Done! Open GitHub and create a Pull Request:
echo    usama/day7-cr-panel  -^>  main
echo ==========================================================
pause
exit /b 0

:amfail
git am --abort
echo The patch did not apply cleanly. Send this message to Afif.
:fail
echo Something failed. Nothing was pushed.
pause
exit /b 1
```[cite: 6]

---