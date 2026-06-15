# System Architecture

## High-Level Data Flow

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        FORENSIC INVESTIGATION SYSTEM                     │
│                         (SANS SIFT Workstation)                          │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  ORCHESTRATOR (dfir-orchestrator)                                        │
│  - Manages case lifecycle                                                │
│  - Maintains case-state.json (source of truth)                           │
│  - Spawns specialist agents via delegate_task()                          │
│  - Enforces max 3 concurrent agents                                      │
│  - Coordinates parallel → sequential phases                               │
└──────────────┬──────────────────────────────────┬───────────────────────┘
               │                                  │
     Phase 1: Triage                  Phase 2: Parallel Specialist Agents
               │                                  │
               ▼                                  ▼
    ┌─────────────────────┐      ┌──────────────────────────────────────────┐
    │  TRIAGE AGENT       │      │  DISK AGENT        │ REGISTRY AGENT     │
    │  (dfir-triage)      │      │  (dfir-agent-disk) │ (dfir-agent-registry)│
    │                     │      │                    │                     │
    │  - Classify evid.   │      │  - TSK / fls / icat│ - RegRipper         │
    │  - Detect type      │─────▶│  - MFT parsing     │ - EZ Tools          │
    │  - Route to specs   │      │  - File carving    │ - Shellbags         │
    └─────────────────────┘      │  - bodyfile gen    │ - UserAssist        │
                                  │                    │ - Amcache           │
                                  └────────────────────┴────────────────────┘
                                                            │
                                          Phase 3: Sequential Agents
                                                            │
                                          ┌─────────────────┴──────────────┐
                                          │  TIMELINE AGENT  │  IOC AGENT   │
                                          │  (dfir-agent-    │ (dfir-agent-  │
                                          │   timeline)      │   ioc)        │
                                          │                  │              │
                                          │  - Plaso super-  │ - YARA        │
                                          │    timeline      │ - IOC match   │
                                          │  - Correlation   │ - Community   │
                                          │  - Filtering     │   rulesets    │
                                          └─────────────────┴──────────────┘
                                                            │
                                                             ▼
                                                    ┌───────────────────┐
                                                    │  REPORTER AGENT   │
                                                    │ (dfir-agent-      │
                                                    │  reporter)        │
                                                    │                   │
                                                    │  - Deduplicate    │
                                                    │  - Correlate      │
                                                    │  - Build narrative│
                                                    │  - Produce        │
                                                    │   FINAL_REPORT.md │
                                                    └───────────────────┘
```

## Component Breakdown

```
┌───────────────────────────────────────────────────────────────────────────┐
│ AGENT LAYER                                                                 │
├────────────────────┬──────────────────────────────────────────────────────┤
│ Orchestrator       │ Primary controller. Reads/writes case-state.json.   │
│                    │ Spawns Triage first, then up to 3 parallel +        │
│                    │ dependent sequential agents.                        │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Triage Agent       │ Evidence intake & classification. First agent to   │
│                    │ run on any new case. Detects disk images, memory   │
│                    │ dumps, registry hives, EVTX logs, browser data.    │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Disk Agent         │ The Sleuth Kit (fls, icat, mmls, fsstat).          │
│                    │ Parses NTFS/E01 images. Generates bodyfile for     │
│                    │ timeline. Extracts files from unallocated space.   │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Registry Agent     │ RegRipper + EZ Tools. Parses SAM, SECURITY,       │
│                    │ SOFTWARE, SYSTEM, NTUSER.DAT, UsrClass.dat.        │
│                    │ Extracts: shellbags, UserAssist, typed paths,      │
│                    │ RunMRU, recent docs, comdlg32, Amcache.            │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Memory Agent       │ Volatility 3. Process list (pslist), network       │
│                    │ connections (netscan), command line (cmdline),     │
│                    │ Memory Baseliner comparison.                       │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Timeline Agent     │ Plaso / log2timeline. Super-timeline from MFT +    │
│                    │ registry + EVTX. CSV output sorted by timestamp.   │
├────────────────────┼──────────────────────────────────────────────────────┤
│ IOC Agent          │ YARA + community rulesets. Scans all extracted     │
│                    │ artifacts for known malware, tools, IOCs.           │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Reporter Agent     │ Final report. Reads all findings, deduplicates,    │
│                    │ correlates timestamps, builds narrative, writes    │
│                    │ FINAL_REPORT.md with full artifact attribution.     │
└────────────────────┴──────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────────────────────────┐
│ EVIDENCE LAYER                                                              │
├────────────────────┬──────────────────────────────────────────────────────┤
│ Input              │ Disk images (.E01/.E01), memory dumps (.raw/.7z),  │
│                    │ registry hives (.DAT/.hve), EVTX logs, browser     │
│                    │ artifacts, prefetch, LNK files, MFT.               │
│                    │ READ-ONLY — agents never modify evidence.           │
├────────────────────┼──────────────────────────────────────────────────────┤
│ Output             │ ./analysis/ — agent findings (CSV, TXT, JSON)      │
│                    │ ./exports/  — extracted artifacts                   │
│                    │ ./reports/  — FINAL_REPORT.md                      │
│                    │ ./metadata/ — case-state.json, hashes              │
└────────────────────┴──────────────────────────────────────────────────────┘

┌───────────────────────────────────────────────────────────────────────────┐
│ SECURITY BOUNDARIES                                                          │
├────────────────────┬──────────────────────────────────────────────────────┤
│ Read boundary      │ Agents read ONLY from: ./evidence/ and ./exports/  │
│ Write boundary     │ Agents write ONLY to: ./analysis/ and ./reports/   │
│ State ownership    │ Orchestrator is the ONLY agent that reads/writes   │
│                    │ case-state.json                                    │
│ Chain of custody   │ SHA-256 hashes recorded in metadata/evidence-hashes │
└────────────────────┴──────────────────────────────────────────────────────┘
```

## Security & Access Boundaries

```
┌─────────────┐     READ ONLY      ┌──────────────┐    WRITE ONLY    ┌───────────┐
│  Evidence    │ ─────────────────▶ │   Agents     │ ────────────────▶ │  Analysis │
│  Directory   │                    │              │                   │ Directory  │
│  (immutable) │                    │  (stateless) │                   │ (isolated) │
└─────────────┘                    └──────────────┘                   └───────────┘
       ▲                                                                   ▲
       │                                                                   │
       │            ┌────────────────────────────────┐                    │
       └────────────│ Orchestrator (only writer to  │────────────────────┘
                    │    case-state.json)            │
                    └────────────────────────────────┘
```

## Key Design Decisions

1. **Stateless specialists:** Each agent reads evidence and returns findings. No shared mutable state — this prevents cross-contamination and makes agents independently testable.

2. **Case-state.json as single source of truth:** The orchestrator maintains one JSON file tracking all evidence, agent status, and findings. If corrupted, rebuild is possible from filesystem scanning.

3. **Max 3 concurrent agents:** Hermes Agent's `delegation.max_concurrent_children` is set to 3. The orchestrator respects this limit and stages agents in waves.

4. **Evidence never modified:** All write operations target `./analysis/` only. This preserves chain of custody and makes audits reproducible.

5. **Artifact-level attribution:** Every finding in the final report references specific files, hives, offsets, or log entries — no claims without evidence.
