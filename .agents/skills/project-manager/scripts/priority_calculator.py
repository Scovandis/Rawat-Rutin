#!/usr/bin/env python3
"""
Priority Calculator for Project Management
Supported Modes:
1. Standard Startup PM Matrix: Score = (Impact * Urgency * Risk) / Effort
2. RICE Scoring: Score = (Reach * Impact * Confidence) / Effort
Scale: 1 (Lowest) to 5 (Highest) unless specified otherwise.
"""

import sys
import json
import argparse
from typing import List, Dict

def calculate_score(impact: float, urgency: float, risk: float, effort: float) -> float:
    effort = max(effort, 0.5)  # Prevent division by zero
    return round((impact * urgency * risk) / effort, 2)

def calculate_rice_score(reach: float, impact: float, confidence: float, effort: float) -> float:
    effort = max(effort, 0.5)
    return round((reach * impact * (confidence / 100.0)) / effort, 2)

def determine_priority_tier(score: float) -> str:
    if score >= 30.0:
        return "P1 - Critical"
    elif score >= 15.0:
        return "P2 - High"
    elif score >= 6.0:
        return "P3 - Medium"
    else:
        return "P4 - Low"

def process_tasks(tasks: List[Dict]) -> List[Dict]:
    scored_tasks = []
    for t in tasks:
        score = calculate_score(
            impact=float(t.get("impact", 3)),
            urgency=float(t.get("urgency", 3)),
            risk=float(t.get("risk", 3)),
            effort=float(t.get("effort", 3))
        )
        tier = determine_priority_tier(score)
        scored_tasks.append({
            "name": t.get("name", "Untitled Task"),
            "impact": t.get("impact", 3),
            "urgency": t.get("urgency", 3),
            "risk": t.get("risk", 3),
            "effort": t.get("effort", 3),
            "score": score,
            "tier": tier
        })
    scored_tasks.sort(key=lambda x: x["score"], reverse=True)
    return scored_tasks

def process_rice_tasks(tasks: List[Dict]) -> List[Dict]:
    scored = []
    for t in tasks:
        reach = float(t.get("reach", 100))
        impact = float(t.get("impact", 3)) # 0.25 (minimal), 0.5 (low), 1 (medium), 2 (high), 3 (massive)
        confidence = float(t.get("confidence", 80)) # percentage 0-100
        effort = float(t.get("effort", 1)) # person-months / sprints
        score = calculate_rice_score(reach, impact, confidence, effort)
        scored.append({
            "name": t.get("name", "Untitled Task"),
            "reach": reach,
            "impact": impact,
            "confidence": f"{confidence}%",
            "effort": effort,
            "score": score
        })
    scored.sort(key=lambda x: x["score"], reverse=True)
    return scored

def format_markdown_table(scored_tasks: List[Dict]) -> str:
    lines = [
        "| Rank | Task Name | Impact | Urgency | Risk | Effort | Score | Priority Tier |",
        "| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :--- |"
    ]
    for idx, t in enumerate(scored_tasks, start=1):
        lines.append(
            f"| {idx} | {t['name']} | {t['impact']} | {t['urgency']} | {t['risk']} | {t['effort']} | **{t['score']}** | {t['tier']} |"
        )
    return "\n".join(lines)

def format_rice_markdown_table(scored_tasks: List[Dict]) -> str:
    lines = [
        "| Rank | Feature / Inisiatif | Reach | Impact | Confidence | Effort | RICE Score |",
        "| :---: | :--- | :---: | :---: | :---: | :---: | :---: |"
    ]
    for idx, t in enumerate(scored_tasks, start=1):
        lines.append(
            f"| {idx} | {t['name']} | {t['reach']} | {t['impact']} | {t['confidence']} | {t['effort']} | **{t['score']}** |"
        )
    return "\n".join(lines)

def main():
    parser = argparse.ArgumentParser(description="Calculate Project Priority Scores")
    parser.add_argument("--json", type=str, help="JSON string or file path containing tasks list")
    parser.add_argument("--rice", action="store_true", help="Use RICE calculation mode")
    parser.add_argument("--demo", action="store_true", help="Run with demonstration tasks")
    args = parser.parse_args()

    sample_tasks = [
        {"name": "Fix Payment Webhook Timeout", "impact": 5, "urgency": 5, "risk": 4, "effort": 2},
        {"name": "Add Dark Mode Theme", "impact": 2, "urgency": 1, "risk": 1, "effort": 3},
        {"name": "Implement KYC Verification Flow", "impact": 5, "urgency": 4, "risk": 5, "effort": 4},
        {"name": "Export PDF Booking Receipt", "impact": 3, "urgency": 2, "risk": 2, "effort": 2},
        {"name": "Security Audit Pre-release", "impact": 5, "urgency": 5, "risk": 5, "effort": 3}
    ]

    sample_rice_tasks = [
        {"name": "Ekspor Laporan Rekonsiliasi Otomatis", "reach": 500, "impact": 3, "confidence": 90, "effort": 2},
        {"name": "Integrasi Pembayaran EDC Terminal", "reach": 2000, "impact": 3, "confidence": 80, "effort": 3},
        {"name": "Redesign Halaman Profil User", "reach": 1500, "impact": 1, "confidence": 70, "effort": 2},
        {"name": "Push Notification Promo Diskon", "reach": 5000, "impact": 2, "confidence": 60, "effort": 1}
    ]

    if args.rice:
        tasks_to_process = sample_rice_tasks
        if args.json:
            try:
                with open(args.json, "r", encoding="utf-8") as f:
                    tasks_to_process = json.load(f)
            except Exception:
                tasks_to_process = json.loads(args.json)
        results = process_rice_tasks(tasks_to_process)
        print("\n# RICE Prioritization Results\n")
        print(format_rice_markdown_table(results))
    else:
        tasks_to_process = sample_tasks
        if args.json:
            try:
                with open(args.json, "r", encoding="utf-8") as f:
                    tasks_to_process = json.load(f)
            except Exception:
                tasks_to_process = json.loads(args.json)
        results = process_tasks(tasks_to_process)
        print("\n# Priority Scoring Results (Standard Startup Matrix)\n")
        print(format_markdown_table(results))

if __name__ == "__main__":
    main()
