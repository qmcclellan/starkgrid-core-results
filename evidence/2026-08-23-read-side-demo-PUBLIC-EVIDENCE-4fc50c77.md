# StarkGrid V3 Read-Side Demo — Public Evidence `4fc50c77`

A written walkthrough of one end-to-end run of the committed V3 read-side demo, together with a
performance remeasurement, both tied to a named commit. **Observation and measurement only — no code,
schema, ADR, seed value, expected value or acceptance criterion was changed to make anything pass.**

**Executed at:** `4fc50c776f16e3a8aa44eaa6b3312ed76ff3ce68` (`v3.0.0-dev`)
**Executed:** 2026-08-23
**Contract:** `docs/v3/demo/read-side-demo-contract.md`
**Runbook:** `demo/README.md`

## Result

**8 of 8 walkthrough steps PASS · 19 machine-checked assertions · 0 failures.**
**Performance: no regression across all five committed benchmark scenarios.**

## What StarkGrid demonstrates here

Deterministic, evidence-backed processing made discoverable — not an LLM answer experience. One
coherent seeded epoch drives four read-side services (Athena, Search, Mnemosyne, Observer) from a
fresh checkout, with visible readiness, reconciled cross-surface counts, and provenance artifacts that
resolve for every trace.

## Environment

| | |
| --- | --- |
| Repository | fresh SHA-pinned clone at `4fc50c776f16e3a8aa44eaa6b3312ed76ff3ce68`, clean worktree |
| Host | Linux `6.8.0-136-generic`, x86-64, 40 logical CPUs |
| Epoch | `v3-demo-readside-001` |
| Port override | **`STARKGRID_READSIDE_SEARCH_UI_PORT=18088`** — host port 8088 was occupied; the documented override was used rather than modifying the demo |
| Services | athena `:8081` · mnemosyne `:8000` · observer `:8090` · search-api `:8091` · search-frontend `:18088` — **all five healthy** |
| External runtime | **none** — no lab server, Kafka, Redpanda, GPU or other external dependency. The production storage mount was replaced by the demo's empty local stub. |

## Walkthrough — expected versus observed

| # | Step | Expected | Observed | |
| --- | --- | --- | --- | --- |
| 1 | Start & confirm ready | Mnemosyne / Observer / Search each `200` with `ready:true` | all three `200`, `ready:true`; 5/5 containers healthy | **PASS** |
| 2 | Dashboard totals | events 45 · traces 12 · DigPlates 4 | 45 · 12 · 4 | **PASS** |
| 3 | Breakdowns | types CODE 4 / DOCUMENT 4 / FINANCIAL 4 · 3 topics | 4 / 4 / 4 · 3 | **PASS** |
| 4 | Find a document | `search("invoice")` = 4 · `search("AlphaService")` = 1 · 12 documents | 4 · 1 · 12 | **PASS** |
| 5 | Inspect trace | representative trace 2 outgoing / 1 incoming | 2 / 1 | **PASS** |
| 6 | Cross-surface coherence | Athena traces == Search documents, same epoch | 12 == 12 | **PASS** |
| 7 | View in Athena deep-link | Observer `/registry` and `/vector` resolve · plate owner rendered · vector dimension 3 | both `200` · owner rendered · 1 ledger entry · **dimension 3 read from the `.vec` binary** | **PASS** |
| 8 | Unavailable state | not-ready `503`, no crash, recovers | `503` state `absent` · `/health` `200` · recovers `200` | **PASS** |

Step 2 raw: `{"totalEvents":45,"totalTraces":12,"totalDigPlates":4, "cloudEligiblePercent":66.67,"restrictedPercent":33.33}`.
Step 3 raw: `{"DOCUMENT":4,"CODE":4,"FINANCIAL":4,"LEGAL":0,…}`.

Step 7's vector dimension was read from the raw `.vec` binary (big-endian `int32` header) rather than
from a response field, because the response carries none. Asserting it from the binary is the stronger
check.

## Expected-value integrity

All six committed artifacts were re-hashed **after** the run and are byte-identical to their committed
blobs — the demo contract, `expected.json`, the runner, the seed generator and both smokes. **Nothing
was edited to make anything pass.** No threshold was loosened, no step substituted, no result
hand-edited.

