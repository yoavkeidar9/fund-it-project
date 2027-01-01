Yoav Keidar, Hili Netz

https://github.com/yoavkeidar9/fund-it-project

## Server Setup and Troubleshooting

The server has a storage limit of 500 MB, so we changed the compression from gzip to xz.
We tested both methods on the same file and reduced its size from 11 MB to 5.7 MB.
We kept the old raw files unchanged.

The server uses Israel time, so we set cron to run every day at 11:00, which is 09:00 UTC during winter.

We tested the updated script locally and checked the cron settings on the server.
The first automatic collection ran successfully on December 1, 2026, at 09:00 UTC. All 55 job boards were collected.


### December 2026 - Coursera API failure

After the server write access was restored, Hili identified an HTTP 404 error from the Coursera Greenhouse API. The collection script stopped after 52 successful boards without saving a snapshot.

On December 29, Yoav reproduced the error and updated collect.sh with assistance from ChatGPT to handle individual board failures without stopping the entire collection.

Failed requests are recorded with ok=false and jobs_count=null, preventing missing data from being interpreted as zero job openings. If all boards fail, no snapshot is saved.

A manual collection on December 29 at 11:44 UTC produced a valid snapshot with 55 board records, 54 successful requests, one failed request and 8,331 job records.

Historical raw files were not modified. The Coursera API issue remains unresolved.
No snapshots were found for December 20-28, 2026. The scheduled 09:00 UTC snapshot on December 29 was also missing. Collection resumed manually at 11:44 UTC on December 29. The exact cause of each missed collection has not been established.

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


## Docker Setup

The project can run inside a Docker container based on Ubuntu Noble.

Build the image:

```bash
docker build -t fund-it-project .
```

Run the complete pipeline:

```bash
docker run --rm fund-it-project
```

The container runs collect.sh, normalise.sh and analyse.sh sequentially. A successful test on January 1, 2027 collected 54 of 55 job boards and generated findings.json.

The existing Coursera HTTP 404 error was handled without interrupting the pipeline.

Files generated during this test remain inside the temporary container and are removed when it exits.
