# StarkGrid Core: measured results

[![checks](https://github.com/qmcclellan/starkgrid-core-results/actions/workflows/checks.yml/badge.svg)](https://github.com/qmcclellan/starkgrid-core-results/actions/workflows/checks.yml)

Lab results for StarkGrid Core, the document pipeline behind StarkGrid. The code is private. This repo shows what I measured, how I measured it, and where the numbers stop.

## In one minute

- **What StarkGrid is:** an on-premises document intelligence platform for organizations that can't send their documents to the cloud. StarkGrid Core is its pipeline: Java services on Kafka that take in files, extract text (with GPU OCR for scans and images), classify them, build vectors and make them searchable.
- **Headline result:** 155 real mixed files (100 MB, 40 needing OCR) were all queryable 43 seconds after release, with 0 failures and every file accounted for by its SHA-256 fingerprint.
- **How the tests work:** every run starts from an empty broker and empty state, counts every document at every stage, and fails if a single file is missing, duplicated or sent to a dead-letter queue.
- **Who measured it:** me. All figures are **self-reported** single-server lab results, written down when each test ran and tied to a pinned commit of the private code. They are not independently reproduced.

## Results at a glance (self-reported)

| Test | Result | Date | Details |
|---|---|---|---|
| 155 real mixed files (100 MB, 40 needing GPU OCR) | 155 of 155 queryable in 43 s, 0 failures, every file matched by SHA-256 | Aug 27, 2026 | [results/01](results/01-mixed-real-files-155.md) |
| Scale on small text files | 1,000 documents queryable in 115 s, 0 failures | Aug 26, 2026 | [results/02](results/02-scale-synthetic-100-500-1000.md) |
| GPU OCR capacity | Default settings ran an 8 GB GPU out of memory; 2 workers passed 100 of 100 | Aug 27, 2026 | [results/03](results/03-gpu-ocr-capacity.md) |
| Read-side demo walkthrough | 8 of 8 steps, 19 checked assertions, 0 failures; no slowdown in 5 benchmark scenarios | Aug 23, 2026 | [results/04](results/04-read-side-demo.md) |
| December 2026 reinstall | Fresh install, backup restore with 0 differences over 2,454 files, real batches searchable | Dec 12 to 21, 2026 | [results/05](results/05-december-2026-reinstall.md) |

Each results page gives the commit tested, the full numbers and its own limits.

## How the results were measured

- Each run used a clean checkout at a pinned commit, a freshly created Kafka-compatible broker and an empty state folder.
- Every document got a SHA-256 fingerprint at intake. At the end, the fingerprints in the registry had to match the source set exactly.
- Event counts were read from the broker at every stage and had to match the source count.
- Any dead-letter record failed the run.
- Thresholds and test data were fixed before each run. When a run failed, the failure stayed in the record and the cause was fixed in code, not by changing the test.

Search quality is tested against frozen question sets pinned by hash. Those scores are not published here yet. Full details: [method/how-results-were-measured.md](method/how-results-were-measured.md).

## Check it yourself

You can't rerun the tests without the private code. You can check that the records in this repo haven't changed since they were committed:

```sh
git clone https://github.com/qmcclellan/starkgrid-core-results
cd starkgrid-core-results
sha256sum -c SHA256SUMS          # every results, method and evidence file should print OK
scripts/public-safety-scan.sh    # should print "public-safety scan: clean"
```

The same two checks run in GitHub Actions on every push (the badge at the top).

- The read-side demo record in `evidence/` is the record I approved on Aug 23, 2026, except that on Dec 21, 2026 two mentions of a lab server by name were changed to "lab server". Its SHA-256 is now `341b9905e8344e0af4df3bfe71abcb08e6d16c68fa18c8a387f30cf75d5003c8` (the approved original was `53f9e3dad6645d7ff2a73902a1c58421498260036ab37ba1b840d36d2f73eaf3`).
- The safety scan fails the build if any file contains a private network address, an internal path, an email address or a key-like string.

## What these numbers are not

They are single-server lab results, run by me. They are not production service levels, not cloud-scale performance, and two or three data points are not a scaling law. Search quality scores are not claimed.

## Hardware used in August 2026

One used lab server: 40 logical CPUs, NVIDIA GTX 1080 with 8 GB, Docker, Java 21, a local Redpanda (Kafka-compatible) broker.

## What's in this repo

| Path | What it holds |
|---|---|
| `results/` | One page per test: numbers, commit tested, limits |
| `method/` | How runs and search quality tests are set up |
| `evidence/` | The full Aug 23, 2026 read-side demo record |
| `SHA256SUMS` | Hashes of every file in `results/`, `method/` and `evidence/` |
| `scripts/public-safety-scan.sh` | The scan that keeps private details out |
| `.github/workflows/checks.yml` | Runs the hash check and the scan on every push |

Not shared: the Core source code, the real documents used in results/01, and any details of my lab network.

## More about StarkGrid

- [StarkGrid on my site](https://quentinmcclellan.com/starkgrid.html): the project overview and case study.
- [Forge](https://github.com/qmcclellan/forge): project scaffolding tool used around StarkGrid, with tests in CI.
- [SRE Log Pipeline](https://github.com/qmcclellan/sre-log-pipeline-public): log evidence pipeline with a StarkGrid adapter, with tests in CI.

Built and measured by Quentin McClellan. More at [quentinmcclellan.com](https://quentinmcclellan.com).
