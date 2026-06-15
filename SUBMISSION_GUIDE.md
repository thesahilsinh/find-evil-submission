# FIND EVIL! Hackathon — Step-by-Step Submission Guide

**Deadline:** June 15, 2026 at 11:45 PM EDT (8:45 PM PDT)
**Devpost URL:** https://findevil.devpost.com
**Your repo:** /mnt/e/SANS Hackathon/find-evil-submission/

---

## OVERVIEW: What Devpost Requires

Per the official rules, your submission MUST include ALL of these:

| # | Deliverable | Status | Where It Lives |
|---|-------------|--------|----------------|
| 1 | Public GitHub repo (MIT/Apache 2.0 license) | READY | /mnt/e/SANS Hackathon/find-evil-submission/ |
| 2 | README with setup instructions | DONE | README.md |
| 3 | Text description of features | DONE | README.md sections 1-3 |
| 4 | Demo video (screencast, ≤5 min, audio narrated) | YOU DO THIS | Upload to YouTube/Vimeo |
| 5 | Architecture diagram | DONE | ARCHITECTURE.md |
| 6 | Evidence dataset documentation | DONE | README.md "Evidence Layout" + samples/ |
| 7 | Accuracy report (false positives, hallucinations) | DONE | ACCURACY_REPORT.md |
| 8 | Agent execution logs (timestamped, traceable) | DONE | execution-logs/ROCBA-execution-log.md |
| 9 | License visible in repo About section | DONE | LICENSE (MIT) |
| 10 | Step-by-step local run instructions | DONE | README.md "Installation" section |

---

## PHASE 1: Prepare the GitHub Repo (30 min)

### Step 1.1 — Authenticate GitHub CLI

You have `gh` installed but are not logged in. Run:

```bash
gh auth login
```

Choose:
- GitHub.com
- HTTPS
- Login with a web browser (it gives you a code, paste it in the browser)

### Step 1.2 — Create the public repo on GitHub

```bash
cd /mnt/e/SANS\ Hackathon/find-evil-submission

# Create repo via gh CLI (replaces manual GitHub.com/new)
gh repo create find-evil-submission \
  --public \
  --description "Autonomous DFIR multi-agent system for SANS SIFT — FIND EVIL! Hackathon 2026" \
  --source . \
  --remote origin \
  --push
```

If that fails, do it manually:
1. Go to https://github.com/new
2. Repository name: **find-evil-submission**
3. Description: **Autonomous DFIR multi-agent system for SANS SIFT — FIND EVIL! Hackathon 2026**
4. Visibility: **PUBLIC** (required by rules)
5. DO NOT check "Add a README" or ".gitignore" (already done)
6. Click Create
7. Then run:

```bash
cd /mnt/e/SANS\ Hackathon/find-evil-submission
git remote add origin https://github.com/<YOUR_USERNAME>/find-evil-submission.git
git push -u origin main
```

### Step 1.3 — Verify license shows in repo About

1. Go to your repo on GitHub
2. On the right sidebar, click the gear ⚙️ icon next to "About"
3. Check that "License" shows **MIT License**
4. If not visible, GitHub may need a moment to index it — refresh after 60 seconds

### Step 1.4 — Final security check before pushing

```bash
# Make sure NO secrets are in the repo
cd /mnt/e/SANS\ Hackathon/find-evil-submission
grep -r "api_key\|apikey\|secret\|token\|password\|Bearer\|sk-" --include="*.md" --include="*.json" --include="*.py" --include="*.sh" --include="*.txt" . 2>/dev/null | grep -v ".git/" | grep -v "SAMPLE_inventory" | grep -v "exec logs"
```

If any hits appear, remove them or add to .gitignore before pushing.

### Step 1.5 — Push

```bash
cd /mnt/e/SANS\ Hackathon/find-evil-submission
git push -u origin main
```

---

## PHASE 2: Record the Demo Video (1-2 hours)

This is the MOST IMPORTANT deliverable. The rules say:

> "Must be screencast of live terminal execution with audio narration (not slides/marketing). Must show agent working against real evidence, including at least one self-correction sequence."

### Step 2.1 — Choose your recording method

**Option A: asciinema (recommended for terminal-only demo)**
```bash
# Install asciinema if not already present
sudo apt install asciinema

# Record
asciinema rec find-evil-demo.cast

# After recording, upload
asciinema upload find-evil-demo.cast
# This gives you a URL like https://asciinema.org/a/XXXXXXX
# Embed this on a web page or link directly
```

**Option B: OBS Studio (if you want to show SIFT desktop + terminal)**
```bash
sudo apt install obs-studio
# Launch OBS → Start Recording → Show your SIFT desktop + terminal
# Export as MP4 → Upload to YouTube as Unlisted
```

