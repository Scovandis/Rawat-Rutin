#!/usr/bin/env python3
"""
Risk Assessment Tool for Project Management
Calculates Risk Severity = Likelihood (1-5) * Impact (1-5)
Outputs formatted Risk Register table.
"""

import sys
import json
import argparse
from typing import List, Dict

def calculate_risk_level(score: int) -> str:
    if score >= 15:
        return "🔴 Critical"
    elif score >= 10:
        return "🟠 High"
    elif score >= 5:
        return "🟡 Medium"
    else:
        return "🟢 Low"

def process_risks(risks: List[Dict]) -> List[Dict]:
    processed = []
    for r in risks:
        l = int(r.get("likelihood", 3))
        i = int(r.get("impact", 3))
        score = l * i
        processed.append({
            "id": r.get("id", "R-XX"),
            "category": r.get("category", "General"),
            "description": r.get("description", "Unnamed risk"),
            "likelihood": l,
            "impact": i,
            "score": score,
            "level": calculate_risk_level(score),
            "mitigation": r.get("mitigation", "TBD"),
            "owner": r.get("owner", "@PM"),
            "status": r.get("status", "Open")
        })
    processed.sort(key=lambda x: x["score"], reverse=True)
    return processed

def format_markdown_register(risks: List[Dict]) -> str:
    lines = [
        "| ID | Kategori | Deskripsi Risiko | L (1-5) | I (1-5) | Skor | Level | Mitigasi | Owner | Status |",
        "| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- | :---: | :---: |"
    ]
    for r in risks:
        lines.append(
            f"| {r['id']} | {r['category']} | {r['description']} | {r['likelihood']} | {r['impact']} | **{r['score']}** | {r['level']} | {r['mitigation']} | {r['owner']} | {r['status']} |"
        )
    return "\n".join(lines)

def main():
    parser = argparse.ArgumentParser(description="Process and Format Risk Register")
    parser.add_argument("--json", type=str, help="JSON string or file path containing risks list")
    args = parser.parse_args()

    sample_risks = [
        {
            "id": "R-01",
            "category": "Technical",
            "description": "Third-party payment gateway sering downtime saat jam sibuk",
            "likelihood": 4,
            "impact": 5,
            "mitigation": "Sediakan fallback payment gateway sekunder & auto-retry",
            "owner": "@BackendLead",
            "status": "Open"
        },
        {
            "id": "R-02",
            "category": "Schedule",
            "description": "Sertifikasi security audit memakan waktu lebih lama dari estimasi",
            "likelihood": 3,
            "impact": 4,
            "mitigation": "Mulai audit lebih awal di minggu ke-2 fase pengembangan",
            "owner": "@PM",
            "status": "Open"
        },
        {
            "id": "R-03",
            "category": "Resource",
            "description": "Frontend engineer cuti sakit saat masa regression test",
            "likelihood": 2,
            "impact": 3,
            "mitigation": "Pastikan pair-programming & dokumentasi modularitas komponen",
            "owner": "@FrontendLead",
            "status": "Open"
        }
    ]

    risks_to_process = sample_risks
    if args.json:
        try:
            with open(args.json, "r", encoding="utf-8") as f:
                risks_to_process = json.load(f)
        except Exception:
            risks_to_process = json.loads(args.json)

    results = process_risks(risks_to_process)
    print("\n# Risk Register Matrix\n")
    print(format_markdown_register(results))

if __name__ == "__main__":
    main()
