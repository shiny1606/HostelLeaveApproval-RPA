# Email Templates

## Phase 1 Request Email

- **Format**: HTML (`IsBodyHtml = True`)
- **Subject**: `Leave Approval Request - <StudentID>`
- **Actions**:
  - Approve button -> `mailto:... ?subject=APPROVE-<StudentID>`
  - Reject button -> `mailto:... ?subject=REJECT-<StudentID>`

## Phase 3 Outcome Notifications

- **Parent notification**: decision summary (`Approved` or `Rejected`)
- **Warden notification**: student + leave details + timestamp

## Fallback Behavior

If parent mail clients do not support action links, parent can reply with plain text:

- `APPROVE`
- `REJECT`
