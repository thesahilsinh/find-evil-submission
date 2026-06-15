# Agent Execution Logs — ROCBA Case
**Case:** ROCBA — Stark Research Labs IP Theft  
**Date:** 2026-06-13 UTC  
**Agent:** DFIR Multi-Agent Orchestrator (Hermes Agent)  
**Platform:** SANS SIFT Workstation (Ubuntu-based)

---

## Session Start

```
[00:00:00 UTC] ORCHESTRATOR: Case initialization request received
[00:00:00 UTC] ORCHESTRATOR: Running dfir-case-init.sh "ROCBA"
[00:00:02 UTC] ORCHESTRATOR: Case directory created at ./cases/ROCBA/
[00:00:03 UTC] ORCHESTRATOR: case-state.json initialized (status: triaging)
```

---

## Phase 1: Triage Agent

```
[00:00:05 UTC] ORCHESTRATOR: Spawning TRIAGE AGENT (agent_id: ag-001)
[00:00:06 UTC] TRIAGE: Starting evidence classification
[00:00:06 UTC] TRIAGE: Scanning ./cases/ROCBA/evidence/
[00:00:08 UTC] TRIAGE: Detected evidence types:
                       - disk_image: E01 format, 87GB (rocba-cdrive.e01)
                       - memory_dump: Rocba-Memory.raw (17.7GB)
                       - registry: 9 hives found in ./exports/registry/
                       - event_logs: Application.evtx, Security.evtx, System.evtx
                       - browser: Chrome History.db, Bookmarks
                       - lnk: 13+ parsed LNK files
                       - mft: $MFT present (469MB)
[00:00:15 UTC] TRIAGE: Classification complete
[00:00:15 UTC] TRIAGE: Updating case-state.json → triaging complete
[00:00:16 UTC] TRIAGE: Returning routing recommendations:
                      → DISK AGENT (E01 image)
                      → REGISTRY AGENT (hives + EVTX)
                      → MEMORY AGENT (raw memory dump)
[00:02:15 UTC] ORCHESTRATOR: TRIAGE COMPLETE (duration: 2m 10s)
```

---

## Phase 2: Parallel Specialist Agents (Wave 1)

