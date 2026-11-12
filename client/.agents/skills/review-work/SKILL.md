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

Resolve "you" from the returned `currentUser` display name, UPN, and email address before
classifying requests or commitments. Use this identity for the current review even when it
differs from a previous session's user. Never substitute the local computer account or guess
from source participants. If the identity is missing or ambiguous, report the limitation;
do not conclude that no personal follow-ups exist.

Before selecting findings, establish personal relevance: a request addressed to the user, a
commitment they made, an outcome they are demonstrably waiting for, or their explicit selection
of the matter. For waiting items, establish who owes the response or result and why the user is
waiting for it. Attendance, copied emails, conversation visibility, and unresolved topics alone
do not establish personal relevance. Uncertain ownership applies only to an already relevant
matter whose next-step owner is unclear. Exclude unrelated actions and possible future questions
from personal findings, tracking, and drafts; a broader team overview requires the user's scope.

Rank the returned items first and
retrieve detailed evidence only for items selected for presentation, tracking, or a suggested
action. Every presented item must receive a concrete suggested next action in the client; the server
does not determine priority, recipient, or completion.
