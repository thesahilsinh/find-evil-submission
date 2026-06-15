#!/usr/bin/env python3
"""
dfir-case-init.py — Bootstrap a new DFIR investigation case.
Usage:  python3 dfir-case-init.py "Case Name"
"""
import sys, os, uuid, json
from datetime import datetime, timezone

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 dfir-case-init.py <Case Name>")
        sys.exit(1)
    
    case_name = " ".join(sys.argv[1:])
    case_id = str(uuid.uuid4())
    tc = datetime.now(timezone.utc).isoformat().replace("+", "Z")
    
    case_dir = os.path.join(".", "cases", case_id)
    dirs = [
        os.path.join(case_dir, "evidence"),
        os.path.join(case_dir, "reports"),
        os.path.join(case_dir, "analysis"),
        os.path.join(case_dir, "exports"),
        os.path.join(case_dir, "metadata"),
        os.path.join(case_dir, "logs"),
    ]
    for d in dirs:
        os.makedirs(d, exist_ok=True)
    
    case_state = {
        "case_id": case_id,
        "case_name": case_name,
        "created_at": tc,
        "status": "initialized",
        "evidence_items": [],
        "agents": [],
        "timeline": {"events": [{"timestamp": tc, "agent": "orchestrator", "event": f"Case initialized: {case_name}"}]},
        "final_report": {"path": os.path.join(case_dir, "reports", "FINAL_REPORT.md"), "status": "pending"}
    }
    
    state_path = os.path.join(case_dir, "metadata", "case-state.json")
    with open(state_path, "w") as f:
        json.dump(case_state, f, indent=2, default=str)
    
    print(f"[*] Case initialized: {case_name}")
    print(f"[*] case_id: {case_id}")
    print(f"[*] Case state: {state_path}")
    print(f"[*] Stage evidence at: {os.path.join(case_dir, 'evidence/')}")
    print(f"[*] Use case_id for all subsequent operations")

if __name__ == "__main__":
    main()