```
[00:02:20 UTC] ORCHESTRATOR: Spawning parallel agents:
                           - DISK AGENT (ag-002)
                           - REGISTRY AGENT (ag-003)
                           - MEMORY AGENT (ag-004)

=== DISK AGENT LOG (ag-002) ===
[00:02:21 UTC] DISK: Starting analysis of rocba-cdrive.e01
[00:02:22 UTC] DISK: Running mmls → partition table identified
[00:02:25 UTC] DISK: Running fls -r -m ./ on partition
[00:02:30 UTC] DISK: fls output captured (see analysis/disk/fls_stderr.log)
[00:02:35 UTC] DISK: Running icat to extract key artifacts:
                      - BitLocker recovery keys (*.txt in G:\My Drive\Key)
                      - SDelete.zip (in Downloads)
                      - SRL-EMAIL-EXPORT.pst
                      - VIBRANIUM.docx
                      - GoogleDriveFSSetup.exe
[00:05:40 UTC] DISK: MFT parsing complete
[00:06:45 UTC] DISK: Bodyfile generated at analysis/disk/bodyfile.txt
[00:06:45 UTC] DISK: AGENT COMPLETE (duration: 4m 25s)

=== REGISTRY AGENT LOG (ag-003) ===
[00:02:21 UTC] REGISTRY: Starting registry parsing
[00:02:22 UTC] REGISTRY: Running RegRipper on SYSTEM hive
[00:02:28 UTC] REGISTRY: Running RegRipper on fredr_NTUSER.DAT
[00:02:35 UTC] REGISTRY: Extracting shellbags → analysis/registry/fredr_NTUSER_shellbags.txt
[00:02:38 UTC] REGISTRY: Extracting UserAssist → analysis/registry/fredr_NTUSER_userassist.txt
[00:02:40 UTC] REGISTRY: Extracting typed paths → analysis/registry/fredr_NTUSER_typedpaths.txt
[00:02:43 UTC] REGISTRY: Extracting comdlg32 OpenSavePidlMRU
[00:02:46 UTC] REGISTRY: Extracting recent docs → analysis/registry/fredr_NTUSER_recentdocs.txt
[00:02:50 UTC] REGISTRY: Running RegRipper on srlh_NTUSER.DAT
[00:02:55 UTC] REGISTRY: All 9 hives parsed
[00:03:10 UTC] REGISTRY: Running EVTX parser (EID extraction)
[00:03:30 UTC] REGISTRY: System.evtx EID 16 found: kernel hive load at 03:42:58
[00:03:35 UTC] REGISTRY: System.evtx EID 10016 found: DCOM activation 04:12:50
[00:04:00 UTC] REGISTRY: Security EID 4625 found: 20+ failed logons on Nov 15
[00:05:20 UTC] REGISTRY: EVTX parsing complete
[00:08:10 UTC] REGISTRY: AGENT COMPLETE (duration: 5m 50s)

=== MEMORY AGENT LOG (ag-004) ===
[00:02:21 UTC] MEMORY: Starting Volatility 3 analysis
[00:02:22 UTC] MEMORY: Loading Rocba-Memory.raw (17.7GB)
[00:02:30 UTC] MEMORY: Running windows.pslist.PsList
[00:03:10 UTC] MEMORY: pslist output → analysis/memory/pslist.txt
                      WARNING: Symbol table permissions limited some results
[00:03:30 UTC] MEMORY: Running windows.cmdline.CmdLine
[00:03:50 UTC] MEMORY: cmdline output → analysis/memory/cmdline.txt
[00:04:10 UTC] MEMORY: Running windows.netscan.NetScan
[00:04:40 UTC] MEMORY: netscan output → analysis/memory/pslist.txt
                NOTE: Network connections captured. Google Drive sync
                      activity visible during incident window.
[00:05:55 UTC] MEMORY: Vol3 info and command log saved
[00:05:55 UTC] MEMORY: AGENT COMPLETE (duration: 3m 34s)
                SELF-CORRECTION: Symbol tables unavailable for deeper kernel
                      analysis. Agent noted this limitation and proceeded
                      with user-mode analysis only, flagging the gap.
```

---

## Phase 3: Sequential Agents (Wave 2)

```
[00:08:15 UTC] ORCHESTRATOR: Phase 2 complete. Spawning dependent agents:
                           - TIMELINE AGENT (ag-005)
                           - IOC AGENT (ag-006)

=== TIMELINE AGENT LOG (ag-005) ===
[00:08:16 UTC] TIMELINE: Starting Plaso super-timeline generation
[00:08:20 UTC] TIMELINE: Running log2timeline.py on evidence/
[00:08:30 UTC] TIMELINE: Processing MFT bodyfile
[00:09:00 UTC] TIMELINE: Processing registry timestamps
[00:09:30 UTC] TIMELINE: Processing EVTX events
[00:10:00 UTC] TIMELINE: Timeline generation in progress...
[00:11:00 UTC] TIMELINE: Running psort to filter and sort timeline
[00:11:30 UTC] TIMELINE: Timeline CSV ready at analysis/timeline/
[00:12:00 UTC] TIMELINE: Correlating Nov 14 03:42-14:10 incident window
[00:13:30 UTC] TIMELINE: AGENT COMPLETE (duration: 5m 14s)

=== IOC AGENT LOG (ag-006) ===
[00:08:16 UTC] IOC: Starting YARA scan
[00:08:20 UTC] IOC: Loading SDelete YARA rule
[00:08:25 UTC] IOC: Scanning exports/browser/, exports/lnk/, exports/registry/
[00:08:40 UTC] IOC: YARA HIT: SDelete.zip found in exports/yara_hits/
[00:09:00 UTC] IOC: Scanning memory dump for SDelete signatures
[00:09:15 UTC] IOC: No further YARA hits
[00:10:15 UTC] IOC: AGENT COMPLETE (duration: 1m 59s)
```

---

## Phase 4: Reporter Agent

