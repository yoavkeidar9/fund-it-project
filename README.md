Yoav Keidar, Hili Netz

https://github.com/yoavkeidar9/fund-it-project

## Server Setup and Troubleshooting

The server has a storage limit of 500 MB, so we changed the compression from gzip to xz.
We tested both methods on the same file and reduced its size from 11 MB to 5.7 MB.
We kept the old raw files unchanged.

The server uses Israel time, so we set cron to run every day at 11:00, which is 09:00 UTC during winter.

We tested the updated script locally and checked the cron settings on the server.
The first automatic collection ran successfully on December 1, 2026, at 09:00 UTC. All 55 job boards were collected.

## Data Analysis

The analyse.sh script reads data/dataset.csv and generates
data/findings.json for the future project dashboard.

We use Python within Bash because the CSV contains quoted
fields with commas, and comparing job postings across
snapshots requires reliable CSV parsing and set operations.

The analysis includes daily hiring trends, company
comparisons, newly observed postings, job categories,
locations and early-career positions.

Early-career positions and job categories are classified
using keywords in job titles.

Changes are calculated only for boards observed in both
snapshots. Job postings do not represent actual hires.
Revenue growth analysis requires additional financial data.
