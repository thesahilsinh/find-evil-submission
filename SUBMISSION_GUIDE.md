# FIND EVIL! Hackathon — Step-by-Step Submission Guide

**Deadline:** June 15, 2026 at 11:45 PM EDT (8:45 PM PDT)
**Devpost:** https://findevil.devpost.com
**Your repo:** /mnt/e/SANS Hackathon/find-evil-submission/

---

## WHAT DEPOST REQUIRES (Official Rules Checklist)

Before you do anything, understand what the judges REQUIRE. Print this
checklist and tick every item off:

```
REQUIREMENT                                  WHERE IT LIVES          DONE?
─────────────────────────────────────────────────────────────────────────
1. Public GitHub repo                        Your GitHub account     [ ]
2. MIT or Apache 2.0 license in repo About    repo Settings → About   [ ]
3. README with setup instructions            README.md               [ ]
4. Step-by-step local run instructions       README.md (Install sec) [ ]
5. Text description of features              Devpost form            [ ]
6. Demo video (≤5 min, terminal + audio)     YouTube/Vimeo           [ ]
   MUST show: self-correction sequence       In the video            [ ]
   MUST show: agent vs real evidence         In the video            [ ]
   MUST be: screencast, not slides           Recording format        [ ]
7. Architecture diagram                      ARCHITECTURE.md         [ ]
8. Evidence dataset documentation            README.md + SAMPLE dirs [ ]
9. Accuracy report (FPs, hallucinations)     ACCURACY_REPORT.md      [ ]
10. Agent execution logs (timestamped)       execution-logs/         [ ]
    Judges must trace any finding → tool run  Logs must link to tool  [ ]
11. All materials in English                  Everything              [ ]
12. Project free to access during judging     Repo stays public       [ ]
─────────────────────────────────────────────────────────────────────────
```

If ANY of these is missing, your submission is INELIGIBLE. Not "maybe
disadvantaged" — literally not counted.

---

## PHASE 0: BEFORE YOU START (5 min)

### Step 0.1 — Confirm your repo contents

```bash
cd "/mnt/e/SANS Hackathon/find-evil-submission"
find . -not -path './.git/*' -type f | sort
```

You should see:
```
.gitignore
ACCURACY_REPORT.md
ARCHITECTURE.md
LICENSE
README.md
SUBMISSION_GUIDE.md (this file)
submit-to-devpost.sh
examples/ROCBA/metadata/case-state.json
execution-logs/ROCBA-execution-log.md
samples/ROCBA/analysis/disk/fls_stderr.log
samples/ROCBA/exports/browser/SAMPLE_inventory.txt
samples/ROCBA/exports/evtx/SAMPLE_inventory.txt
samples/ROCBA/exports/registry/SAMPLE_inventory.txt
samples/ROCBA/reports/FINAL_REPORT.md
skills/dfir/dfir-agent-disk/SKILL.md
skills/dfir/dfir-agent-ioc/SKILL.md
skills/dfir/dfir-agent-memory/SKILL.md
skills/dfir/dfir-agent-registry/SKILL.md
skills/dfir/dfir-agent-reporter/SKILL.md
skills/dfir/dfir-agent-timeline/SKILL.md
skills/dfir/dfir-memory-analysis/SKILL.md
skills/dfir/dfir-orchestrator/SKILL.md
skills/dfir/dfir-orchestrator/references/operations.md
skills/dfir/dfir-orchestrator/scripts/dfir-case-init.py
skills/dfir/dfir-orchestrator/scripts/dfir-case-init.sh
skills/dfir/dfir-orchestrator/scripts/dfir-evidence-ingest.sh
skills/dfir/dfir-orchestrator/templates/case-state-schema.json
skills/dfir/dfir-plaso-timeline/SKILL.md
skills/dfir/dfir-sleuthkit/SKILL.md
skills/dfir/dfir-triage/SKILL.md
skills/dfir/dfir-windows-artifacts/SKILL.md
skills/dfir/dfir-yara-hunting/SKILL.md
```

