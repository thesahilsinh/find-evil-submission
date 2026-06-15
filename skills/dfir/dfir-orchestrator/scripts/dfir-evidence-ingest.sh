 #!/bin/bash
## Evidence ingestion script for the dfir orchestrator
## Usage: dfir-evidence-ingest.sh <Case_id> <Evidence_path> <Type>
## Types: disk | memory | logs | network | registry | filesystem

Set -Eeuo pipefail

Case_id="$1"
Evidence_path="$2"
Type="$3"
Case_file="./cases/${Case_id}/metadata/case-state.json"

If [[ ! -f "${Case_file}" ]]; Then
  echo "error: case ${Case_id} does not exist"
  exit 1
Fi

Evidence_id=$(uuidgen)
Uh=$(sha256sum "${Evidence_path}" 2>/dev/null | awk '{print $1}')
Um=$(md5sum "${Evidence_path}" 2>/dev/null | awk '{print $1}')
Ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)

## Ingest evidence (copy with hash verification)
Target="./cases/${Case_id}/evidence/$(basename ${Evidence_path})"
Cp "${Evidence_path}" "${Target}"

## Compute post-copy hash
Th=$(sha256sum "${Target}" | awk '{print $1}')
If [[ "${Uh}" != "${Th}" ]]; Then
  echo "error: hash mismatch during ingest!"
  exit 1
Fi

## Log to case state (appended to evidence_items array)
Read -r -d '' Evidence_json <<EOF
  {
    "evidence_id": "${Evidence_id}",
    "type": "${Type}",
    "path": "${Target}",
    "original_path": "${Evidence_path}",
    "acquired_by": "orchestrator-ingest",
    "acquired_at": "${Ts}",
    "hash_md5": "${Um}",
    "hash_sha256": "${Uh}",
    "verified": true,
    "routing": {
      "assigned_to": "pending",
      "priority": "high",
      "status": "queued"
    }
  }
EOF

Echo "[*] Evidence ingested: ${Evidence_id}"
Echo "[*]    path: ${Target}"
Echo "[*]  sha256: ${Uh}"
Echo "[*]   status: verif"
Echo ""
Echo ">>> Append the following to your case-state.json evidence_items array:"
Echo "${Evidence_json}"
