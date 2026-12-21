# 05. December 2026: fresh install on a second lab server

**Dates:** Dec 12 to Dec 21, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `b17db116`.

I reinstalled StarkGrid Core from scratch on a different lab server, under stricter operating rules: the source is fingerprinted and sealed, every change step is a scripted command I run myself, and each step is checked afterwards by a read-only verification run.

| Milestone | Date | Result |
|---|---|---|
| First run accepted | Dec 16 | One small batch ingested once; consumer lag 0, dead-letter 0, vector count equal to knowledge-record count, search UI answering |
| Recovery after a power outage | Dec 16 | Services restarted cleanly with the documented stop and start steps; no batch was ingested twice |
| Backup and restore test | Dec 21 | Restore matched the backup with 0 differences across 2,454 files and 791 folders |
| Second batch | Dec 21 | Ingested once; 14 documents across both batches searchable |

## Known limits, stated as of Dec 21

- Search only sees documents that existed when it started, so a restart follows each new batch.
- One storage save step fails every 60 seconds because of a user-name setting; vectors are not affected.
- Core does not start by itself after a reboot yet.

## Limits of this record

These are small batches (my own daily briefing documents), so this record shows a clean install and safe operation, not performance. The August results above remain the performance figures.
