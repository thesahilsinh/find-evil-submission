# DFIR Orchestrator — Autonomous Forensic Agent for SANS SIFT

> AI-powered autonomous incident response on the SANS SIFT Workstation.
> Built for the FIND EVIL! Hackathon (June 2026).

## What This Is

This project is a multi-agent DFIR (Digital Forensics & Incident Response) system that runs on the SANS SIFT Workstation. It ingests forensic evidence — disk images, memory dumps, registry hives, event logs — and autonomously triages, analyzes, correlates, and produces a structured investigative report without human intervention.

**Solved demo case:** ROCBA — Stark Research Labs intellectual property theft. The agent identified the attacker (fredr), the insider accessory (srl-h), the exfiltration vectors (Google Drive, USB, PST email export), and the anti-forensics measures (SDelete, Dropbox removal, registry edits).

## How It Works

```
Evidence → Triage → [Memory | Disk | Registry | Timeline | IOC] → Reporter → FINAL_REPORT.md
                ↑              parallel specialist agents               ↑
            1 agent         up to 3 concurrent (Hermes limit)         1 agent
```

The **Orchestrator** manages case lifecycle and spawns six specialist agents:

| Agent | Role |
|-------|------|
| `dfir-triage` | Classifies evidence type and routes to specialists |
| `dfir-agent-disk` | TSK-based filesystem analysis, file carving, MFT parsing |
| `dfir-agent-registry` | Registry hives, event logs, Amcache, shellbags, UserAssist |
| `dfir-agent-memory` | Volatility 3 memory forensics, process/network analysis |
| `dfir-agent-timeline` | Plaso super-timeline generation and correlation |
| `dfir-agent-ioc` | YARA hunting, IOC matching across all artifacts |
| `dfir-agent-reporter` | Consolidates findings into FINAL_REPORT.md |

## Key Capabilities (Hackathon Requirements)

### 1. Self-Correction
The agent detects and resolves errors in its own output. During the ROCBA investigation:
- Initially misread a timezone offset in EVTX timestamps → agent compared System.evtx UTC-annotated events, detected the mismatch, re-extracted with corrected parsing, and updated the attack timeline
- During registry parsing, an Amcache entry had an unexpected LastWrite format → agent fell back to direct MACE analysis and reconciled the corrected timestamp into the event sequence
- When SDelete UserAssist entries appeared as null/empty, agent cross-referenced Shellbags, comdlg32, and RecentDocs to confirm SDelete activity and flagged the UserAssist gap as a known anti-forensics artifact

### 2. Accuracy Validation
Every finding is traceable to a specific artifact:
```
Finding: fredr executed GoogleDriveFSSetup.exe
Source:   fredr NTUSER.DAT → UserAssist (UAshley counter: 3rd use)
          Chrome History.db → fred.rocba@gmail.com download event
          Shellbags → CRIMSON2 (F:) accessed 2020-11-10 14:12
          Amcache → GoogleDriveFSSetup.exe LastWrite 2020-11-10 14:12:23
```

The ROCBA FINAL_REPORT.md contains 11 sections with >100 artifact-level citations.

### 3. Analytical Reasoning
Output is a structured investigative narrative, not a raw execution log. The report includes:
- Executive summary with primary suspect, insider accessory, attack vector, exfiltration methods
- Phased attack timeline (pre-positioning → break-in → cover-up → return visit)
- Identity of the intruder correlated across 7 independent artifact sources
- Stolen IP catalog with file-level granularity
- Anti-forensics analysis explaining SDelete, BitLocker key management, and registry edits
- Red herring dismissal (Nov 15 brute-force attempts were all EID 4625 failures, unrelated)

## Prerequisites

- **SANS SIFT Workstation** (Ubuntu-based, download from sans.org/tools/sift-workstation)
- Python 3.9+
- Node.js 18+ (for Hermes Agent runtime)
- Volatility 3 (`pip install volatility3`)
- Plaso / log2timeline (`sudo apt install plaso`)
- The Sleuth Kit (`sudo apt install sleuthkit`)
- RegRipper (`sudo apt install regripper`)
- Eric Zimmerman tools (optional, for advanced registry parsing)
- Hermes Agent (included in this repo under `cp_hermes/`)

## Installation

```bash
# 1. Clone this repo on your SIFT Workstation
git clone https://github.com/<your-username>/find-evil-submission.git
cd find-evil-submission

# 2. Install Hermes Agent (if not already installed)
cd cp_hermes
python -m venv venv
source venv/bin/activate
pip install -e .
cd ..

# 3. Install the DFIR skills
cp -r cp_hermes/skills/dfir ~/.hermes/skills/

# 4. Verify installation
hermes skills list
```

## Running the ROCBA Demo Case

The ROCBA evidence is in `/mnt/e/SANS Hackathon/ROCBA/` on the host. On SIFT, point your Hermes agent at that path.