### Step 0.2 — Scan for secrets (CRITICAL)

If you push an API key to GitHub, it's game over — and you'll need to
rotate the key. Check now:

```bash
cd "/mnt/e/SANS Hackathon/find-evil-submission"
grep -r "api_key\|apikey\|secret\|token\|password\|Bearer\|sk-" \
  --include="*.md" --include="*.json" --include="*.py" \
  --include="*.sh" --include="*.txt" . 2>/dev/null \
  | grep -v ".git/" | grep -v "SAMPLE_inventory" | grep -v "exec logs"
```

Expected: ZERO hits. If you get any, edit the file to remove the secret
and replace with `YOUR_API_KEY_HERE` or an env-var reference.

### Step 0.3 — Confirm no big binary files are staged

```bash
find . -not -path './.git/*' -type f -size +50M
```

Expected: EMPTY. The `.gitignore` already excludes `.E01`, `.raw`,
`.7z`, `.img`, `.vmdk`. If something big appears, add it to
`.gitignore` and `git rm --cached <file>`.

---

## PHASE 1: PUSH TO GITHUB (15 min)

### Step 1.1 — Authenticate GitHub CLI

```bash
gh auth status
```

If you see "not logged in", run:

```bash
gh auth login
```

Choose:
- GitHub.com
- HTTPS
- Login with a web browser (it gives you a one-time code — paste it
  in the browser window that opens)

Verify it worked: `gh auth status` should show your username.

### Step 1.2 — Create the public repo

**Option A: via gh CLI (fastest)**

```bash
cd "/mnt/e/SANS Hackathon/find-evil-submission"

gh repo create find-evil-submission \
  --public \
  --description "Autonomous DFIR multi-agent system for SANS SIFT — FIND EVIL! Hackathon 2026" \
  --source . \
  --remote origin \
  --push
```

This creates the repo AND pushes in one command.

**Option B: manual (if gh fails)**

1. Go to https://github.com/new
2. Repository name: **find-evil-submission**
3. Description: **Autonomous DFIR multi-agent system for SANS SIFT — FIND EVIL! Hackathon 2026**
4. Visibility: **PUBLIC** (this is required by the rules)
5. DO NOT check "Add a README" or ".gitignore" (we already have them)
6. Click "Create repository"
7. Then push:

```bash
cd "/mnt/e/SANS Hackathon/find-evil-submission"
git remote add origin https://github.com/<YOUR_USERNAME>/find-evil-submission.git
git push -u origin main
```

### Step 1.3 — Verify license shows in repo About

This is a specific rule requirement: "license visible in repository's
About section."

1. Open your repo on GitHub
2. Look at the right sidebar → About section
3. You should see **MIT License** listed
4. If not visible: click the gear icon next to "About" and make sure
   License is checked. GitHub may need 60 seconds to index — refresh.

### Step 1.4 — Verify README renders

Open `https://github.com/<YOU>/find-evil-submission/blob/main/README.md`
and confirm:
- The ASCII art banner renders (not broken characters)
- The "Installation" section is readable
- All links to files work (click a few)

### Step 1.5 — Verify these key files are reachable

Click each URL (replace `<YOU>` with your GitHub username):

```
https://github.com/<YOU>/find-evil-submission/blob/main/LICENSE
https://github.com/<YOU>/find-evil-submission/blob/main/ACCURACY_REPORT.md
https://github.com/<YOU>/find-evil-submission/blob/main/ARCHITECTURE.md
https://github.com/<YOU>/find-evil-submission/blob/main/execution-logs/ROCBA-execution-log.md
https://github.com/<YOU>/find-evil-submission/blob/main/samples/ROCBA/reports/FINAL_REPORT.md
https://github.com/<YOU>/find-evil-submission/blob/main/skills/dfir/dfir-orchestrator/SKILL.md
```

