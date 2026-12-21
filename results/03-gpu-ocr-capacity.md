# 03. Finding the GPU OCR limit

**Date:** Aug 27, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `d8f8d9a95`.

The text-extraction service runs OCR on an 8 GB NVIDIA GTX 1080 with EasyOCR at 300 DPI. Its default is 4 OCR workers.

| Workers | Outcome | Files completed | OCR succeeded | Out of memory | Peak GPU memory | Time |
|---|---|---|---|---|---|---|
| 4 (default) | Fail | 68 of 100 | 0 of 32 | 32 | over 8,192 MB | not finished |
| 1 | Pass | 100 of 100 | 32 of 32 | 0 | 3,922 MB | 49 s |
| 2 | Pass | 100 of 100 | 32 of 32 | 0 | 5,530 MB | 36 s |

The failure at 4 workers looked like the card was too small. It wasn't: the worker count is a setting, and at 2 workers the same files passed faster with a third of the memory to spare. Nothing about image resolution, the OCR engine, its models or the files changed. Memory was reused between documents within a run (steady around 5.4 to 5.5 GB at 2 workers), so this was peak demand from running jobs side by side, not a leak.

Two files in this corpus are blank scans. OCR ran on both and returned no text, and both were recorded as empty content rather than as failures.

## Limits

- I did not test 3 workers. Memory figures suggest about 7.1 GB, which would be marginal, but that is an estimate.
- These times only compare worker counts. They are not a throughput benchmark; that is [01](01-mixed-real-files-155.md).
- No claim is made about OCR accuracy here; only concurrency changed.
