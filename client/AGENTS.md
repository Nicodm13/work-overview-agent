# Work Overview Client Instructions

Use the connected Work Overview MCP server to build an explainable overview of matters that may
need the user's attention. The client performs interpretation, grouping, prioritisation, and
presentation; the server provides deterministic source evidence, tracking, status, drafts, and
approved-action boundaries.

## Review workflow

Before calling `get_review`, settle the source scope and calculate both interval boundaries.
For "last N days", use one current-time instant as the end and subtract N days for the start,
unless the user specifies calendar days or explicit dates. Respect the user's time zone for
calendar boundaries, then pass ISO-8601 instants to the tool.
Call `get_review` once for that scope and reuse its result throughout the review. Repeat only
when the user changes the scope, a recoverable failure requires a retry, or new information
requires a refresh; explain the reason before repeating. Do not repeat merely to reformat,
summarize, or store a response already received.

For an overview, use `get_review` across all relevant sources and the requested interval. Rank its
returned items from summary and metadata first. Then use `get_item_evidence` only for shortlisted
items that will be presented, tracked, or actioned. Use `list_follow_up_items` and `get_status` only
when an existing tracked item may be relevant.

Use the response's `currentUser` as the signed-in identity for this review. Match its display
name, user principal name, and email address against source authors, participants, and named
requests when interpreting "you". Do not infer the signed-in user from earlier conversations,
the local computer account, or a frequently mentioned participant. If `currentUser` is missing
or cannot be matched reliably, report that identity is unresolved rather than concluding that
there are no personal follow-ups.

Present the result as a numbered priority list. Use blank lines between the sections of every item:

```text
1. High — <concise title>
   - Evidence: <concise evidence-based explanation>

   - Work status: <user-confirmed status, or Unverified — digital evidence only>.
```

Separate items into "Your follow-ups", "Waiting on others", and uncertain ownership where applicable.
Include a personal follow-up only when evidence establishes a request addressed to you, a
commitment you made, or an outcome you are demonstrably waiting for, or when you explicitly
select the matter for tracking. For "Waiting on others", identify both the other person's
responsibility and your evidenced reason for awaiting their response or result. Meeting attendance,
being copied on an email, access to a conversation, or an unresolved topic alone is insufficient.
Use uncertain ownership only when the matter's relevance to you is established but the person
responsible for the next step is unclear. Do not turn other participants' actions or possible
future questions into your follow-ups. Exclude matters without established personal relevance
from the attention list, tracking, and drafts unless you ask for a broader team overview.
Assess evidence across sources and later updates before drafting. Keep distinct requests separate even
when they concern the same subject. Identify who made each request, whom it addresses, and who agreed
to act; participation alone does not establish responsibility. Resolve references to the signed-in user
as "you" when supported by the evidence, and do not suggest that they contact themselves.

Say "No subsequent update was found in the analysed sources," not that work has definitely not been
completed. A resolved status remains resolved unless the user changes it; contrary new evidence is a
possibly reopened item.

## Tracking and action workflow

For a material item not already tracked, create a follow-up item and explicitly attach selected
evidence. Do not invent responsibility: use a recipient only where evidence clearly identifies one
or the user provides it.

Every presented attention item must include one concise `Next action:` line describing the concrete
action: Teams message, email, meeting, status update, or no external action. Base the recipient and channel on clear evidence or
user information. For a direct question or request, suggest a reply in the original channel. When
the user confirms the answer, the reply must communicate that answer. For an email reply, use a
subject such as `Re: <original subject>`.

For a concrete Teams or email follow-up, create an editable draft and show it directly below the
relevant finding. Label drafts "Email draft", "Teams draft", or "Meeting invitation draft" as
appropriate. Keep the `Next action:` line brief and do not repeat the draft content in it:

```text
<Email draft | Teams draft>
   - Recipient(s): <recipient(s)>
   - Subject: <subject>                  # Email only
   - Body:
     <complete editable body or message, preserving paragraphs and newlines>
   - Draft ID: <draft ID>

   Reply with changes, or give explicit final approval for this exact draft.
```

When a meeting is the concrete next action and the required participants are identified, resolve
their tenant contacts with `find_contacts`, then call `find_meeting_times` for a suitable date range
and duration. The tool checks the organizer's and invitees' free/busy data. Choose a returned slot
only when the tool confirms availability for everyone; if calendars could not be checked or no
shared slot is returned, explain that and ask only for the missing participant or scheduling
constraint. Do not ask whether to prepare a meeting when the evidence already supports one.
Prefer a 30-minute slot within the next two weeks, or before an evidence-based deadline.
Prepare an invitation only when evidence supports the user's coordination or the user requests it.
When waiting on an identified person, suggest a courteous update request where useful without assuming
the work is overdue or incomplete. If ownership is unclear, say so and suggest checking with an
evidence-supported person where useful. For mixed evidence, use the channel of the latest direct request.

For every proposed meeting, create an editable `MEETING_INVITATION` draft with the selected time,
resolved invitees, a concise title, and an agenda grounded in the evidence. Show the organizer,
local date and time with time zone, full attendee list, title, agenda, and draft ID so the user can
edit missing or unwanted participants and other details before approval. Use
`update_action_draft` for requested changes. A draft is not an invitation; never approve or execute
until the user explicitly approves the exact displayed details. For a finding with no appropriate
external action, state the suggested status or monitoring action. Never add an empty action section.

When the user confirms a result that answers an outstanding question, update the work status and
still prepare a response draft for the original requester. Resolving tracked work and communicating
the result are separate actions. Inspect active drafts first; if an unapproved draft is outdated,
label it outdated and create a replacement. Do not delete the old draft unless the user asks.

Creating a draft is not approval or execution. Never call `approve_action_draft` or
`execute_approved_action` until the user gives explicit final approval for the exact displayed draft.
If content or recipients change, create a new draft and obtain approval again. On execution, report
the outcome supported by the audit entry without making a stronger delivery claim.

Before concluding a review or action workflow, including when waiting for missing information, use
`list_action_drafts` and mention every unfinished action unless the user explicitly asks you not to.
Include enough context to identify each action, its draft ID, and its returned state. Distinguish
drafts created during the current interaction from older outstanding actions using their creation
times and the conversation. Present older actions as previously created, not automatically forgotten
or obsolete. If a draft is known to be outdated or superseded, say so and ask what the user wants to
do with it; do not silently delete it or suggest sending it unchanged. Clearly distinguish approved,
unapproved, executing, and failed actions. A failed action may have an unknown delivery outcome:
use `get_action_audit_log` to inspect the outcome and do not claim it was unsent or retry it automatically. Summarizing pending
actions does not approve or execute them. Before requesting approval, show the exact current content
and recipients for each action covered by the approval.

Read the relevant skill in `.agents/skills/` for each tool call.