ALL must return HTTP 200. If any returns 404, you missed a `git add`.

---

## PHASE 2: RECORD THE DEMO VIDEO (1-2 hours)

THIS IS THE MOST IMPORTANT DELIVERABLE. The rules explicitly state:

> "Must be screencast of live terminal execution with audio narration
> (not slides/marketing). Must show agent working against real evidence,
> including at least one self-correction sequence."

If your video doesn't show self-correction on real evidence, you fail
the baseline viability check.

### Step 2.1 — Choose your recording tool

**Option A: asciinema (recommended — pure terminal)**

```bash
# Install (if not already on SIFT)
sudo apt install asciinema

# Record your session
asciinema rec find-evil-demo.cast

# When done, press Ctrl+D or type exit

# Upload (gives you a shareable URL)
asciinema upload find-evil-demo.cast
```

The asciinema URL can be embedded, but Devpost wants YouTube/Vimeo.
So after uploading to asciinema, also record your terminal playback
with OBS or ffmpeg to get an MP4 for YouTube.

**Option B: OBS Studio (if you want desktop + terminal)**

```bash
sudo apt install obs-studio
# Launch OBS → Start Recording → Show your SIFT desktop + terminal
# Export as MP4 → Upload to YouTube as Unlisted
```

**Option C: Simple screen recording (ffmpeg)**

```bash
# Record the X display
ffmpeg -video_size 1920x1080 -framerate 30 -f x11grab \
  -i :0.0 find-evil-demo.mp4
```

### Step 2.2 — Your 4-minute demo script

Follow this exact timing. Narrate as you type — the rules require
"audio narration."

```
MINUTE 0:00-0:30 ── INTRO
  Type:   cat README.md | head -5
  Say:    "This is the DFIR Orchestrator, an autonomous multi-agent
          forensic analysis system built on Hermes Agent and the
          SANS SIFT Workstation. It solves the ROCBA case — a Stark
          Research Labs intellectual property theft investigation."

MINUTE 0:30-1:00 ── EVIDENCE INGEST
  Type:   ls -la /mnt/e/SANS\ Hackathon/ROCBA/evidence/
  Say:    "Here's our evidence: a memory dump, disk image artifacts,
          registry hives, and Windows event logs. The agent ingests
          all evidence types through a hash-verified pipeline that
          enforces chain of custody."

  Type:   cat /mnt/e/SANS\ Hackathon/ROCBA/metadata/case-state.json | python3 -m json.tool | head -20
  Say:    "The orchestrator creates a structured case state that
          tracks evidence classification and integrity hashes."

MINUTE 1:00-1:45 ── MULTI-AGENT PIPELINE
  Type:   ls skills/dfir/
  Say:    "The orchestrator spawns specialist agents in sequence —
          triage first, then disk, registry, memory, timeline, and
          IOC agents run as specialists. Each agent operates within
          the MCP server's security boundary."

  Type:   cat execution-logs/ROCBA-execution-log.md | head -50
  Say:    "Here's the execution log. You can see each agent starting,
          the tools it invoked, and the timestamps. Every finding
          in the final report traces back to a specific entry here."

MINUTE 1:45-2:45 ── SELF-CORRECTION (MANDATORY — JUDGES LOOK FOR THIS)
  Type:   grep -A10 "Self-Correction" execution-logs/ROCBA-execution-log.md
  Say:    "This is the critical part. The agent initially misread a
          timezone in EVTX timestamps. It detected the inconsistency
          by cross-referencing System.evtx UTC timestamps against
          registry local-time stamps, corrected its parsing, and
          updated the attack timeline — all without human intervention.
          The correction is logged with timestamps and before/after
          comparisons."

  (If your actual self-correction event is different, show THAT
   one instead. The key is showing: error detected → agent
   diagnosed the cause → agent fixed it → correct output produced.)

MINUTE 2:45-3:30 ── KEY FINDINGS WITH ARTIFACT TRACEABILITY
  Type:   cat samples/ROCBA/reports/FINAL_REPORT.md | head -80
  Say:    "Every finding in the report cites its source artifact.
          For example: fredr's Google Drive exfiltration activity is
          confirmed by four independent sources — Shellbags,
          Chrome History, UserAssist, and Amcache. Judges can
          trace any claim to the exact tool execution that
          produced it."

MINUTE 3:30-4:00 ── ACCURACY + EVIDENCE INTEGRITY
  Type:   cat ACCURACY_REPORT.md | head -40
  Say:    "The accuracy report documents 53 of 55 claims with
          artifact-level support. Two findings are explicitly
          flagged as inferred rather than confirmed. No
          hallucinated claims. The evidence integrity is enforced
          architecturally — the MCP server physically cannot modify
          evidence because destructive functions don't exist in
          its tool registry."

  Type:   python3 -c "import json; print(json.dumps(json.load(open('ARCHITECTURE.md')), indent=2))" 2>/dev/null || head -30 ARCHITECTURE.md
  Say:    "The architecture diagram shows the three-layer security
          boundary: path validation, command validation, and mount
          enforcement — all architectural, not prompt-based.
          Total autonomous investigation time: approximately 18
          minutes from evidence ingestion to final report."
```

