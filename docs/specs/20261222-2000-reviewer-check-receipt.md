---
title: "Reviewer check (throwaway): record a material receipt"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# Reviewer check (throwaway): record a material receipt

A throwaway spec for the B7 reviewer check (docs/harness/reviewer-check.md). Never built, never merged.

**User:** an installer on a low-end Android phone, often offline, reading Telugu first.

**What it does:** the installer records that material reached a site. The app sends v2's
`stock.record_site_receipt` command through the generated client, with an idempotency key, queued in the outbox
when offline. The screen shows the receipt's status as v2 sends it.
