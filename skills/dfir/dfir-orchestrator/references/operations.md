
# case state management operations
## operations available via the `orchestrator` agent (you as the controller)

### initialize case
1. verify if a cases directory exist; if not create `./cases`.
2. run `python3 ~/.hermes/skills/dfir/dfir-orchestrator/scripts/dfir-case-init.py "<case name>"`
3. read the output `case_id`.
4. update hermes memory with active `case_id: <uuid>`.
5. inform user the case is ready.

### ingest evidence (read-only, hash-verified)
1. accept `evidence_path` and `type` (memory|disk|registry|logs|network|other).
2. compute hashes:
```bash
md5sum <path>
sha256sum <path>
```
3. copy file(s) into `./cases/<case_id>/evidence/`. 
4. recompute hashes on copy; assert integrity. fail fast if mismatch.
5. read `case-state.json`.
6. append to `evidence_items` with full metadata (type, path, original_path, hashes, verified, priority: "high").
7. write back `case-state.json`.
8. update timeline: `evidence ingested: <path>`.

### spawn triage agent
1. pass `evidence_path` and `case_id`.
2. await classification result.
3. capture: `evidence_type`, `priority`, `routing` (list of agent types), any `immediate_indicators`.
4. write triage result back to case-state.json under `triage`.

### spawn specialist agents (after triage)
1. based on `routing`, create `task_descriptions` (max 3 parallel, per hermes delegation limit).
2. use `delegate_task()` with the relevant skill loaded (e.g., `dfir-agent-memory`).
3. save each agent output to `./cases/<case_id>/analysis/<agent_type>/findings.json`.
4. when all agents complete:
   a. read each findings file.
   b. update `case-state.json` with agent `status: "completed"`.
   c. append agent `findings` to `agents[].findings`.
   d. add timeline event: `<agent_type> completed`.
5. if any agent fails:
   a. capture stderr to `./cases/<case_id>/analysis/<agent_type>/error.log`.
   b. retry up to 2x after diagnosing error.
   c. if still failing, mark dependent downstream agents as blocked.
   d. report blocker to user without halting independent workstreams.

### spawn timeline agent (if disk/registry produced artifacts)
1. check `case-state.json` for completed disk/registry agents.
2. if bodyfile/memory_bodyfile or registry hives exist, queue timeline agent.
3. await results.

### spawn ioc agent (if any agent returned suspicious findings)
1. if `findings` contains `severity >= high`, automatically queue IOC agent.
2. pass artifact locations of interest.
3. await results.

### spawn reporter agent (all complete)
1. read all `findings.json` from `./cases/<case_id>/analysis/`.
2. spawn reporter agent with full context.
3. await `FINAL_REPORT.md`.
4. write to `./cases/<case_id>/reports/FINAL_REPORT.md`.
5. update `case-state.json` -> `status: "completed"`.
6. present report to user.
