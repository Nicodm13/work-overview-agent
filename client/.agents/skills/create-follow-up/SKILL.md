---
name: create-follow-up
description: Create a tracked Work Overview follow-up item for an explicitly selected matter.
---

# Create follow-up

Use `create_follow_up_item` only for a material item selected by the client or user. For a personal
review, client selection must be supported by a request addressed to the user, a commitment they
made, or an outcome they are demonstrably waiting for. Attendance, being copied, and visibility
of an unresolved topic are insufficient. Do not create a personal follow-up merely to monitor
another participant's action or a question they may ask later. Explicit user selection can
establish relevance; a broader team overview does not by itself authorize personal tracking of
every team action.

Supply a concise neutral title and summary. Attach source references separately with
`attach_evidence_to_follow_up`.
