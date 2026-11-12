---
name: review-work
description: Review a selected interval across work sources to identify matters that may need attention.
---

# Review work

Before calling `get_review`, calculate the interval and select the sources. For "last N days",
capture the current time once as the end and subtract N days for the start. Use calendar-day
boundaries in the user's time zone only when requested; honor explicit dates and times.
Pass ISO-8601 start and end instants. Review all sources unless the user scopes them.

Call `get_review` once for the selected scope and retain its response for the rest of the review.
Repeat only for a changed scope, a recoverable failure, or new information requiring a refresh,
and explain why. Reformat, summarize, or store the existing response without fetching it again.

Rank the returned items first and
retrieve detailed evidence only for items selected for presentation, tracking, or a suggested
action. Every presented item must receive a concrete suggested next action in the client; the server
does not determine priority, recipient, or completion.
