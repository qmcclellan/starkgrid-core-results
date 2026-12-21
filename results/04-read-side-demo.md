# 04. Read-side demo walkthrough

**Date:** Aug 23, 2026. **Code:** private StarkGrid `v3.0.0-dev` at commit `4fc50c776f16e3a8aa44eaa6b3312ed76ff3ce68`.

The full record is in [`evidence/2026-08-23-read-side-demo-PUBLIC-EVIDENCE-4fc50c77.md`](../evidence/2026-08-23-read-side-demo-PUBLIC-EVIDENCE-4fc50c77.md). It is kept byte-for-byte as I approved it on Aug 23, 2026; its SHA-256 is `53f9e3dad6645d7ff2a73902a1c58421498260036ab37ba1b840d36d2f73eaf3`.

In short:

- A seeded demo dataset drove four read-side services (dashboard, search, vector store and observer) from a fresh checkout.
- 8 of 8 walkthrough steps passed, with 19 machine-checked assertions and 0 failures.
- Regenerating the seed produced byte-identical data, and the assertions passed again 19 of 19.
- Five committed query benchmark scenarios showed no slowdown against the earlier measurement at the same harness and dataset checksums.
- The record lists four known limits that were disclosed rather than fixed, including that ranked code search quality is unproven.

This demo covers the read side only. It does not exercise live ingestion, Kafka or the GPU; those are [01](01-mixed-real-files-155.md) to [03](03-gpu-ocr-capacity.md).