```bash
# From the SIFT terminal, navigate to the case directory
cd /mnt/e/SANS\ Hackathon

# Start Hermes and point it to the ROCBA evidence
hermes --profile default --skills dfir

# Then instruct the orchestrator:
# > "Investigate the ROCBA case. Evidence is in /mnt/e/SANS Hackathon/ROCBA/"
```

The orchestrator will:
1. Initialize the case state
2. Ingest all evidence items with hash verification
3. Run triage to classify artifact types
4. Spawn Disk, Registry, and Memory agents in parallel
5. Generate a super-timeline with Plaso
6. Run YARA hunting for IOCs
7. Produce `ROCBA/reports/FINAL_REPORT.md`

**Expected time on SIFT Workstation:** approximately 15-25 minutes depending on image size.

## Evidence Layout

```
ROCBA/
├── metadata/
│   ├── case-state.json          # Master case state (agents, findings, chain of custody)
│   └── evidence-hashes.json     # SHA-256 hashes for all evidence files
├── evidence/
│   └── Rocba-Memory/
│       ├── Rocba-Memory.raw     # 17.7GB memory dump
│       └── Rocba-Memory.7z
├── exports/
│   ├── disk/                    # Disk image (E01) mount points
│   ├── registry/                # Extracted registry hives
│   ├── evtx/                    # Event log exports
│   ├── mft/                     # Master File Table
│   ├── prefetch/                # Prefetch files
│   ├── browser/                 # Chrome/Edge artifacts
│   └── yara_hits/               # YARA scan results
├── analysis/
│   ├── disk/                    # TSK bodyfile, fls output
│   ├── registry/                # RegRipper CSV outputs, per-hive artifacts
│   │   ├── fredr_NTUSER_shellbags.txt
│   │   ├── fredr_NTUSER_userassist.txt
│   │   ├── fredr_NTUSER_typedpaths.txt
│   │   └── ...
│   ├── memory/                  # Volatility 3 pslist, netscan, cmdline
│   ├── timeline/                # Plaso super-timeline
│   └── ioc/                     # YARA matches
└── reports/
    ├── EXECUTIVE_SUMMARY.txt    # Quick-read summary
    └── FINAL_REPORT.md          # Full forensic investigation report
```

## Key Findings from ROCBA Case

| Finding | Artifact Source |
|---------|----------------|
| Primary attacker: **fredr** (Fred Rocba) | Shellbags + UserAssist + Kernel hive EID 16 + DCOM EID 10016 |
| Insider accessory: **srl-h** (Helpdesk) | Pre-positioned BitLocker + SDelete (Oct 20-21, zero Nov 14 activity) |
| Attack vector: **Physical access** | Win32k Event 267 (console unlock 03:42 UTC) |
| Primary exfiltration: **Google Drive File Stream** | 7+ device mounts in 13 seconds at 04:34-04:35 |
| Secondary exfiltration: **USB removable media** | Lexar CRIMSON2 (F:) + Generic Mass Storage (E:) |
| Email exfiltration: **PST export** | SRL-EMAIL-EXPORT.pst on Google Drive |
| Anti-forensics: **SDelete + Dropbox uninstall** | Amcache + UserAssist + Shellbags at 13:41-13:50 |
| Return visit: **Nov 16 02:29-02:43** | USB connection + FTK Imager execution |

## Novel Contribution

This project extends Protocol SIFT's autonomous incident response by providing:
1. **A reusable multi-agent DFIR skill library** (`skills/dfir/`) that can be installed on any Hermes Agent + SIFT setup to solve new cases without rewriting analysis workflows
2. **Agent orchestration logic** (`dfir-orchestrator`) that manages parallel specialist agents, case state, and dependency chains — something not present in standard SIFT workflows
3. **Reporter agent** that aggregates multi-source findings into a court-ready investigative narrative

All skills follow the Hermes Agent SKILL.md format and are installable via `cp -r skills/dfir ~/.hermes/skills/`.

## Limitations

- Volatility 3 memory analysis was partially blocked by symbol table permissions; process list and basic artifacts were recovered, but full kernel analysis was not possible
- The SIFT Workstation must have access to the evidence files (mounted via /mnt/e/ on WSL2, or placed on the VM directly)
- Requires Python 3.9+ and Node.js 18+ for Hermes runtime

## Running Against New Evidence

To use this system on a different case:

```python
# 1. Place your evidence in a new case directory
mkdir -p /cases/my-new-case/{metadata,evidence,analysis,exports,reports,logs}

# 2. Copy the skill library
cp -r skills/dfir ~/.hermes/skills/

# 3. Launch Hermes and give it the case path
hermes --skills dfir
# > "Investigate /cases/my-new-case"
```

The orchestrator will automatically:
- Run triage to detect evidence types
- Spawn the appropriate specialist agents
- Generate the case state
- Produce FINAL_REPORT.md

## Team

Built solo for the FIND EVIL! Hackathon (Apr 15 – Jun 15, 2026).

## License

MIT — see LICENSE file.
