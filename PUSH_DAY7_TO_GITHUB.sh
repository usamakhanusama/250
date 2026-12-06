### **৩. `PUSH_DAY7_TO_GITHUB_2.sh`** (লিনেরিক্স/ম্যাকের জন্য শেল স্ক্রিপ্ট)
```bash
#!/bin/bash
# SUST CSE 250 - Usama's Day 7 push script (CR Panel: lab booking + class discussion)
# It also includes Usama's Day 6 (password reset) if that is not on main yet.
# Usage:  ./PUSH_DAY7_TO_GITHUB.sh /path/to/your/proj250
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-}"
if [ -z "$REPO" ]; then
  read -r -p "Path to your cloned proj250 repository: " REPO
fi
cd "$REPO"
if [ ! -d ".git" ] || [ ! -d "backend" ] || [ ! -d "frontend" ]; then
  echo "❌ $REPO is not the proj250 repository."
  exit 1
fi
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "❌ You have uncommitted changes. Commit or stash them first."
  exit 1
fi

echo "1. Getting Afif's latest work from GitHub (main)..."
git checkout main
git pull origin main
if [ ! -d "backend/internal/classroom" ]; then
  echo "❌ Afif's Day 7 commit (internal/classroom) is not on main yet. Ask Afif to push first."
  exit 1
fi

echo "2. Setting your Git name/email..."
read -r -p "Your GitHub email (press Enter for editingshop005@gmail.com): " EMAIL
git config user.name "usamakhanusama"
git config user.email "${EMAIL:-editingshop005@gmail.com}"

echo "3. Creating branch usama/day7-cr-panel..."
git checkout -B usama/day7-cr-panel

apply_patch() {
  # git am applies the patch as a real commit; -3 merges it safely with Afif's latest code.
  if ! git am -3 "$1"; then
    git am --abort || true
    echo "❌ The patch did not apply cleanly. Send this message to Afif."
    exit 1
  fi
  git commit --amend --reset-author --no-edit -q   # commit author = you
}

if [ ! -d "backend/internal/reset" ]; then
  echo "4a. Day 6 (password reset) is not on main yet: adding it first..."
  apply_patch "$HERE/patches/0001-day6-password-reset.patch"
else
  echo "4a. Day 6 is already on main: skipping it."
fi
echo "4b. Adding Day 7 (lab booking + discussion)..."
apply_patch "$HERE/patches/0002-day7-cr-panel.patch"

if command -v go >/dev/null 2>&1; then
  echo "5. Running Go tests..."
  (cd backend && go test ./...)
else
  echo "5. (Go not installed: skipping tests)"
fi

echo "6. Pushing to GitHub..."
git push -u origin usama/day7-cr-panel

echo "=========================================================="
echo "🎉 Done! Open GitHub and create a Pull Request:"
echo "   usama/day7-cr-panel  ->  main"
echo "=========================================================="
```[cite: 7]