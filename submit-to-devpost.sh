#!/usr/bin/env bash
# submit-to-devpost.sh
# Step-by-step script to prepare and upload the Find Evil! submission.
# Run this from /mnt/e/SANS Hackathon/find-evil-submission/

set -euo pipefail

REPO_NAME="find-evil-submission"
REPO_DESC="Autonomous DFIR multi-agent system for SANS SIFT — FIND EVIL! Hackathon 2026"
README_FILE="README.md"

echo "============================================================"
echo " FIND EVIL! Devpost Submission Preparation Script"
echo "============================================================"
echo ""

# ---- Step 1: Verify required files exist ----
echo "[1/7] Checking required files..."
for f in "$README_FILE" "LICENSE" "ACCURACY_REPORT.md" "ARCHITECTURE.md"; do
  if [ ! -f "$f" ]; then
    echo "  MISSING: $f — creating skeleton..."
    [ "$f" = "LICENSE" ] && cp /dev/null "$f" || touch "$f"
  else
    echo "  OK: $f"
  fi
done

# ---- Step 2: Git setup ----
echo ""
echo "[2/7] Initializing git repository..."
if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add \
  README.md \
  LICENSE \
  ACCURACY_REPORT.md \
  ARCHITECTURE.md \
  samples/ \
  execution-logs/ \
  examples/ \
  skills/

echo ""
echo "[3/7] Reviewing staged files..."
git status --short

echo ""
echo "[4/7] Creating .gitignore..."
cat > .gitignore <<'GITIGNORE'
# Hermes Agent / Node / Python artifacts
node_modules/
__pycache__/
*.pyc
*.egg-info/
.venv/
venv/

# Hermes runtime files (may contain secrets)
.env
auth.json
auth.lock
*.lock
config.yaml
memories/
sessions/

# Large binary evidence (too big for GitHub)
*.E01
*.raw
*.7z
*.img
*.vmdk

# OS / editor
.DS_Store
Thumbs.db
*.swp
*.swo
GITIGNORE

git add .gitignore

echo ""
echo "[5/7] Initial commit..."
git commit -m "Initial submission for FIND EVIL! Hackathon — DFIR Orchestrator + ROCBA solved case" || true

echo ""
echo "[6/7] GitHub repo setup instructions"
echo "-----------------------------------------------------------"
echo "Now create the repo on GitHub and push:"
echo ""
echo "  1. Go to: https://github.com/new"
echo "     Repository name: $REPO_NAME"
echo "     Description: $REPO_DESC"
echo "     Visibility: PUBLIC"
echo "     DO NOT initialize with README / .gitignore (we already have them)"
echo ""
echo "  2. Run these commands:"
echo ""
echo "     git remote add origin https://github.com/<YOUR_USERNAME>/$REPO_NAME.git"
echo "     git push -u origin main"
echo ""
echo "  3. After pushing, go to repo Settings →"
echo "     Add a LICENSE file (MIT) if not already visible."
echo "     Confirm license shows in the repo's About section."
echo ""
echo "[7/7] Devpost submission"
echo "-----------------------------------------------------------"
echo "Go to: https://devpost.com/submit-to/29127-find-evil/manage/submissions"
echo ""
echo "Fill in:"
echo "  Project name : DFIR Orchestrator — Autonomous Forensic Agent"
echo "  Tagline      : AI-powered multi-agent DFIR on SANS SIFT Workstation"
echo "  GitHub URL   : https://github.com/<YOUR_USERNAME>/$REPO_NAME"
echo "  Demo video   : Upload your asciinema/YouTube recording (≤ 5 min)"
echo "  Diagram      : Link to ARCHITECTURE.md or upload image"
echo "  Accuracy rpt : Link to ACCURACY_REPORT.md in repo"
echo "  Exec logs    : Link to execution-logs/ROCBA-execution-log.md in repo"
echo ""
echo "DEADLINE: June 15, 2026 at 8:45 PM PDT"
echo "  (10:45 PM CDT / 11:45 PM EDT)"
echo ""
echo "Submit at least 2 hours early to avoid last-minute issues."
echo ""
echo "============================================================"
echo " Done. Review the files above before pushing."
echo "============================================================"
