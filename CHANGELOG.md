# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2025-01-01

### Added
- Initial automation: Excel reading, IMAP email fetch
- HTML email template with mailto action buttons
- Three-phase workflow: Send -> Fetch -> Notify

## [1.1.0] - 2025-01-15

### Fixed
- Decision reading: Subject-priority logic over body
- False approval bug: REJECT in body now correctly detected

### Changed
- Email body changed to HTML with IsBodyHtml = True
- Added APPROVE-<StudentID> / REJECT-<StudentID> subject matching
