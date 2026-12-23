
#!/bin/bash

set -e
cd "$(dirname "$0")"

python3 <<'PYTHON'
import csv
import json
import re
from collections import defaultdict, Counter
from datetime import date

def early_career(title):
    return bool(re.search(
        r"\b(junior|intern|internship|entry[- ]level|new grad|graduate|student|apprentice)\b",
        title.lower()
    ))

def job_category(title):
    title = title.lower()

    categories = {
        "Engineering": r"engineer|developer|software",
        "Data & AI": r"data|machine learning|analyst|scientist",
        "Sales": r"sales|account executive|business development",
        "Marketing": r"marketing|seo|growth",
        "Product": r"product manager|product owner",
        "Finance": r"finance|accountant|accounting",
        "Operations": r"operations|support"
    }

    for category, pattern in categories.items():
        if re.search(pattern, title):
            return category

    return "Other"

snapshots = defaultdict(dict)

with open("data/dataset.csv", encoding="utf-8") as file:
    for row in csv.DictReader(file):
        day = row["snapshot_utc"][:10]

        key = (
            row["ticker"],
            row["board_token"],
            row["job_id"]
        )

        snapshots[day][key] = row

days = sorted(snapshots)

if not days:
    raise SystemExit("Error: dataset is empty")

daily = []
seen = set()
new_by_company = Counter()
junior_new_by_company = Counter()
previous = {}
previous_day = None

for day in days:
    current = snapshots[day]

    current_boards = {key[:2] for key in current}
    previous_boards = {key[:2] for key in previous}

    comparable = current_boards & previous_boards

    added = {
        key for key in current.keys() - previous.keys()
        if key[:2] in comparable
    }

    removed = {
        key for key in previous.keys() - current.keys()
        if key[:2] in comparable
    }

    new = added - seen

    junior_count = sum(
        early_career(row["title"]) for row in current.values()
    )

    for key in new:
        new_by_company[key[0]] += 1

        if early_career(current[key]["title"]):
            junior_new_by_company[key[0]] += 1

    daily.append({
        "date": day,
        "previous_date": previous_day,
        "open_jobs": len(current),
        "observed_boards": len(current_boards),
        "comparable_boards": len(comparable),
        "new_jobs": len(new) if previous_day else None,
        "removed_jobs": len(removed) if previous_day else None,
        "early_career_jobs": junior_count,
        "early_career_pct": round(
            100 * junior_count / len(current), 2
        )
    })

    seen.update(current)
    previous = current
    previous_day = day

latest = snapshots[days[-1]]

company_jobs = Counter(
    row["ticker"] for row in latest.values()
)

locations = Counter(
    row["location"] or "Unknown"
    for row in latest.values()
)

categories = Counter(
    job_category(row["title"])
    for row in latest.values()
)

companies = []

for ticker, count in company_jobs.most_common():
    new_count = new_by_company[ticker]
    junior_new = junior_new_by_company[ticker]

    companies.append({
        "ticker": ticker,
        "open_jobs": count,
        "new_jobs": new_count,
        "new_early_career_jobs": junior_new,
        "new_early_career_pct": round(
            100 * junior_new / new_count, 2
        ) if new_count else None
    })

findings = {
    "summary": {
        "first_date": days[0],
        "last_date": days[-1],
        "snapshot_days": len(days),
        "total_unique_board_postings": len(seen)
    },
    "daily_trends": daily,
    "companies": companies,
    "top_locations": [
        {"location": name, "jobs": count}
        for name, count in locations.most_common(20)
    ],
    "job_categories": [
        {"category": name, "jobs": count}
        for name, count in categories.most_common()
    ],
    "limitations": [
        "Early-career and job categories are inferred from titles.",
        "Changes are compared only across boards observed in both snapshots.",
        "New jobs are newly observed advertisements, not actual hires.",
        "Revenue growth data is not included in the current dataset."
    ]
}

with open("data/findings.json", "w", encoding="utf-8") as file:
    json.dump(findings, file, indent=2, ensure_ascii=False)

print("Analysis completed: data/findings.json")
PYTHON
