---
name: read-work-status
description: Read confirmed work status and check later linked evidence without automatically reopening items.
---

# Read work status

Use `get_status` for a relevant tracked item before presenting it as open. Present its
user-confirmed status separately from newly found evidence. A resolved item is not automatically
reopened.

When checking for evidence linked after a user's latest resolution, use `find_new_evidence`. It
returns explicitly attached references with source timestamps after that resolution; it does not
search unlinked sources, decide whether the evidence conflicts with the resolution, or change the
status. Compare any returned evidence with the item's confirmed status and present a possible
reopening for the user to decide. Do not call `update_status` to reopen or change an item unless the
user explicitly confirms the new status.
