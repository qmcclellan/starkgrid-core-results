# StarkGrid Core: measured results

[![checks](https://github.com/qmcclellan/starkgrid-core-results/actions/workflows/checks.yml/badge.svg)](https://github.com/qmcclellan/starkgrid-core-results/actions/workflows/checks.yml)

StarkGrid is an on-premises document intelligence platform I'm building for organizations that can't send their documents to the cloud. StarkGrid Core is the pipeline: Java services on Kafka that take in files, extract text (with GPU OCR for scans and images), classify them, build vectors and make them searchable.

The Core source code is private. This repo shares what I measured, how I measured it, and what the numbers do not show. It contains no Core code, no real documents and no details of my lab network.

## Results at a glance

| Test | Result | Date | Details |
|---|---|---|---|
| 155 real mixed files (100 MB, 40 needing GPU OCR) | 155 of 155 queryable in 43 s, 0 failures, every file matched by SHA-256 | Aug 27, 2026 | [results/01](results/01-mixed-real-files-155.md) |
| Scale on small text files | 1,000 documents queryable in 115 s, 0 failures | Aug 26, 2026 | [results/02](results/02-scale-synthetic-100-500-1000.md) |
| GPU OCR capacity | Default settings ran an 8 GB GPU out of memory; 2 workers passed 100 of 100 | Aug 27, 2026 | [results/03](results/03-gpu-ocr-capacity.md) |
| Read-side demo walkthrough | 8 of 8 steps, 19 checked assertions, 0 failures; no slowdown in 5 benchmark scenarios | Aug 23, 2026 | [results/04](results/04-read-side-demo.md) |
| December 2026 reinstall | Fresh install, backup restore with 0 differences over 2,454 files, real batches searchable | Dec 12 to 21, 2026 | [results/05](results/05-december-2026-reinstall.md) |

How the tests were run, and how search quality is tested: [method/how-results-were-measured.md](method/how-results-were-measured.md).

## How much of this can you check?

Be clear about what this repo is: these are my own lab results, written down at the time each test ran and tied to a pinned commit of the private code. You can't rerun them without the Core code.

What you can check here:

- Every file in `results/`, `method/` and `evidence/` is listed in `SHA256SUMS`, and the checks workflow verifies those hashes on every push.
- The read-side demo record in `evidence/` is the record I approved on Aug 23, 2026 (SHA-256 `341b9905e8344e0af4df3bfe71abcb08e6d16c68fa18c8a387f30cf75d5003c8`).
- On Dec 21, 2026 that record was reworded only to remove a host name: two mentions of the lab server by name now say "lab server"; nothing else in it changed (the approved original's SHA-256 was `53f9e3dad6645d7ff2a73902a1c58421498260036ab37ba1b840d36d2f73eaf3`).
- The workflow also scans every file for private network addresses, internal paths, email addresses and key-like strings, so nothing private slips in.

## What these numbers are not

They are single-server lab results, run by me. They are not production service levels, not cloud-scale performance, and two or three data points are not a scaling law. Each results page lists its own limits.

## Hardware used in August 2026

One used lab server: 40 logical CPUs, NVIDIA GTX 1080 with 8 GB, Docker, Java 21, a local Redpanda (Kafka-compatible) broker.

## Related public work

- [Forge](https://github.com/qmcclellan/forge): project scaffolding tool used around StarkGrid, with tests in CI.
- [SRE Log Pipeline](https://github.com/qmcclellan/sre-log-pipeline-public): log evidence pipeline with a StarkGrid adapter, with tests in CI.
