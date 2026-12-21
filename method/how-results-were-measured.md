# How the results were measured

## Ingestion runs (results 01 to 03)

- Each run started from a freshly created local Kafka-compatible broker and an empty state folder, so no run could inherit another run's events.
- The code under test was a clean checkout at a pinned commit, recorded on each results page.
- Each document gets a SHA-256 fingerprint at intake. At the end, the set of fingerprints in the document registry is compared with the source set. Any missing or extra document fails the run.
- Every stage's event count is read from the broker, and must match the source count (or, for vectors, the stored row count).
- Dead-letter queues are watched; a run with any dead-letter record does not count as a pass.
- "Queryable" means the vector store reports every document available to queries.
- Times are measured from release of the batch to the moment the last document reaches each stage.
- Expected values, thresholds and test data are fixed before a run. If a run fails, the failure is kept in the record and the cause is fixed in code, not by changing the test.

## Search quality testing

Ranked code search is tested against frozen question sets:

- Each question set is written before any search is run, then frozen and pinned by its SHA-256 hash, so it can't be adjusted after seeing results.
- Version 1 had 40 questions over 2,822 code units in 621 files: 30 with a known right answer, 5 whose answer is outside the index, and 5 that should return nothing.
- Version 3, the current set, has 73 questions: 58 with a known answer, 10 that should return nothing, and 5 outside the index.
- An attempt at a version 4 passed all of its own automated checks (851 checks and 23 controls designed to catch a broken test). An independent review then found that 6 of the 7 new cases only passed because of tied scores, where tie-breaking order rather than evidence decided the rank. I rejected version 4 and kept version 3.

Search quality scores are not published here yet. The read-side demo record lists ranked code search quality as unproven.

## What is not shared

The Core source code, the real documents used in [01](../results/01-mixed-real-files-155.md), and any details of my lab network.
