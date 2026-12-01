Yoav Keidar, Hili Netz

https://github.com/yoavkeidar9/fund-it-project

## Server Setup and Troubleshooting

The server has a storage limit of 500 MB, so we changed the compression from gzip to xz.
We tested both methods on the same file and reduced its size from 11 MB to 5.7 MB.
We kept the old raw files unchanged.

The server uses Israel time, so we set cron to run every day at 11:00, which is 09:00 UTC during winter.

We tested the updated script locally and checked the cron settings on the server.
The first automatic collection ran successfully on December 1, 2026, at 09:00 UTC. All 55 job boards were collected.

