# ProMotionLock120 0.3.2

Experimental SpringBoard tweak for display artifacts that disappear during high-refresh activity. A transparent 1×1 Metal surface requests 120 FPS while the display is awake. iOS controls the physical refresh rate. This workaround may increase battery use and cannot repair hardware.

## Compatibility

- Targets iOS and iPadOS 15.0 or later on a ProMotion device with a compatible rootless jailbreak and ElleKit. The display must report at least 120 FPS.
- Version 0.2.0 suppressed artifacts on one 10.5-inch iPad Pro running iPadOS 17.7.11. Artifacts briefly returned after wake. No physical refresh measurements were taken.
- Version 0.3.2 supports arm64 and arm64e and requires PreferenceLoader. The new build, other devices, iPhones and other firmware versions need testing. SpringBoard scenes and the private display notification may behave differently across versions.

## Build and install

Commit the extracted files at the repository root, including .github/workflows/build.yml. Run Actions → Build ProMotionLock120 → Run workflow. Download the ProMotionLock120-rootless artifact and extract the .deb. The workflow checks both architectures in the packaged dylib. The rootless Debian architecture label stays iphoneos-arm64.

Keep a working older package. Install via Sileo, respring once and wait 15 seconds. No visible indicator is expected. Initialization starts after the selected delay (eight seconds by default). If a second launch occurs within 90 seconds of initialization, the restart guard may skip that entire session. Wait over 90 seconds before another respring.

## Test and recovery

Disable competing refresh tweaks for comparison. Leave each screen untouched for 30 seconds. Try a widget-free Home Screen, Settings, fullscreen Safari video with controls hidden and Picture-in-Picture. Repeat after locking for 30 seconds and waking. Check console messages tagged [PM120] for startup and display state. When reporting results include device, OS, jailbreak, tweak version and whether artifacts return after sleep.

If unstable, remove in Sileo and respring. If SpringBoard keeps restarting, reboot and use your jailbreak’s option to disable tweak injection before removing the package. The restart guard cannot prevent every crash.

## Settings → ProMotionLock120

PreferenceLoader provides the Settings page. Fully close and reopen Settings after installing. Enabled defaults to on. Switching it off removes the Metal overlay and switching it on recreates it when awake after normal startup. Startup delay choices are 2, 5, 8, 10, 15 and 30 seconds. The delay is read once per SpringBoard launch. The 90-second guard skips the entire session including live changes if triggered.

For a quick test, toggle off on a static Settings screen and wait 30 seconds. Toggle on and repeat. Check sleep and wake with each setting. To test a new delay, wait at least 90 seconds after the last initialization before respringing. Keep your 0.2.2 package for rollback.

## Respring button

Update the entire project including prefs, Restart.h, layout and .github. After installing, restart SpringBoard once and fully reopen Settings. Check the lock icon and both settings. Select a delay, tap Respring and try Cancel first. Confirm on a second attempt. This uses private system APIs and may behave differently by OS version.

Confirmation stores a short-lived timestamp. The first SpringBoard launch within 15 seconds can consume it before the selected delay and skip the 90-second guard once. A failed request could also affect an unrelated launch within that window. Use the jailbreak respring option if the action is unavailable. Keep the previous working package for rollback.
