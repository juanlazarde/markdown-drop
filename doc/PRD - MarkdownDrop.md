# Product Requirements Document

## Markdown Drop

**Version:** 1.1
**Date:** 2026-04-21
**Status:** In Review

---

## 1. Product Vision

Markdown Drop is a polished native macOS utility that converts files and public web content into clean Markdown directly from Finder and browser sharing surfaces.

It removes friction between raw content and modern workflows such as AI tools, documentation, research, and professional knowledge systems.

## 2. Core Promise

> Right-click almost anything. Get usable Markdown instantly.

## 3. Problem Statement

Professionals, knowledge workers, and developers on macOS lack a friction-free, native way to convert documents into Markdown directly from Finder or browser.

Converting a PDF, Word document, spreadsheet, or webpage typically requires leaving the file system and using a terminal command, script, or web tool. This breaks workflow momentum, especially during repetitive or batch work.

Target downstream uses include:

- Professional document workflows
- AI / LLM workflows
- Personal knowledge bases such as Obsidian and Notion
- Developer documentation and content pipelines
- Publishing and archival workflows

---

## 2. Goals

### 4.1 Finder Conversion

- Right-click supported files → **Convert to Markdown**
- Support single-file and multi-file selections
- Save output beside original files

### 4.2 Browser Conversion

#### Safari (v1)

- Native Share Extension support
- Convert shared public webpage URLs into Markdown

#### Chrome

- Preferred target for v1 via extension or copy-link handoff
- If not feasible for launch, defer to v1.1

### 4.3 Output Rules

- File conversions save beside source files
- URL conversions save to the default Downloads folder
- Existing files are never overwritten
- Output filenames are clean and predictable
- Conversion should require minimal user interaction

---

## 5. Non Goals (v1)

- Custom output folders
- iOS / iPadOS version
- Windows or Linux version
- Private or authenticated websites
- Custom themes
- Output templates
- Cloud sync
- User accounts
- Analytics or telemetry
- Collaborative workflows

---

## 6. Users & Use Cases

### Primary User

A Mac-native professional, developer, or entrepreneur who regularly handles documents from multiple sources and needs to convert them into usable Markdown quickly.

| Use Case | Description |
| --- | --- |
| Single-file convert | Right-click a PDF and create a `.md` beside it |
| Batch convert | Select 10 files and convert all at once |
| Pre-AI prep | Convert a report or contract before using ChatGPT or Claude |
| Knowledge base import | Convert documents before importing into Obsidian or Notion |
| Dev workflow | Convert docs into Markdown for README or content pipelines |
| Screenshot / scan to text | Convert image-based content into searchable Markdown |
| Web capture | Share a public webpage URL and save Markdown locally |
| YouTube capture | Save video metadata and transcript as Markdown |

---

## 7. Functional Requirements

## 7.1 Supported Content

Markdown Drop targets broad compatibility with formats supported by MarkItDown. Some plugin-based formats may be experimental in v1.

### Files

- PDF
- DOCX
- XLSX
- PPTX
- HTML
- CSV
- TXT
- Images where OCR is supported

### URLs

- Public webpages
- YouTube links

### YouTube Output

- Title
- Channel
- URL
- Publish date
- Description
- Transcript when publicly available

## 7.2 Conversion Behavior

- Each source item is converted independently
- Conversion runs locally on-device using bundled runtimes
- Original source files are never modified or deleted
- Default output name: `{original_filename}.md`
- Example: `report.pdf` → `report.md`

### Name Collision Handling

If `report.md` already exists:

- `report-1.md`
- `report-2.md`

Never overwrite silently.

### Responsiveness

- Conversion runs in the background
- Users can continue using Finder during operations

## 7.3 Progress Feedback

For jobs lasting longer than 3 seconds:

- Show visible progress state
- Show progress notifications for batch work

Cancellation support is deferred to v1.1.

## 7.4 Notifications

### Success, Single File

`report.md created`

### Success, Batch

`5 files converted to Markdown`

### Partial Success

`3 of 5 files converted. 2 failed. Click to view details.`

### Total Failure

`Conversion failed. Click to view details.`