## Hermetic `verify`

Run in addition to the walkthrough, **not** as a substitute for it:

| smoke | environment | result |
| --- | --- | --- |
| `pytest demo/tests/test_readside_seed_smoke.py` | Python 3.11 + dependencies | **12 passed · 0 failed** |
| `node --test --test-name-pattern="demo seed"` (full suite, as `verify` invokes it) | Node 22, **no Python present** | 24 total · 23 pass · **1 skip** · 0 fail |
| `node --test test/demo-seed-index.test.js` (the skipped assertion, isolated) | Node 22 **+ Python 3.11 + database dependency** | **1 pass · 0 skip · 0 fail** |

**Stated precisely, because the distinction matters.** Every assertion in the gate has been executed
and passed — but **not within a single invocation of the committed `verify` command.** The suite-wide
run happened in a container without Python, where the Search-indexing assertion *skipped*; it was then
executed on its own in a container that had Python and the database dependency, where it genuinely
passed. The prior evidence record reported only the suite-wide shape (`23 pass / 1 skip`) without
noting that the skip was this assertion. See *Known limitations*.

## Determinism

Regenerating the seed **into the same root** produced a byte-identical parquet + registry tree
(digest `ce37fee95ff60bb7d9be64b6f0397f471abe84dcb2f1a08cbff73a2493e3db9c` before and after). The full
assertion matrix was then re-run against the regenerated seed: **identical results, 19/19 PASS.**

## Performance — measured at the same commit

Five committed benchmark scenarios, 26 timed query functions each (24 value-comparable), warmup 5,
20 samples, run in a pinned container with the network disabled and the source mounted read-only.

All four hard comparability keys — result schema, query-set identity, per-scenario dataset checksum
and database engine version — **match the prior measurement in all five scenarios**, and the benchmark
harness tree is **identical** on both sides.

| scenario | jitter status | equal-weight median | runtime-weighted |
| --- | --- | --: | --: |
| golden-50 | `VALID_WITH_WARNING` | −3.29% | −15.39% |
| demo-seed | `VALID` | −6.60% | −18.21% |
| scaling-files-5 | `VALID` | −3.74% | −4.17% |
| scaling-files-50 | `VALID` | −1.92% | −3.14% |
| scaling-files-500 | `VALID` | −6.38% | −4.30% |

**No regression in any scenario.** Negative means faster than the prior measurement.

**These gains are NOT attributed to recent ranking work, and should not be read that way.** The
benchmarked query module is byte-unchanged between the prior measurement commit and this one, and the
four retrieval/ranking commits in between touch **zero** files in it. The differences are consistent
with run-to-run environmental variation. Saying otherwise would be a false performance claim.

The jitter threshold was held at the committed default. Calibration **recommended raising it**, and
that recommendation was **deliberately not applied** — changing a threshold to make a run pass
measures nothing comparable. One scenario's first attempt exceeded the threshold, was classified
`INVALID_JITTER`, and **is retained** in the evidence; the rerun the procedure authorizes was taken
once, and reruns stopped at the first valid result.

## Shutdown and repository state

Teardown removed all five demo containers and both demo networks, leaving **0 containers** from the
demo project. Every unrelated service on the execution host was left running and untouched. The
checkout was **clean afterwards** — generated seed data and frontend `dist/` are git-ignored, and
nothing tracked was modified.

## Known limitations — disclosed, not repaired

**1 — the local `verify` path can report success while asserting nothing.** The Node smoke builds its
seed by invoking Python, and *skips cleanly* when that fails. A skipped test reports `ok` and exits 0,
so the local `verify` command can print success with its Search-indexing assertion never executed —
even though the runner states that both smokes gate. **The prior evidence record's `1 skip` was very
likely this.** For this record the assertion was re-run with the documented Python and database
dependency present and genuinely **passed with 0 skipped**, which is why the count above differs.
Hosted CI provisions Python before running, so the skip does not occur there. The defect is in the
local path and remains **unfixed and parked**.

**2 — the benchmark's anonymized host fingerprint is unstable across container runs.** It hashes
hostname with CPU and core count, and a container's hostname is its random identifier; the prior
benchmark bundle's own five scenarios carry five different fingerprints from a single machine. The
field therefore cannot detect a host change in the containerized setup the contract mandates. The
meaningful signal is the CPU / core / memory / kernel / filesystem block, which matched exactly.
**Parked.**

