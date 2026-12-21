# 02. Scale on small text files: 1,000 documents in under two minutes

**Date:** Aug 26, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `d33d8946f`.

Each size ran once, from a freshly created broker and empty state, and every stage was counted.

| Documents | Source bytes | Release to registry | Release to queryable | Docs per second | Failures | Dead-letter |
|---|---|---|---|---|---|---|
| 100 | 34,000 | 7.35 s | 11.43 s | 8.75 | 0 | 0 |
| 500 | 170,000 | 34.57 s | 37.78 s | 13.23 | 0 | 0 |
| 1,000 | 342,000 | 110.92 s | 114.99 s | 8.70 | 0 | 0 |

At 1,000 documents every stage carried exactly 1,000 records, with 7 chunk vectors per document (7,000 total), consumer lag 0 on all groups, and no exceptions in any stage log.

## Read latency

| Documents | Vector store query (median of 10) | Search query (median of 10) | Search index rebuild |
|---|---|---|---|
| 100 | 583.7 ms | 13.5 ms | 345.8 ms |
| 500 | 1,248.9 ms | 48.1 ms | 1,138.9 ms |
| 1,000 | 2,204.8 ms | 91.8 ms | 1,773.5 ms |

## Where the time goes

At 1,000 documents, intake finished all documents in 34 s; text extraction plus classification took about 73 s of the 110 s. Everything after classification added under 3 s. That is an observation from stage timestamps, not a proven root cause.

## Limits

- These are synthetic text files of about 340 bytes each, generated from a seed so each run is reproducible. They show the pipeline's own overhead, not real-world speed. Real PDFs and images cost more, which is why [01](01-mixed-real-files-155.md) matters more.
- Per-document cost went 0.114 s, then 0.076 s, then 0.115 s. Three points that go down then up are not a scaling law, and I don't claim one.
- The server was near idle throughout (load under 1 on 40 CPUs, 52 of 62 GB memory free), so this is not a capacity limit.