**Option C: Simple screen recording via ffmpeg**
```bash
ffmpeg -video_size 1920x1080 -framerate 30 -f x11grab -i :0.0 find-evil-demo.mp4
```

### Step 2.2 — Script for your demo (< 5 minutes)

Here is a recommended 4-minute script you can narrate over:

```
[0:00-0:30] INTRO
  "This is the DFIR Orchestrator, an autonomous multi-agent forensic system
   built on Hermes Agent and the SANS SIFT Workstation. It solves the ROCBA
   case — a Stark Research Labs IP theft investigation."

[0:30-1:00] EVIDENCE LOAD
  Show: ls /mnt/e/SANS\ Hackathon/ROCBA/evidence/
  "The agent starts by ingesting disk images, memory dumps, registry hives,
   and event logs — all standard SIFT evidence types."

[1:00-1:45] TRIAGE + AGENT SPAWNING
  Show: The Hermes agent launching the triage skill
  Show: case-state.json being created
  "The orchestrator classifies evidence and spawns specialist agents in
   parallel — disk, registry, and memory analysis run concurrently."

[1:45-2:45] SELF-CORRECTION DEMO (MANDATORY)
  Show: Agent hitting the EVTX timezone mismatch
  "Here the agent initially misread a timezone offset. It detected the
   inconsistency by cross-referencing System.evtx UTC timestamps against
   registry local-time stamps, corrected the parsing, and updated the
   attack timeline — all without human intervention."

[2:45-3:30] FINDINGS + ACCURACY
  Show: FINAL_REPORT.md being generated
  "Every finding traces back to a specific artifact. For example, fredr's
   Google Drive activity is confirmed by 4 independent sources: UserAssist,
   Chrome History, Shellbags, and Amcache."

[3:30-4:00] WRAP-UP
  Show: ACCURACY_REPORT.md
  "The accuracy report documents 53 of 55 claims with artifact-level
   support, flags 2 as inferred, and transparently lists limitations.
   Total investigation time: approximately 18 minutes."
```

### Step 2.3 — Upload the video

- **YouTube** (recommended): Upload as Unlisted, get the share link
- **Vimeo**: Upload, set to public or unlisted
- **Youku**: If you're in a region where YouTube is blocked
- The video MUST be publicly accessible (judges need to view it)

---

## PHASE 3: Submit on Devpost (30 min)

### Step 3.1 — Go to the submission page

https://devpost.com/submit-to/29127-find-evil/manage/submissions

### Step 3.2 — Fill in the form fields

| Field | What to Write |
|-------|--------------|
| **Project name** | DFIR Orchestrator — Autonomous Forensic Agent for SANS SIFT |
| **Tagline** | AI-powered multi-agent DFIR system that autonomously investigates, self-corrects, and produces court-ready forensic reports on SANS SIFT Workstation |
| **GitHub URL** | https://github.com/<YOUR_USERNAME>/find-evil-submission |
| **Demo video URL** | (paste your YouTube/Vimeo link) |
| **Text description** | Copy the "What This Is" + "Key Capabilities" sections from README.md |
| **Built with** | Check: Python, SANS SIFT, The Sleuth Kit, Volatility, Plaso, Hermes Agent |
| **Team** | Add yourself as Representative (solo entry) |

### Step 3.3 — Link all supporting documents

In the "Text description" or custom fields, include direct GitHub links to:

| Document | GitHub Link (replace <USER>) |
|----------|-----------------------------|
| Architecture Diagram | https://github.com/<USER>/find-evil-submission/blob/main/ARCHITECTURE.md |
| Accuracy Report | https://github.com/<USER>/find-evil-submission/blob/main/ACCURACY_REPORT.md |
| Execution Logs | https://github.com/<USER>/find-evil-submission/blob/main/execution-logs/ROCBA-execution-log.md |
| Final Report (ROCBA) | https://github.com/<USER>/find-evil-submission/blob/main/samples/ROCBA/reports/FINAL_REPORT.md |
| Case State | https://github.com/<USER>/find-evil-submission/blob/main/examples/ROCBA/metadata/case-state.json |

### Step 3.4 — Review before submitting

Check that your Devpost submission includes ALL required elements:

- [ ] Public GitHub repo link
- [ ] MIT or Apache 2.0 license visible in repo About section
- [ ] README with setup instructions
- [ ] Step-by-step local run instructions
- [ ] Demo video (≤5 min, terminal screencast with audio, shows self-correction)
- [ ] Architecture diagram (ARCHITECTURE.md)
- [ ] Evidence dataset documentation (what was tested, what it found)
- [ ] Accuracy report (ACCURACY_REPORT.md — false positives, hallicinations, limitations)
- [ ] Agent execution logs (timestamped, can trace any finding to specific tool execution)
- [ ] Text description in English

