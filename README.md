# ProMotionLock120 0.2.0 • SpringBoard experiment

Rootless arm64 Theos source. This replaces 0.1.2 under the same package ID. Keep the old Safari deb. Update Tweak.m, ProMotionLock120.plist and control together. Use the existing Build ProMotionLock120 workflow. Install the extracted deb in Sileo, respring once and reopen Safari from a fully closed state.

Wait 15 seconds after respring. Lock and wake once if needed. Test the idle Home Screen first, then Safari fullscreen, PiP over Home and another app, each for 30 seconds hands-off. Repeat after sleep. Disable CAHighFPS for comparison. Note artifacts and any input or rotation issues.

This version only loads in SpringBoard. It needs an active 120 Hz display window scene to start and attempts to keep drawing across app switches. The private display state notification may fail or be stale. Zero state pauses Metal. Check console for [PM120] display state, overlay started, and submission counts every 10 seconds. These do not measure panel refresh. No visible marker is expected. Continuous rendering may increase battery drain.

A temporary timestamp attempts to skip startup on a second SpringBoard launch within 90 seconds. If skipped, wait over 90 seconds then respring again. This cannot prevent all crashes. Remove in Sileo and respring if unstable. If the interface keeps restarting, reboot, re-jailbreak with tweak injection disabled, remove this package, then restore injection. Reinstall 0.1.2 for Safari-only use.
