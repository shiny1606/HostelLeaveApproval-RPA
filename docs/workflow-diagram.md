# Workflow Diagram

## Three-Phase Flow

```mermaid
flowchart LR
    A[Phase 1: Read Excel Pending Rows] --> B[Send HTML Approval Email]
    B --> C[Phase 2: Wait Delay]
    C --> D[Fetch IMAP Replies]
    D --> E[Parse Subject First, Body Fallback]
    E --> F[Phase 3: Update Excel Status + Timestamp]
    F --> G[Send Parent + Warden Notifications]
```

## Decision Rules

- Subject `REJECT-*` -> Rejected
- Subject `APPROVE-*` -> Approved
- Body contains `REJECT` -> Rejected
- Body contains `APPROVE` -> Approved
- Otherwise -> Pending
