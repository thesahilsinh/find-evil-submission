"!/bin/bash
## Dfir Case Orchestrator Bootstrap
## Usage: dfir-case-init.sh <Evidence_source> [<Optional_case_name>]

Set -Eeuo pipefail

Case_id=$(uuidgen)
Case_name="${2:-DFIR-Auto-$(date -u +%Y%m%d-%H%M%S)}"
Case_dir="./cases/${Case_id}"
Echo "[*] initializing case: ${Case_name} (${Case_id})"

Mkdir -p "${Case_dir}"
Mkdir -p "${Case_dir}/evidence"
Mkdir -p "${Case_dir}/reports"
Mkdir -p "${Case_dir}/analysis"
Mkdir -p "${Case_dir}/exports"
Mkdir -p "${Case_dir}/metadata"
Tc=$(date -u +%Y-%m-%dT%H:%M:%SZ)
Read -r -d '' Case_json <<EOF
{
  "case_id": "${Case_id}",
  "case_name": "${Case_name}",
  "created_at": "${Tc}",
  "status": "initialized",
  "evidence_items": [],
  "agents": [],
  "timeline": {
    "events": [
      {
        "timestamp": "${Tc}",
        "agent": "orchestrator",
        "event": "Case initialized via dfir-case-init.sh"
      }
    ]
  },
  "final_report": {
    "path": "${Case_dir}/reports/FINAL_REPORT.md",
    "status": "pending"
  }
}
EOF
Echo "${Case_json}" > "${Case_dir}/metadata/case-state.json"
Echo "[*] Case state created at: ${Case_dir}/metadata/case-state.json"
Echo "[*] Stage evidence at: ${Case_dir}/evidence/"
Echo "[*] case_id: ${Case_id} - use this for all subsequent operations"
