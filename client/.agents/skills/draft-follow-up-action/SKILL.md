---
name: draft-follow-up-action
description: Create or edit an email, Teams message, or meeting invitation draft for a tracked follow-up.
---

# Draft follow-up action

Use `draft_follow_up_action` only for an existing follow-up item. Include complete editable content
and only evidence-supported or user-provided recipients. Show the returned draft in full and await
final approval; drafting does not authorise sending. When the user has confirmed an outcome for an
earlier unanswered request, make the draft communicate that outcome rather than merely asking for
another status update. Display the draft directly below its relevant finding, preserving the
numbered priority-list item and showing its title, evidence, work status, and next action. Nest an
`Email draft`, `Teams draft`, or `Meeting invitation draft` label with recipient(s), subject if
applicable, complete content, and draft ID as bullets under the finding, following the client
instructions. Never collapse it into an inline recap, detached summary, or bare draft ID. Use this
same full finding-and-draft format every time the draft is displayed, including after edits and in
later summaries, until the server reports it sent. For a complete draft, request changes or explicit
approval of that exact displayed version; for an incomplete placeholder draft, state it is not ready
for approval and request the missing value.

If the original requester asked the user for an answer or decision and the user has not supplied it,
do not draft a message asking that requester for the same answer. When recipient, channel, and purpose
are known and the missing value fits a clear slot, create an incomplete draft with an explicit
placeholder such as `[INSERT TEAM HERE]`. Tell the user what value is needed and do not request
approval while the placeholder remains. Once supplied, retrieve and update that same unapproved draft
with `update_action_draft`, preserving all other fields and replacing the placeholder with the user's
answer. Then show the complete updated draft, including recipients and draft ID, and request explicit
approval for that exact version. Do this even when other matters were completed or other drafts were
approved in the same turn; those approvals do not cover this draft. Use the original channel unless
the user specifies another channel.

For a meeting supported by the evidence, resolve each identified attendee with `find_contacts` and
clarify ambiguous matches rather than choosing arbitrarily. Use `find_meeting_times` to check the
organizer's and all required attendees' availability before preparing an invitation. Select only a
returned slot the tool confirms works for everyone; calendar lookup does not create or send the
meeting. Show the local time zone, organizer, complete attendee list, title, agenda, and draft ID.

When changing an existing unapproved draft, retrieve its current content with `get_action_draft`
first. `update_action_draft` replaces all editable fields: supply every field that should remain,
because omitted fields are cleared. Show the complete updated draft and its recipients. Any edit
requires fresh explicit approval; an approved draft cannot be changed, so create a new draft instead.