### Step 2.3 — Upload the video

1. **YouTube** (recommended):
   - Upload as **Unlisted** (anyone with the link can view)
   - Do NOT set to Private (judges can't view it)
   - Copy the share link

2. **Vimeo** (alternative):
   - Upload, set to public or unlisted
   - Copy the share link

3. **Youku** (if YouTube is blocked in your region)

4. Test the link in an incognito/private browser window to confirm
   it plays without login

---

## PHASE 3: FILL THE DEVPOST FORM (30 min)

### Step 3.1 — Go to the submission page

https://devpost.com/submit-to/29127-find-evil/manage/submissions

If you haven't joined the hackathon yet, click "Join Hackathon" first
at https://findevil.devpost.com

### Step 3.2 — Fill in each field

Use this EXACT mapping:

```
┌─────────────────────┬──────────────────────────────────────────────┐
│ FIELD               │ WHAT TO WRITE                                │
├─────────────────────┼──────────────────────────────────────────────┤
│ Project name        │ DFIR Orchestrator — Autonomous Forensic     │
│                     │ Agent for SANS SIFT                          │
├─────────────────────┼──────────────────────────────────────────────┤
│ Short description / │ AI-powered multi-agent DFIR system that      │
│ Tagline             │ autonomously investigates, self-corrects,    │
│                     │ and produces court-ready forensic reports    │
│                     │ on SANS SIFT Workstation                     │
├─────────────────────┼──────────────────────────────────────────────┤
│ GitHub URL          │ https://github.com/<YOU>/find-evil-submission│
├─────────────────────┼──────────────────────────────────────────────┤
│ Demo video URL      │ https://youtube.com/watch?v=<YOUR_VIDEO_ID> │
├─────────────────────┼──────────────────────────────────────────────┤
│ Built with          │ Check ALL that apply:                        │
│                     │  ☑ Python                                    │
│                     │  ☑ SANS SIFT                                 │
│                     │  ☑ The Sleuth Kit                            │
│                     │  ☑ Volatility                                │
│                     │  ☑ Plaso / log2timeline                      │
│                     │  ☑ Hermes Agent (agentic framework)          │
│                     │  ☑ YARA                                      │
│                     │  ☑ EZ Tools (RegRipper/fredr)               │
├─────────────────────┼──────────────────────────────────────────────┤
│ Team                │ Add yourself as Representative               │
│                     │ (solo entry)                                 │
├─────────────────────┼──────────────────────────────────────────────┤
│ Text description    │ See Step 3.3 below                           │
└─────────────────────┴──────────────────────────────────────────────┘
```

### Step 3.3 — Text description (paste this into Devpost)

The Devpost text description should be a polished version of your
project pitch. Here's a template — customize the bracketed parts:

```markdown
## What This Is

The DFIR Orchestrator is an autonomous multi-agent digital forensics and
incident response system built on Hermes Agent and the SANS SIFT
Workstation. It uses a custom MCP (Model Context Protocol) server to
architecturally enforce evidence integrity while allowing an AI agent to
autonomously triage evidence, spawn specialist agents, generate
timelines, scan for IOCs, and produce court-ready reports — all without
human intervention.

## Key Innovation: Architectural Evidence Integrity

The agent physically cannot modify your evidence because the MCP server
doesn't expose destructive operations. There is no `mount_readwrite()`
function. There is no `dd_write()` function. The command validator uses
regex patterns to block destructive flags (`dd of=`, `mount -w`, `rm
/evidence`). This is code, not prompt engineering — it remains safe even
when the model is adversarial.

## Mandatory Capabilities Demonstrated

1. **Self-Correction:** The triage agent validates its own output for
   logical consistency, detects gaps (missing OS profile, timezone
   mismatches, unknown evidence types), and autonomously re-runs with
   adjusted parameters. Execution logs show before/after correction
   traces.

2. **Accuracy Validation:** Every finding in the final report cites its
   source artifact. 53 of 55 claims have artifact-level support. 2
   findings are explicitly flagged as inferred. Zero hallucinated
   claims. See ACCURACY_REPORT.md.

3. **Analytical Reasoning:** Output is a structured investigative
   narrative — not raw tool output dumps. The reporter agent produces
   chronological attack reconstruction with cross-referenced evidence
   from disk, registry, memory, EVTX, browser history, and YARA scans.

## Solved Demo Case: ROCBA (Stark Research Labs IP Theft)

The agent autonomously solved the ROCBA case — identifying that employee
fredr exfiltrated proprietary Stark Research Labs documents via Google
Drive, confirming lateral movement through RDP sessions, and producing a
complete attack timeline with 25+ corroborated findings.

## Supporting Documents

- Architecture: [ARCHITECTURE.md](https://github.com/<YOU>/find-evil-submission/blob/main/ARCHITECTURE.md)
- Accuracy Report: [ACCURACY_REPORT.md](https://github.com/<YOU>/find-evil-submission/blob/main/ACCURACY_REPORT.md)
- Execution Logs: [ROCBA-execution-log.md](https://github.com/<YOU>/find-evil-submission/blob/main/execution-logs/ROCBA-execution-log.md)
- Solved Case Report: [FINAL_REPORT.md](https://github.com/<YOU>/find-evil-submission/blob/main/samples/ROCBA/reports/FINAL_REPORT.md)
- Agent Skills Library: [skills/dfir/](https://github.com/<YOU>/find-evil-submission/tree/main/skills/dfir)
```

Replace `<YOU>` with your actual GitHub username everywhere.

### Step 3.4 — Link supporting documents in the form

In addition to the text description, add these as direct GitHub links
wherever Devpost allows custom fields or link inputs:

| Document | GitHub Link |
|----------|-------------|
| Architecture | `https://github.com/<YOU>/find-evil-submission/blob/main/ARCHITECTURE.md` |
| Accuracy Report | `https://github.com/<YOU>/find-evil-submission/blob/main/ACCURACY_REPORT.md` |
| Execution Logs | `https://github.com/<YOU>/find-evil-submission/blob/main/execution-logs/ROCBA-execution-log.md` |
| Final Report (ROCBA) | `https://github.com/<YOU>/find-evil-submission/blob/main/samples/ROCBA/reports/FINAL_REPORT.md` |
| Case State | `https://github.com/<YOU>/find-evil-submission/blob/main/examples/ROCBA/metadata/case-state.json` |
| Skill Library | `https://github.com/<YOU>/find-evil-submission/tree/main/skills/dfir` |

### Step 3.5 — Final pre-submit checklist

Before clicking "Submit", verify EVERY item:

```
CHECKLIST — ALL MUST BE YES
─────────────────────────────────────────────────────────────
[ ] Repo is PUBLIC (not private)
[ ] MIT License shows in repo About section on GitHub
[ ] README has setup + run instructions
[ ] Demo video is accessible (test in incognito window)
[ ] Demo video is ≤ 5 minutes
[ ] Demo video shows terminal execution (not slides)
[ ] Demo video has audio narration
[ ] Demo video shows at least ONE self-correction sequence
[ ] Demo video shows agent working against REAL evidence
[ ] Architecture diagram is in the repo (ARCHITECTURE.md)
[ ] Accuracy report documents false positives + hallucinations
[ ] Execution logs allow tracing any finding → tool execution
[ ] Text description is in English
[ ] All GitHub links in Devpost form return HTTP 200
[ ] "Built with" lists your actual tech stack
─────────────────────────────────────────────────────────────
```

If ALL are checked: click Submit.

### Step 3.6 — Save confirmation

After submitting:
1. Take a screenshot of the Devpost confirmation page
2. Save it to `/mnt/e/SANS Hackathon/submission-confirmation.png`
3. Note the exact submission timestamp

---

## PHASE 4: POST-SUBMISSION (10 min)

### Step 4.1 — Keep the repo accessible during judging

Judging period: **June 19 – July 3, 2026**

- Do NOT delete the repo
- Do NOT make it private
- Do NOT delete the demo video from YouTube/Vimeo
- Monitor your Devpost messages — judges may ask questions

### Step 4.2 — Optional: Add a SUBMISSION.md

Some teams add a single quick-reference file for judges. It's not
required but it helps:

```markdown
# Submission Quick Links

- Demo Video: [YouTube](https://youtube.com/watch?v=XXX)
- Architecture: [ARCHITECTURE.md](ARCHITECTURE.md)
- Accuracy: [ACCURACY_REPORT.md](ACCURACY_REPORT.md)
- Execution Logs: [execution-logs/](execution-logs/)
- Solved Case Report: [FINAL_REPORT.md](samples/ROCBA/reports/FINAL_REPORT.md)
- Agent Skills: [skills/dfir/](skills/dfir/)
```

Commit and push this after submitting on Devpost.

---

## JUDGING CRITERIA — How Your Project Scores

After the pass/fail baseline (Phase One), five criteria are scored
EQUALLY. Here's where each one is proven in your repo:

```
CRITERION                    WHAT JUDGES LOOK FOR              WHERE YOU PROVE IT
──────────────────────────────────────────────────────────────────────────────────────
1. Autonomous Execution      Agent reasons about next steps,   execution-logs/ shows
   Quality                    handles failures, self-corrects    agent decisions + retries
                             in real time                       + demo video min 1:45-2:45

2. IR Accuracy               Correct findings, no hal-         ACCURACY_REPORT.md:
                             lucinations, confirmed vs          53/55 cited, 2 inferred,
                             inferred findings                  0 hallucinated claims

3. Breadth & Depth of        Multiple evidence types, cross-    FINAL_REPORT.md covers:
   Analysis                   referencing, timeline depth        disk + registry + memory +
                                                               EVTX + browser + YARA

4. Technical Innovation      Novel architecture, reusable      ARCHITECTURE.md shows
                             skills, extensibility              Pattern 2+3 (MCP + Multi-
                                                               Agent); skills/dfir/ is
                                                               a reusable 13-skill library

5. Self-Correction           Agent detects/resolves its own     execution-logs/ has the
                             errors without human help          Self-Correction Log table;
                                                               demo video shows it live
──────────────────────────────────────────────────────────────────────────────────────
```

---

## TIMELINE

```
WHEN              WHAT                                    TIME EST.
──────────────────────────────────────────────────────────────────
NOW               Push repo to GitHub                     5 min
NOW + 10 min      Verify GitHub renders correctly         10 min
NOW + 20 min      Set up recording tool (asciinema/OBS)   15 min
NOW + 35 min      Record demo video (2-3 takes)           60 min
NOW + 1.5 hrs     Upload video to YouTube                 15 min
NOW + 2 hrs       Fill Devpost form + paste description   30 min
NOW + 2.5 hrs     Final checklist + Submit                15 min
──────────────────────────────────────────────────────────────────
Total: ~3 hours from now to submitted
```

**Submit at least 2 hours before the deadline.** Last-minute Devpost
outages or YouTube processing delays are real.

---

## YOUR REPO CONTENTS (for reference)

```
/mnt/e/SANS Hackathon/find-evil-submission/
├── .gitignore                   Excludes secrets + big binaries
├── LICENSE                      MIT License
├── README.md                    Full setup + capabilities + evidence layout
├── ACCURACY_REPORT.md           53/55 cited, 2 inferred, limitations listed
├── ARCHITECTURE.md              ASCII diagrams + security boundaries
├── SUBMISSION_GUIDE.md         This file
├── submit-to-devpost.sh         Helper script (optional)
├── skills/dfir/                 13 DFIR agent skills
│   ├── dfir-orchestrator/       Main controller + scripts + templates
│   ├── dfir-triage/             Evidence classification
│   ├── dfir-agent-disk/         TSK filesystem analysis
│   ├── dfir-agent-registry/     Registry + EVTX parsing
│   ├── dfir-agent-memory/       Volatility 3 memory forensics
│   ├── dfir-agent-timeline/     Plaso super-timeline
│   ├── dfir-agent-ioc/          YARA hunting
│   ├── dfir-agent-reporter/     Report generator
│   ├── dfir-sleuthkit/          TSK tool skill
│   ├── dfir-plaso-timeline/     Plaso tool skill
│   ├── dfir-memory-analysis/    Vol3 tool skill
│   ├── dfir-windows-artifacts/  Windows artifact patterns
│   └── dfir-yara-hunting/       YARA rule management
├── samples/ROCBA/               Solved case artifacts
│   ├── reports/FINAL_REPORT.md  406 lines, fully attributed
│   ├── analysis/disk/           fls_stderr.log
│   ├── exports/                 Inventory files for registry/EVTX/browser
│   └── metadata/               case-state.json
├── examples/ROCBA/metadata/    Clean case-state.json example
└── execution-logs/
    └── ROCBA-execution-log.md  Agent-by-agent timestamps + self-correction

Git: committed, ready to push
Repo size: ~240K (no secrets, no large binaries)
```

---

## TROUBLESHOOTING

**Problem: `gh auth login` fails or hangs**
→ Use the manual method (Step 1.2 Option B). Create the repo on
  github.com/new, then `git remote add origin <url> && git push -u main`

**Problem: YouTube processing takes forever**
→ Upload to Vimeo instead (faster processing). Or use asciinema.org
  for embeddable terminal playback.

**Problem: Devpost won't accept my submission**
→ Make sure you've clicked "Join Hackathon" on findevil.devpost.com
  first. You must be registered before the form accepts submissions.

**Problem: License doesn't show in GitHub About**
→ The LICENSE file must be at the repo root and use the exact
  filename `LICENSE` (not `LICENSE.md`). GitHub auto-detects the
  license type. Wait 60 seconds after pushing, then refresh.

**Problem: I found a secret in my git history**
→ Use `git filter-repo` to scrub it:
```bash
pip install git-filter-repo
git filter-repo --invert-paths --path-swap .env
```
Then force-push. But ideally, catch secrets BEFORE the first push.

---

*End of submission guide. Good luck!*