No blocking modal dialogs during conversion.

## 7.5 Error Handling

- Unsupported or corrupt files are skipped
- Remaining files continue processing
- Every failure triggers visible feedback

### Error Log Location

If all files originate from one folder:

- Write `markdowndrop-errors.log` in that folder

Otherwise:

- Write logs to `~/Downloads/Markdown Drop Logs/`

Logs never include file contents.

---

## 8. Data Privacy & Security

## Core Principle

Markdown Drop does not rely on any server operated by us.

By default, all v1 conversions run locally on the user’s Mac.

### Local Processing

- Bundled runtimes execute on-device
- OCR uses local macOS capabilities where available

### Future AI Features

Future AI-assisted features may require explicit user opt-in and separate permissions.

### What Markdown Drop Never Does

- Never sends content to servers we operate
- Never stores API keys outside macOS Keychain
- Never includes file contents in logs
- Never bundles analytics SDKs

---

## 9. UX

### 9.1. UX Principles

- Zero friction
- Native macOS feel
- Fast feedback
- Quiet background execution
- Trustworthy privacy posture
- Minimal prompts

### 9.2 UX Flow

```text

User selects 1-N files in Finder
        ↓
Right-click → Convert to Markdown
        ↓
Conversion runs in background
        ↓
   Success                Error(s)
        ↓                     ↓
.md files appear       Success files + error log
        ↓                     ↓
macOS notification     Notification with details
```

---

## 8. Onboarding

First launch setup wizard:

1. Enable Finder extension
2. Enable Share Extension
3. Run sample conversion
4. Done

Goal: first successful conversion within 2 minutes of install.

## 9. Technical Architecture

### Frontend

- Swift / SwiftUI macOS application

### System Integration

- Finder Quick Action Extension
- Share Extension

### Conversion Engine

Native macOS conversion experience powered by bundled MarkItDown runtimes.

Upstream project:

<https://github.com/microsoft/markitdown>

### Worker Model

- Background queue for batch conversions
- Independent job handling per file

### Distribution

- Signed .app
- DMG release
- Homebrew Cask

---

## 10. v1 Scope Boundary

### Included in v1

- Finder file conversion
- Safari URL conversion
- Batch conversion
- Notifications
- Setup wizard
- Basic YouTube metadata + transcript capture
- Homebrew + DMG install

### Deferred Beyond v1

- Chrome native extension if needed
- Advanced OCR improvements
- Folder watch mode
- Cancellation UI
- AI summaries
- Smart chunking for LLMs
- Cross-platform versions

---

## 11. Success Metrics

### Product

- First successful conversion within 2 minutes of install
- Supported-format conversion success rate >95%
- Fewer than 5% of issues related to onboarding confusion

### Adoption (90 Days)

- 25 GitHub stars
- 50 installs
- 10 weekly active users
- 5 external contributor pull requests

---

## 12. Roadmap

### v1.0

- Core Finder conversion
- Safari URL conversion
- Notifications
- Batch processing
- Setup wizard
- Homebrew + DMG

### v1.1

- Chrome support expansion
- OCR improvements
- Better webpage extraction
- Preferences pane
- Progress UI refinements

### v2

- Markdown viewer
- AI summaries
- Smart chunking
- Automations
- Cross-platform evaluation

---

## 13. Launch Strategy

### Launch Assets

- Beautiful README with GIF demo
- 20-second product video
- Screenshots
- Homebrew install command
- Comparison vs CLI workflow friction

### Launch Message

Markdown Drop brings right-click Markdown conversion to macOS.

### Distribution Targets

- GitHub Trending
- Hacker News Show HN
- Reddit r/macapps
- Reddit r/ObsidianMD
- Reddit r/LocalLLaMA
- X
- LinkedIn

---

## 14. Risks to Solve Early

1. macOS extension setup confusion
2. Slow large PDF conversions
3. Messy webpage extraction quality
4. Gatekeeper / notarization friction
5. Weak user understanding of Markdown value
6. Apple sandbox / extension limitations
7. Upstream dependency changes in MarkItDown

## 14. Marketing

> Native Mac Markdown capture utility powered by MarkItDown.
