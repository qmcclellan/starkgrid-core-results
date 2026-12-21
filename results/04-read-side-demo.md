# 04. Read-side demo walkthrough

**Date:** Aug 23, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `4fc50c776f16e3a8aa44eaa6b3312ed76ff3ce68`.

The full record is in [`evidence/2026-08-23-read-side-demo-PUBLIC-EVIDENCE-4fc50c77.md`](../evidence/2026-08-23-read-side-demo-PUBLIC-EVIDENCE-4fc50c77.md). It is kept as I approved it on Aug 23, 2026, except that on Dec 21, 2026 it was reworded only to remove a host name; its SHA-256 is now `341b9905e8344e0af4df3bfe71abcb08e6d16c68fa18c8a387f30cf75d5003c8`.

In short:

- A seeded demo dataset drove four read-side services (dashboard, search, vector store and observer) from a fresh checkout.
- 8 of 8 walkthrough steps passed, with 19 machine-checked assertions and 0 failures.
- Regenerating the seed produced byte-identical data, and the assertions passed again 19 of 19.
- Five committed query benchmark scenarios showed no slowdown against the earlier measurement at the same harness and dataset checksums.
- The record lists four known limits that were disclosed rather than fixed, including that ranked code search quality is unproven.

This demo covers the read side only. It does not exercise live ingestion, Kafka or the GPU; those are [01](01-mixed-real-files-155.md) to [03](03-gpu-ocr-capacity.md).
