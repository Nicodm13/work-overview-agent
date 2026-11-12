---
name: approve-action-draft
description: Record final approval for the exact displayed Work Overview action draft.
---

# Approve action draft

Use `approve_action_draft` only after explicit final user approval of the exact displayed draft.
Before calling the tool, map the user's approval to each exact current draft by ID, recipient(s), and
full message or meeting details. Contextual wording such as "the other two are fine" is valid only
when it unambiguously identifies drafts whose complete current contents appeared in the immediately
preceding assistant response. If ambiguous, ask which drafts the user means. If a draft changed since
it was shown, display its complete latest version in the numbered finding format and obtain fresh
approval.

As the preflight immediately before the approval/execution tool sequence, display each selected draft
again in the full numbered finding format, including its ID and exact current content/details, and
state that it is being executed under the user's approval. This is an execution summary, not a
request for another confirmation. Approval of the exact displayed draft authorizes sending or
creating that action: after `approve_action_draft` succeeds, immediately call
`execute_approved_action` with the returned approval reference. The reference is bound to the exact
draft content; any content or recipient change invalidates the approval boundary and requires a new
draft and approval.
