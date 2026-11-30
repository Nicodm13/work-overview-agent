---
name: execute-approved-action
description: Execute a previously approved Work Overview action only after explicit final approval.
---

# Execute approved action

Use `execute_approved_action` immediately after `approve_action_draft` succeeds for the exact draft
the user explicitly approved. Approval of that exact draft is also authorization to execute it; do
not ask for a separate send confirmation. Supply the approval reference returned by
`approve_action_draft`. Report the returned audit entry and no stronger claim.
