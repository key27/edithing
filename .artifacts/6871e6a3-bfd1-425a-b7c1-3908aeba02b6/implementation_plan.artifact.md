# Lightweight Code Analyzer, Typo Tracker, and Syntax Corrector Implementation Plan

Implement an ultra-lightweight, memory-efficient code analysis, typo tracking, and syntax correction engine powered by Rust FFI, integrated into the Flutter text editor (`edithing by RNF`).

## User Review Required

> [!IMPORTANT]
> **Memory Constraint**: To keep memory usage well below Windows Notepad and avoid heavy LSP (Language Server Protocol) overhead (which consumes 100+ MB), we will use **pure regex and rule-based heuristic scanning** in Rust. This consumes virtually zero extra memory (< 1 MB) and runs in microseconds.

## Proposed Changes

### Rust Backend (`rust/src/api/`)

#### [NEW] [analyzer.rs](file:///C:/Users/RNF/StudioProjects/flutter_rust_bridge/rust/src/api/analyzer.rs)
- Implement `Diagnostic` struct (`line`, `column`, `message`, `suggestion`, `diagnostic_type` [Typo, Syntax, Style]).
- Implement lightweight rule engine:
  - **Typo Tracker**: Checks common English typos (`teh` -> `the`, `recieve` -> `receive`, `Writen` -> `Written`, etc.).
  - **Syntax Corrector**: Checks common syntax issues across languages (e.g. missing semicolons in Rust/JS, unclosed brackets/parentheses `()`, `[]`, `{}`).
  - **Command Syntax Corrector**: Validates common CLI command patterns.
- Expose `#[flutter_rust_bridge::frb(sync)] pub fn analyze_code(content: String, file_ext: String) -> Vec<Diagnostic>`.

### Flutter Frontend (`lib/`)

#### [NEW] [analysis_diagnostic.dart](file:///C:/Users/RNF/StudioProjects/flutter_rust_bridge/lib/models/analysis_diagnostic.dart)
- Dart model matching the Rust `Diagnostic` struct.

#### [MODIFY] [main.dart](file:///C:/Users/RNF/StudioProjects/flutter_rust_bridge/lib/main.dart)
- Add a lightweight bottom panel or status badge showing analysis results and one-click quick fixes (typo corrections & syntax fixes).

## Verification Plan

### Automated Tests
- Build and run the app in release mode to verify memory footprint remains minimal.

### Manual Verification
- Type text with deliberate typos (`teh`, `recieve`) and syntax issues (unclosed brackets, missing semicolons) and verify instant detection and correction suggestions.