### Step 3.5 — Hit Submit

Do not wait until the last minute. Submit at least 2 hours early.

---

## PHASE 4: Post-Submission (optional but recommended)

### Step 4.1 — Make sure the repo stays accessible during judging

Judging period: June 19 – July 3, 2026

- Do NOT delete or make the repo private during this period
- Keep the demo video accessible on YouTube/Vimeo
- Monitor your Devpost messages in case judges have questions

### Step 4.2 — Add a SUBMISSION.md to the repo (optional)

Some teams add a single file that links everything for judges:

```markdown
# Submission Quick Links

- Demo Video: [YouTube](https://youtube.com/...)
- Architecture: [ARCHITECTURE.md](ARCHITECTURE.md)
- Accuracy: [ACCURACY_REPORT.md](ACCURACY_REPORT.md)
- Execution Logs: [execution-logs/](execution-logs/)
- Solved Case Report: [FINAL_REPORT.md](samples/ROCBA/reports/FINAL_REPORT.md)
```

---

## JUDGING CRITERIA — How You Score

| Criterion (equal weight) | What Judges Look For | Where You Prove It |
|--------------------------|---------------------|-------------------|
| Autonomous Execution Quality | Agent reasons about next steps, handles failures, self-corrects | execution-logs/ + demo video self-correction section |
| IR Accuracy | Correct findings, no hallucinations, confirmed vs inferred | ACCURACY_REPORT.md (53/55 cited, 2 flagged as inferred) |
| Breadth & Depth of Analysis | Multiple evidence types, cross-referencing, timeline | FINAL_REPORT.md (disk + registry + memory + EVTX + browser + YARA) |
| Technical Innovation | Novel agentic architecture, reusable skills | ARCHITECTURE.md + skills/dfir/ multi-agent library |
| Self-Correction | Detects/resolves own errors without human help | execution-logs/ Self-Correction Log table + demo video |

---

## TIMELINE

| When | What |
|------|------|
| NOW | Push repo to GitHub (5 min) |
| NOW + 30 min | Record demo video (1-2 hours) |
| NOW + 2 hours | Upload video to YouTube |
| NOW + 2.5 hours | Fill Devpost form and submit |
| June 15, 11:45 PM EDT | HARD DEADLINE — no exceptions |
| June 19 – July 3 | Judging period — keep repo public |

---

## CURRENT STATE OF YOUR SUBMISSION PACKAGE

```
/mnt/e/SANS Hackathon/find-evil-submission/    (240K, git committed)
├── .gitignore                                 Excludes secrets + big binaries
├── LICENSE                                     MIT License
├── README.md                                   Full setup + capabilities + evidence layout
├── ACCURACY_REPORT.md                          53/55 cited, 2 inferred, 5 limitations listed
├── ARCHITECTURE.md                             ASCII diagrams + security boundaries
├── submit-to-devpost.sh                        Helper script (optional)
├── skills/dfir/                                13 DFIR agent skills
│   ├── dfir-orchestrator/                      Main controller + scripts + templates
│   ├── dfir-triage/                            Evidence classification
│   ├── dfir-agent-disk/                        TSK filesystem analysis
│   ├── dfir-agent-registry/                   Registry + EVTX parsing
│   ├── dfir-agent-memory/                     Volatility 3 memory forensics
│   ├── dfir-agent-timeline/                   Plaso super-timeline
│   ├── dfir-agent-ioc/                        YARA hunting
│   ├── dfir-agent-reporter/                   Report generator
│   ├── dfir-sleuthkit/                        TSK tool skill
│   ├── dfir-plaso-timeline/                   Plaso tool skill
│   ├── dfir-memory-analysis/                  Vol3 tool skill
│   ├── dfir-windows-artifacts/                Windows artifact patterns
│   └── dfir-yara-hunting/                     YARA rule management
├── samples/ROCBA/                              Solved case artifacts
│   ├── reports/FINAL_REPORT.md                406 lines, 25KB, fully attributed
│   ├── analysis/disk/                         fls_stderr.log (bodyfile excluded — too big)
│   ├── exports/                               Inventory files for registry/EVTX/browser
│   └── metadata/                              case-state.json
├── examples/ROCBA/metadata/                   Clean case-state.json example
└── execution-logs/
    └── ROCBA-execution-log.md                 Agent-by-agent timestamps + self-correction table
```

**Git commit:** e516f82 (31 files, 5024 insertions)
**Repo size:** 240K (no secrets, no binaries)
**Status:** Ready to push to GitHub

---

*End of submission guide.*