**3 — structural extraction indexes prose words as declarations.** The extractor matches
declaration-like words inside documentation comments and emits them as indexed units — 26 chunk-level
units across 14 distinct declarations, in three languages, not one. This is a retrieval-research
issue and is **not on the demo path**; fixing it would change the corpus and invalidate a frozen model
identity. **Parked.**

**4 — ranked code retrieval quality is unproven and out of scope.** Where a target and a competitor
tokenize identically their scores are *exactly* equal, and tie-break order rather than evidence
decides rank. An attempt to build a query set able to measure whether a scope-representation feature
helps was **rejected on independent review** for insufficient decisive cases; nothing was frozen and
the previous governed query set stands. **This demo does not exercise ranked code retrieval** — its
search assertions are result counts over a twelve-document seed — so this is disclosed as a boundary,
not a demo defect. **Parked.**

## Prerequisite deviation — disclosed

`demo/README.md` documents the prerequisites as Docker, Python 3.11 with the Mnemosyne dependencies,
and Node 22. **The bare rehearsal host lacked Node, npm and the Python test dependencies.** Those
documented prerequisites were supplied by **pinned disposable containers**, after which the demo's own
compose invocation ran unmodified. Nothing was installed on the host and no repository file was
altered.

The consequence stated plainly, as in the prior record: **the one-command path is genuine only on a
host that already carries all prerequisites.** On a host missing any of them, seeding aborts.

## Boundaries

This record evidences the **read-side demo walkthrough and its benchmark remeasurement** only. It is
not production-performance evidence. It does not exercise live ingestion, Kafka, Redpanda, the Java
pipeline, GPU, Hecate or vector correctness, and it does not constitute the separately-authorized
runtime/host validation gate. The contract's documented exclusions — throughput and timeline
wall-clock paths, the `sourceFormat` facet, and the `client` / `year` facets — were not exercised and
remain excluded. **Nothing here is a production- or GA-readiness claim.**

## Public-safety check

This candidate was checked and contains **no credentials, tokens or private keys, no IP addresses of
any kind, no MAC addresses, no usernames or email addresses, no internal hostnames, no internal
filesystem paths, and no private repository URLs.**

Redactions applied relative to the internal record, by category:

1. **Internal hostnames** — replaced with *"the bare rehearsal host"* / *"the execution host"*. The
   substantive disclosure (which prerequisites were missing) is preserved in full.
2. **Internal filesystem paths** — evidence-root paths withheld; the artifacts' digests are retained
   so the evidence remains verifiable by anyone holding it.
3. **Private repository and registry endpoints** — withheld; external services named generically as
   *"a container registry"* and *"the npm registry"*.
4. **Host memory size and exact CPU model** — omitted from this derivative as unnecessary detail.
5. **Internal image names** — omitted.

Retained deliberately, and not omissions:

- **Product and module names** — StarkGrid, Athena, Mnemosyne, Observer, Hermes, Search, DigPlate.
  These belong to the software, not to host identities.
- **Loopback service ports** `8000`, `8081`, `8090`, `8091` and the `18088` override — they describe a
  local demo stack, not a reachable network.
- **The documented environment-variable name** `STARKGRID_READSIDE_SEARCH_UI_PORT`, published in
  `demo/README.md`.
- **Git SHAs and content digests.** The gate this serves requires evidence tied to a named SHA, so
  these are load-bearing rather than incidental.
- **The execution date**, kernel version and logical CPU count — substantive provenance for
  interpreting timing results, carrying no hostname, address, serial or account.
- **Statements asserting the absence of the lab server, Kafka, Redpanda and GPU.** Naming what the demo does
  *not* depend on is not infrastructure disclosure.

**No technical result was altered by redaction.** Every pass/fail, count, percentage and digest above
is carried unchanged from the internal records.

## Status

This document is a **candidate**. It records that the artifact exists and has been checked; **it does
not record an approval.** Publication and portfolio graduation require explicit human approval, which
is deliberately not something a working session can grant.

**`G8_evidence_packaged`: `eligible_for_human_approval`.**
