# Windows DWM display-off candidate for Scoop dev

This is an experimental downstream release of Zed 1.33.0 for Windows x86_64.
The Zed base is upstream 3b41dc26161f439597e42a189131869c46775d8c.
GPUI is pinned to the patched revision in Cargo.toml and Cargo.lock. The actual
functional change is in GPUI: use software pacing when Windows explicitly
reports the interactive session display is off, and resume native VSync on wake.
Normal window activation, credentials, data directory and editor behavior are
unchanged. This is not a test build with disabled activation or a temporary profile.

Validation: four focused Windows GPUI regression tests, formatting and Clippy
passed; a separate passive experimental build stayed at 5.184 W median over
181 confirmed screen-off samples (30 minutes), CPU 57 C, CPU/GPU fans
2000/2100 RPM. In the actual fault, suspending only VSyncProvider dropped
package power from 37.52 W to 5.43 W and resuming it restored 36.46 W.
Three matched cold-display-off control runs did not reproduce the fault.
The hot on-to-off transition is not yet a verified fixed-vs-unfixed comparison.
Consequently this is a candidate, not an upstream or fully accepted fix.

Build using a Windows x64 MSVC/SDK toolchain, Rust and cargo-about 0.8.2.
Run script/build-scoop-dev.ps1 from any directory. The script uses a locked
release build with LTO disabled and debug info disabled for reproducible local
packaging. It disables Zed's built-in updater at compile time, so update with
Scoop (dev/zed). The portable ZIP contains the GUI, CLI, ConPTY dependencies,
license notices and source commit links. The original source licenses apply.

The release is unsigned; no official endorsement is implied. Install after
closing/uninstalling other Zed installations if you want to avoid two copies
sharing the normal Zed user data. No user data is included in this package.