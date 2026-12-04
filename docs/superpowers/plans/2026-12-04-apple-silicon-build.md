# djdrop Apple Silicon Build Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add a usable macOS Apple Silicon build of djdrop while preserving the existing Windows build.

**Architecture:** Keep the existing Rust downloader and React frontend. Gate the Win32 floating circle and Windows-only dependencies behind `cfg(windows)`, show the existing panels window on macOS, and select the platform-appropriate Tauri bundle target. Build macOS arm64 in GitHub Actions with native arm64 CLI dependencies.

**Tech Stack:** Tauri 2, Rust, React/Vite, npm, GitHub Actions, macOS 14 arm64.

**Spec:** `docs/superpowers/specs/2026-12-04-apple-silicon-design.md`

## Global Constraints

- Preserve Windows NSIS packaging and behavior.
- Target `aarch64-apple-darwin`; do not add universal/Intel packaging.
- Do not change download routing, credentials, or provider behavior.
- Use macOS arm64 versions of bundled command-line tools.

## Review Focus

- macOS must show a usable window even though the Win32 circle is absent; test through platform-gated setup configuration.
- Windows must retain hidden popup behavior; preserve existing Windows config branch.
- macOS binary names must omit `.exe`; verify fetch script and runtime path conventions.
- CI must upload the actual arm64 DMG, not an app bundle or Intel artifact.
- Existing frontend and Rust tests must remain green.

### Task 1: Cross-platform Tauri window configuration

**Files:**
- Modify: `src-tauri/src/lib.rs`
- Test: existing Rust library test/build checks

**Interfaces:**
- Consumes existing `run()` setup and `cfg(windows)` native circle module.
- Produces platform-specific window visibility/decorations behavior.

- [ ] **Step 1:** Add compile-time platform branches so Windows keeps the hidden, undecorated, always-on-top, non-resizable panels window while non-Windows starts with a visible, decorated, resizable normal window.
- [ ] **Step 2:** Run `cargo test --lib` from `src-tauri` and confirm the library compiles on the current host.

### Task 2: Platform-specific Tauri bundle targets

**Files:**
- Modify: `src-tauri/tauri.conf.json`

**Interfaces:**
- Consumes Tauri’s platform-specific bundle target syntax.
- Produces `dmg` output on macOS and `nsis` output on Windows.

- [ ] **Step 1:** Replace the fixed `nsis` target with a platform-specific target configuration selecting `dmg` for macOS and `nsis` for Windows.
- [ ] **Step 2:** Keep existing icons/resources and Windows NSIS install settings intact.
- [ ] **Step 3:** Validate the JSON and inspect the resulting target configuration with the Tauri CLI if available.

### Task 3: macOS arm64 dependency fetch and CI artifact

**Files:**
- Modify: `.github/workflows/build-msi.yml` or rename/create a platform build workflow.
- Create: `scripts/fetch-binaries.sh`
- Modify: `README.md`

**Interfaces:**
- Consumes the existing Tauri build command and `src-tauri/binaries/` resource mapping.
- Produces a macOS arm64 DMG uploaded as a GitHub Actions artifact.

- [ ] **Step 1:** Add a macOS 14 arm64 workflow job that installs Node, Python, Rust, and the `aarch64-apple-darwin` target, runs tests, builds, and uploads `src-tauri/target/aarch64-apple-darwin/release/bundle/dmg/*.dmg`.
- [ ] **Step 2:** Add a macOS shell fetch script that downloads arm64 `yt-dlp`, ffmpeg/ffprobe, Deno, and slskd into the names expected by the Rust runtime; build or install an arm64 spotDL executable using the project’s existing approach.
- [ ] **Step 3:** Keep the Windows workflow and PowerShell fetch pipeline intact.
- [ ] **Step 4:** Document the Apple Silicon artifact, CI workflow, and unsupported Intel/universal builds.

### Task 4: Verification and artifact handoff

**Files:**
- No source changes unless verification exposes a defect.

- [ ] **Step 1:** Run `npm test -- --run src`.
- [ ] **Step 2:** Run `cargo test --lib` from `src-tauri`.
- [ ] **Step 3:** Run `npm run build`.
- [ ] **Step 4:** Validate workflow/config syntax and report whether a local DMG exists; if not, provide the GitHub Actions artifact path and explain that macOS CI must produce it.
