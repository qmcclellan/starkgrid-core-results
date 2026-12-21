# 01. Real mixed files: 155 of 155 queryable in 43 seconds

**Date:** Aug 27, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `2fe2737ea`.

## The corpus

155 real files, 100,362,792 bytes, each with a unique SHA-256:

| Kind | Files |
|---|---|
| Text PDFs | 31 |
| Scanned PDFs | 12 |
| Images | 28 |
| CSV | 11 |
| Spreadsheets | 36 |
| Structured JSON | 37 |

40 files (12 scanned PDFs and 28 images) need OCR. One JSON file is 94.5 MB, about 94% of the bytes. The files themselves are not published: some are personal exports.

## Result

| Measure | Value |
|---|---|
| Files completed | 155 of 155 |
| Release to registry complete | 40 s |
| Release to queryable (vector store complete) | 43 s |
| Seconds per document | 0.277 |
| OCR requests | 40 sent, 40 succeeded on the GPU, 0 fell back to CPU, 0 out of memory |
| Dead-letter queue records | 0 |
| Identity check | every released file found in the registry by SHA-256: 0 missing, 0 extra |
| Event chain | 155 at every stage; 1,015 chunk vectors, equal to the stored rows exactly |
| Consumer lag at the end | 0 on all six consumer groups |
| Search after an explicit index refresh | 155 documents; refresh took 404 ms; queries answered in 16 to 19 ms |

Three files were genuinely blank (two blank scans and one blank image). OCR ran on each and returned nothing, and they were flagged as empty instead of being dropped.

## The bug this run proved fixed

The first try at this tier finished 153 of 155. Two JSON files that are not conversations (one of them deliberately malformed) were being classified as chat-conversation exports and sent down a stricter path that rejected them. I fixed the routing and re-ran on a fresh, empty state: 155 of 155. In the passing run, all 19 structured JSON files classified as generic JSON and the 4 real conversation exports kept their stricter handling.

## Smaller tier for comparison

| | 100 files | 155 files |
|---|---|---|
| Bytes | 3,909,919 | 100,362,792 |
| Needing OCR | 32 | 40 |
| Release to queryable | 38 s | 43 s |
| Seconds per document | 0.380 | 0.277 |

The larger tier is faster per document because most of its extra bytes are one large JSON file, which is cheap per byte, while OCR (the expensive work) only grew from 32 to 40 files. That is a property of these two corpora, not a throughput improvement.

## Limits

- OCR ran with 2 workers. The default of 4 fails on this GPU (see [03](03-gpu-ocr-capacity.md)).
- Search does not pick up new documents by itself while running; it needs an explicit refresh or restart. This is a known gap.
- GPU memory was sampled 8 times in 43 s, so the 4,052 MB peak is an observation, not a proven maximum.
- OCR ran on the same server; OCR across servers was not tested here.
- I found and fixed two bugs in my own measurement scripts during this run (both had the number 100 hardcoded). The figures above come from the corrected scripts only.
