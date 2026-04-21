# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Markdown Drop** is a native macOS utility that converts files and public web content into Markdown directly from Finder and browser sharing surfaces (Finder Quick Action Extension + Safari Share Extension). The app is in the planning/PRD phase — no Swift/Xcode project exists yet.

## Architecture

### Planned Stack
- **Frontend**: Swift / SwiftUI macOS application
- **System Integration**: Finder Quick Action Extension + Safari Share Extension
- **Conversion Engine**: Bundled MarkItDown runtime (local, on-device — no network calls for conversion)
- **Distribution**: Signed `.app`, DMG, Homebrew Cask

### Conversion Engine Options (in `resources/`)
Two reference implementations are provided as bundled runtime candidates:

| Folder | Language | Package |
|--------|----------|---------|
| `resources/microsoft/markitdown` | Python 3.10+ | `pip install 'markitdown[all]'` |
| `resources/managedcode/markitdown` | C# / .NET 9 | `dotnet add package ManagedCode.MarkItDown` |

The Python library (`microsoft/markitdown`) is the upstream original. The .NET library (`managedcode/markitdown`) is a C# port — more natural to bundle with a Swift app via a helper process or Swift Package.

### Key Design Constraints
- All conversions run **locally on-device** — no server calls
- Source files are **never modified**
- Output saves beside source files (URL conversions go to `~/Downloads`)
- Name collisions: append `-1`, `-2`, etc. — never overwrite
- Batch conversion runs in a **background queue**, one job per file

## PRD Reference

The full product spec lives at `doc/PRD - MarkdownDrop.md`. Key decisions encoded there:
- v1 scope: Finder conversion + Safari Share Extension + batch + notifications + setup wizard + YouTube metadata/transcript
- Deferred: Chrome extension, cancellation UI, AI summaries, cross-platform
- Error logs go to the source folder (if all files share one) or `~/Downloads/Markdown Drop Logs/`
- Notifications: success / partial-success / failure — no blocking modal dialogs

## Python MarkItDown (CLI reference)

```bash
# Install
pip install 'markitdown[all]'

# Convert a file
markitdown path-to-file.pdf > document.md
markitdown path-to-file.pdf -o document.md

# Convert a URL
markitdown https://example.com
```

## .NET MarkItDown (C# reference)

```bash
cd resources/managedcode/markitdown
dotnet build
dotnet test
```