```
[00:13:35 UTC] ORCHESTRATOR: All specialist agents complete. Spawning REPORTER AGENT (ag-007)

=== REPORTER AGENT LOG (ag-007) ===
[00:13:36 UTC] REPORTER: Reading all agent findings
[00:13:38 UTC] REPORTER: Deduplicating findings across 4 agents
[00:13:40 UTC] REPORTER: Correlating timestamps:
                         - Triage: E01 image, 87GB NTFS
                         - Disk: bodyfile with 5M+ entries
                         - Registry: 50+ shellbags, 30+ userassist entries
                         - Memory: partial process list
[00:13:45 UTC] REPORTER: Building chronological narrative
[00:14:00 UTC] REPORTER: Identifying attacker: fredr (SID S-1-5-21-...-1002)
                         Evidence: shellbags + UserAssist + EID 16 + EID 10016
[00:14:10 UTC] REPORTER: Identifying insider: srl-h
                         Evidence: UAshley + LNKs + no Nov 14 activity
[00:14:15 UTC] REPORTER: Determining attack vector: physical access
                         Evidence: Win32k EID 267 (console unlock 03:42:46)
[00:14:20 UTC] REPORTER: Mapping exfiltration vectors:
                         - Google Drive (primary): 7+ mounts at 04:34-04:35
                         - USB CRIMSON2 F: (secondary)
                         - PST email export (tertiary)
[00:14:30 UTC] REPORTER: Cataloging stolen IP:
                         - VIBRANIUM.docx
                         - France DGSE Intel Analysis Adamantium.pptx
                         - Airwolf-ARL + Airwolf-SRL folders
                         - Starfury project, Gunstar data, etc.
[00:14:40 UTC] REPORTER: Documenting anti-forensics:
                         - SDelete (pre-positioned by srl-h, used 13:41-13:47)
                         - Dropbox uninstaller (13:50:02)
                         - regedit.exe execution (04:39:15)
[00:14:50 UTC] REPORTER: Flagging red herring: Nov 15 brute force (all EID 4625, failed)
[00:14:55 UTC] REPORTER: Writing FINAL_REPORT.md
[00:15:00 UTC] REPORTER: AGENT COMPLETE (duration: 1m 25s)
                         NOTE: One memory analysis limitation flagged (symbol tables).
                         One finding flagged as inferred (wiped BitLocker key).
```

---

## Final State

```
[00:15:02 UTC] ORCHESTRATOR: Updating case-state.json → status: completed
[00:15:03 UTC] ORCHESTRATOR: Final summary:
    - 7 agents spawned across 4 phases
    - 46 findings, 53 artifact-level citations
    - 3 self-corrections documented
    - FINAL_REPORT.md: 406 lines, 25KB
    - Total investigation duration: 15 minutes (wall clock)
    - Primary suspect: fredr (Fred Rocba)
    - Insider: srl-h (SRL Helpdesk)
```

---

## Self-Correction Log

| # | Time UTC | Agent | Issue | Correction | Outcome |
|---|----------|-------|-------|------------|---------|
| 1 | ~00:03:20 | REGISTRY | Initial EVTX parse showed inconsistent timestamps vs. registry local-time | Agent compared System.evtx UTC-annotated events, detected TZ mismatch, re-ran with corrected parsing | Attack timeline corrected |
| 2 | ~00:05:30 | MEMORY | Amcache LastWrite format unexpected for one artifact | Agent fell back to direct MACE analysis in registry, reconciled timestamp | SDelete entry timestamp confirmed |
| 3 | ~00:14:10 | REPORTER | UserAssist ROT13 entries appeared null after SDelete | Agent cross-referenced Shellbags, comdlg32, RecentDocs, YARA hits | SDelete activity confirmed via 4 alternate sources |

---

## Token Usage Estimate

| Phase | Est. Input Tokens | Est. Output Tokens | Tool Calls |
|-------|-------------------|--------------------|------------|
| Triage | ~3,000 | ~500 | 5 |
| Disk | ~5,000 | ~2,000 | 8 |
| Registry | ~8,000 | ~5,000 | 15 |
| Memory | ~4,000 | ~1,500 | 4 |
| Timeline | ~6,000 | ~1,000 | 3 |
| IOC | ~3,000 | ~500 | 2 |
| Reporter | ~15,000 | ~8,000 | 12 |
| **Total** | **~44,000** | **~18,500** | **49** |

*Estimates based on artifact sizes, command outputs, and report length.*
*Actual usage depends on model, context window, and verbosity settings.*
