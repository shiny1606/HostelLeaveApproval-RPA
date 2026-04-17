# 🏨 RPA Hostel Leave Approval System

![UiPath](https://img.shields.io/badge/UiPath-Automation-blue) ![Platform](https://img.shields.io/badge/Platform-Windows-gray) ![Status](https://img.shields.io/badge/Status-Active-green) ![License](https://img.shields.io/badge/License-MIT-yellow) ![Gmail IMAP](https://img.shields.io/badge/Gmail-IMAP-red) ![Excel](https://img.shields.io/badge/Database-Excel-darkgreen)

Production-ready UiPath workflow that automates parent leave approvals from Excel to email decisioning and back.

---

## 📌 OVERVIEW

This automation manages hostel leave approvals end-to-end for wardens and parents.  
It reads pending leave requests from Excel, sends HTML action emails, and parses Gmail IMAP replies.  
It solves slow/manual follow-up and status tracking by updating decisions automatically in the database.  
Its key innovation is robust subject-priority decision parsing (`APPROVE/REJECT`) with false-approval prevention.

---

## ✨ FEATURES

- 📩 Sends HTML approval emails with one-click action buttons (mailto links).
- 📥 Fetches incoming parent responses through Gmail IMAP securely.
- 🧠 Applies subject-priority parsing before body parsing for decision accuracy.
- ✅ Supports `APPROVE-S001` / `REJECT-S001` and plain `APPROVE` / `REJECT`.
- 🧾 Uses `HostelDB.xlsx` as a live operational datastore.
- 👨‍👩‍👧 Sends final outcome notifications to both parent and warden.
- 🕒 Logs decision timestamps for traceability and audit readiness.
- 🛡️ Prevents false approvals when reject signals are present.
- 🆔 Matches decisions to the correct student using Student ID in subject.
- ⏱️ Uses configurable wait delay between request and reply parsing.

---

## 🔄 AUTOMATION FLOW DIAGRAM

```mermaid
flowchart LR
    A[Excel: Pending Requests] --> B[Phase 1: Send HTML Email]
    B --> C[Parent Reply via Email]
    C --> D[Phase 2: IMAP Fetch Inbox]
    D --> E[Parse Decision: Subject First]
    E --> F[Phase 3: Update Excel Status + Timestamp]
    F --> G[Notify Parent + Warden]
```

---

## 🛠 TECH STACK TABLE

| Category | Tool | Version | Purpose |
|---|---|---|---|
| RPA Platform | UiPath Studio (Windows) | Compatible with project | Build and run end-to-end automation |
| Excel Integration | UiPath.Excel.Activities | 3.5.0 | Read/write `HostelDB.xlsx` |
| Mail Automation | UiPath.Mail.Activities | 2.8.0 | SMTP send + IMAP fetch |
| Core Runtime Activities | UiPath.System.Activities | 26.2.4 | Control flow, variables, logging |
| Protocol | Gmail IMAP | N/A | Read parent replies from inbox |
| Messaging | HTML Email Templates | N/A | Actionable approve/reject email UI |
| Data Store | Excel (`.xlsx`) | N/A | Request lifecycle persistence |
| Data/Config Format | XML | N/A | UiPath/XAML and configuration structure |

---

## 📁 PROJECT STRUCTURE

```text
HostelLeaveApproval/
├── Main.xaml                 # Entry-point orchestrator for all phases
├── workflows/                # Phase-wise sub-workflows (send/check/update modules)
├── Entities/                 # Data models and custom types
├── Templates/                # HTML email templates and reusable mail content
├── HostelDB.xlsx             # Leave request database (student + status records)
├── project.json              # UiPath project metadata and package references
└── ManualDecision.txt        # Manual fallback/override decision input
```

---

## ⚙️ PREREQUISITES

- UiPath Studio (Windows project support enabled)
- Windows OS (10/11 recommended)
- Gmail account with IMAP enabled
- Gmail App Password configured for SMTP/IMAP authentication
- Microsoft Excel installed
- .NET runtime required by installed UiPath Studio version

---

## 🚀 SETUP & RUN

1. **Clone the repository**
   ```bash
   git clone https://github.com/shiny1606/HostelLeaveApproval.git
   cd HostelLeaveApproval
   ```

2. **Open the project in UiPath Studio**
   ```text
   Open: project.json
   ```

3. **Configure Gmail IMAP credentials**
   ```text
   Update IMAP/SMTP user and app password in configured activities/settings.
   ```

4. **Set `HostelDB.xlsx` path**
   ```text
   Ensure workbook path points to your valid HostelDB.xlsx location.
   ```

5. **Configure delay in settings/workflow**
   ```text
   Set WAIT_DELAY (or delay activity duration) as per policy.
   ```

6. **Run `Main.xaml`**
   ```text
   Start process from Main.xaml in UiPath Studio.
   ```

---

## 🔑 CONFIGURATION TABLE

| Variable | Description | Example |
|---|---|---|
| IMAP_HOST | Gmail IMAP server | `imap.gmail.com` |
| IMAP_PORT | Secure port | `993` |
| IMAP_USER | Warden Gmail address | `warden@gmail.com` |
| IMAP_PASSWORD | Gmail App Password | `xxxx xxxx xxxx xxxx` |
| EXCEL_PATH | Full path to HostelDB.xlsx | `C:\Data\HostelDB.xlsx` |
| WAIT_DELAY | Hours to wait for reply | `24` |

---

## 📊 EXCEL DATABASE SCHEMA

| Column | Type | Description |
|---|---|---|
| StudentID | Text | Unique student identifier (e.g., `S001`) |
| StudentName | Text | Student full name |
| ParentEmail | Text | Parent/guardian email address |
| LeaveDate | Date/Text | Leave period/date requested |
| Reason | Text | Leave reason |
| Status | Text | `Pending`, `Approved`, or `Rejected` |
| DecisionTimestamp | DateTime/Text | Final decision time |

---

## 📧 EMAIL FLOW DIAGRAM

```mermaid
flowchart TD
    A[Phase 1 Mail] --> B[Parent Action]
    B --> C[Phase 2 Parse via IMAP]
    C --> D[Phase 3 Outcome Mail]

    A1[Sender: Hostel Admin Gmail] --- A
    A2[Receiver: Parent Email] --- A
    A3[Subject: Leave Approval Request - StudentID] --- A
    A4[Body Type: HTML with mailto buttons] --- A

    D1[Sender: Hostel Admin Gmail] --- D
    D2[Receivers: Parent + Warden] --- D
    D3[Subject: Decision + StudentID] --- D
    D4[Body Type: Text/notification summary] --- D
```

---

## 🧠 DECISION LOGIC (code-style block)

```text
IF subject contains "APPROVE-{ID}" → Status = Approved
ELSE IF subject contains "REJECT-{ID}" → Status = Rejected
ELSE IF body contains "APPROVE"      → Status = Approved
ELSE IF body contains "REJECT"       → Status = Rejected
ELSE                                 → Status = Pending (no change)
```

---

## 🤝 CONTRIBUTING

Contributions are welcome and encouraged.

1. Fork the repository
2. Create a branch: `feature/your-feature`
3. Commit clear, scoped changes
4. Open a Pull Request with implementation details and test notes

---

## 📄 LICENSE + 👤 AUTHOR

- **License:** MIT
- **Author:** [shiny1606](https://github.com/shiny1606)

