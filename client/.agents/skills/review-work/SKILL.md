---
name: review-work
description: Use when the user asks what they may have forgotten, what needs attention, or requests a recent-work review across Teams, email, calendar, or meeting notes; identify follow-ups and prepare supported drafts.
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

## Classify ownership before writing the overview

Review all returned candidates; do not stop after a fixed number or assume each user should have
the same number of findings. For each potentially relevant matter, keep an internal ownership map:

- Who made the request or commitment?
- Who was asked to act?
- Who explicitly accepted or owns the next step?
- What response or result, if any, is the signed-in user waiting for?

Use the actual message or meeting-note wording and later updates. A message author, recipient,
participant, or person mentioned in a summary is not automatically the owner. In particular:

- If the signed-in user asks another person for an answer or action, classify it as **Waiting on
  others** when it is a direct, unanswered request to an identified person for a decision, answer,
  or confirmation the user needs for their work. That direct request establishes the user is
  awaiting the result; do not require a separate phrase saying “I am waiting.” Do not also list it as
  the user's task to ask the same person the same question again.
- If another person asks the signed-in user to act, classify it as **Your follow-ups** when that
  person assigns or the user accepts the next step. Do not say the user is waiting on the requester
  for that same step.
- If the request asks the user for an answer or decision and the analysed evidence does not contain
  it, explicitly ask for that input using `Input needed from you:`. Do not draft a question back to
  the requester asking them for the answer they requested from the user. If the recipient, channel,
  and purpose are known and the missing value fits a clear slot, create an editable draft with an
  explicit placeholder such as `[INSERT TEAM HERE]`. Mark it incomplete and not ready for approval;
  ask the user to provide the value. Once supplied, update that same unapproved draft with
  `update_action_draft`, replace the placeholder, show the entire updated draft in the required
  multiline format, and ask for approval of that exact version. Do this even if other items in the
  same turn were completed or approved; approval of another draft does not approve this one.
- If meeting notes assign the user to ask a third person, the user owns the asking step; do not
  confuse the third person's expected answer with ownership of the user's commitment.
- Keep genuinely separate requests distinct even when they concern the same subject. One request
  must appear in only one section: **Your follow-ups**, **Waiting on others**, or **Uncertain
  ownership**. Use uncertain ownership only when personal relevance is established but the next-step
  owner is not.

Personal relevance requires a request addressed to the user, a commitment they made, an outcome they
are demonstrably waiting for, or their explicit selection. Attendance, copied emails, conversation
visibility, and unresolved topics alone do not qualify. Exclude unrelated actions and possible
future questions from personal findings, tracking, and drafts; a broader team overview requires the
user's scope.

Omit any empty result section. Do not show an empty **Waiting on others** heading or a filler
sentence saying that no waiting items were established.

Screen the complete `get_review` candidate list before deciding how many matters to report or
which items to shortlist. Do not infer the total from an initial impression or a partial scan.
Explicitly scan every candidate's title, summary, metadata, and evidence references for direct
questions to the signed-in user, commitments, and assigned meeting actions. Meeting-note candidates
must not be dropped because their companion email says only “please review the minutes”: inspect the
meeting-notes evidence for each candidate whose topic or summary may contain a task, decision, or
open question. Preserve every distinct, personally relevant action found there unless later
evidence resolves it. For example, when minutes say “Patti asked Grady to ask Johanna who the named
second-floor observer is” and Grady accepted, retain Grady's ask-Johanna commitment as **Your
follow-ups**; do not replace it with an unrelated action or omit it while reporting a smaller count.

After this full candidate sweep, retrieve detailed evidence with `get_item_evidence` for every
shortlisted matter before presenting, tracking, or actioning it. Check existing tracked items before
claiming the initial tracked list was empty or creating a duplicate. Check active drafts before
claiming the initial draft list was empty or creating/replacing a draft; list drafts again before
concluding and distinguish drafts created in this review from older ones. Every presented item needs
a concrete next action and a work-status line; the server does not determine priority, recipient, or
completion.

## Prepare every supported action draft

For each presented **Your follow-ups** item with a concrete email or Teams action, create and show an
editable draft as part of this review when the recipient, channel, and purpose are supported by
evidence. If a single answer is missing but fits a clear slot, create an incomplete draft with an
explicit placeholder (for example, `[INSERT TEAM HERE]`) and ask the user for that value; do not
request approval until the placeholder is replaced. Do not stop at a `Next action:`
instruction such as “ask Johanna in Teams” when the request itself supplies enough context to draft
that question. Apply the draft-follow-up-action workflow and show the complete draft immediately
below its finding, in the same numbered priority-list item and using the nested bullet format in the
client instructions. Keep the item number, priority, title, evidence, work status, and next action
visible. Never compress drafts into inline recaps, detached summaries, or bare ID lists. Nest the
draft label, recipient(s), email subject if applicable, complete body preserving paragraphs, and
draft ID under the finding. After a complete draft, request changes or explicit approval of that
exact draft. For an incomplete placeholder draft, state that it is not ready for approval and ask
for the missing value. For meeting invitations, use nested labeled bullets for organizer, local
date/time and zone, full attendees, title, agenda, and draft ID. Missing user input blocks only
approval of that draft; continue drafting other actionable findings.

If the user supplies the missing answer in a later turn, retrieve and update the existing unapproved
placeholder draft with `update_action_draft`, preserving all fields, then immediately redisplay the
entire finding and updated draft in the same numbered, nested-bullet format and request approval for
that exact draft. Do not merely report its ID or say it was prepared. Continue this step after
handling any other requested resolutions or draft approvals in the same turn. Use this format every
time an unfinished draft is displayed, until the server reports it sent. Honor an explicit user
choice of channel even if it differs from the source channel. A draft is not sent until the user
explicitly approves that exact displayed content and recipient.

## Final consistency check

Before responding, compare the final sections with the ownership map. Confirm that:

- Every item appears in at most one section and the wording names the person who owes the next step.
- The evidence and `Next action:` line agree with the assigned owner and channel.
- A draft does not ask the original requester to provide an answer they asked the user to give; if
  that answer is missing, the overview requests it from the user and any supported draft uses a clear
  placeholder and is marked incomplete.
- Every concrete email or Teams follow-up has a draft shown below its finding when its recipient,
  channel, and purpose are known. After the user supplies a placeholder value, the updated full draft
  is displayed and approval is requested, even if other matters were handled in the same turn.
- Every unfinished draft, including edited drafts and end-of-turn draft summaries, uses the same
  numbered finding format with nested bullets for the label, recipient, complete content, and draft
  ID; no detached summaries or bare ID lists are used. Incomplete drafts clearly say they are not
  ready for approval, while complete drafts request approval for the exact displayed version.
- Before executing approved drafts, each exact current draft is shown again in the numbered finding
  format with its ID, recipient(s), and complete content/details, and the response states it is being
  executed under the user's approval. This display does not request a second confirmation.
- No returned, personally relevant request or commitment was silently omitted; use later evidence or
  the personal-relevance criteria to explain exclusions.
- The reported item count and section counts were determined only after screening the complete
  returned candidate list, including meeting-note evidence for assigned actions.
- Claims about existing follow-ups and drafts are supported by list results obtained before any
  items or drafts were created.
- The requested interval uses one current-time end instant and the matching start instant, unless
  the user asked for calendar-day boundaries or explicit dates.
