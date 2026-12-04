# djdrop Apple Silicon Build

## Intent

Ship a usable macOS Apple Silicon version of djdrop while preserving the
existing Windows build and behavior. Success means an arm64 macOS bundle can
be built by CI, launches with a visible download/search/settings window, and
retains the existing Rust download pipeline.

## Goals

- Add a macOS arm64 (`aarch64-apple-darwin`) packaging path.
- Keep Windows NSIS packaging unchanged.
- Replace the Win32-only floating circle with a visible Tauri window on macOS.
- Fetch and bundle macOS arm64 versions of required command-line tools.
- Add CI that produces a downloadable `.dmg` artifact.

## Non-goals

- Reimplement the floating circle using AppKit in this change.
- Produce a universal Intel/Apple Silicon binary.
- Change download routing, credentials, or provider behavior.

## Approaches

1. Native macOS arm64 Tauri bundle with a regular visible window (selected):
   smallest usable cross-platform change; keeps the existing frontend and Rust
   backend and avoids introducing AppKit bindings.
2. Packaging-only retarget: smaller diff, but the macOS app would lack its
   primary UI because the circle is Win32-only.

## Design

- Make the panel window visible on non-Windows platforms and give it a normal
  macOS title bar/window size; retain the hidden popup behavior on Windows.
- Make the build configuration choose `dmg` on macOS and `nsis` on Windows.
- Add a macOS-arm64 GitHub Actions job using `macos-14`, install Rust with the
  arm64 target, fetch arm64 `yt-dlp`, `ffmpeg`, `ffprobe`, `deno`, and `slskd`,
  then upload the generated DMG.
- Keep platform-specific executable naming and subprocess behavior behind the
  existing `cfg!(windows)` branches.
- Update README/build instructions to document the Apple Silicon artifact and
  the Intel/universal build as unsupported for now.

## Verification

- Run frontend tests and the Rust library tests on the current host.
- Run the production frontend build.
- Validate the CI configuration and confirm the macOS bundle target/settings in
  the changed files.
- If a macOS runner is unavailable from this environment, report that the DMG
  must be produced by the new CI workflow rather than claiming a local DMG.
