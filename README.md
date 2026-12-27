# ProMotionLock120 0.1.0

Experimental source only. Requires Theos with an iOS 15+ SDK and rootless ElleKit on the device. Run make clean package FINALPACKAGE=1 in this folder. Transfer the resulting packages/*.deb to the iPad and install through Sileo. Fully quit and reopen Safari.

Use a single Safari window. Disable CAHighFPS for both runs. First reproduce the issue without this package using a fullscreen video with controls hidden for 30 seconds. Repeat after installation. The green square should remain visible and stationary. Check device console for [PM120] submissions/s. These are CPU submissions, not physical refresh measurements. A missing square means the overlay test is inconclusive. A visible square with artifacts means this setup did not suppress them. Try the same video inline to check fullscreen coverage.

Runs throughout active Safari use. May increase power consumption or affect window behavior. Remove in Sileo and fully quit and reopen Safari to restore normal operation. No SpringBoard or backboardd injection. No guaranteed refresh lock.

## Windows build

Commit this entire directory including .github at the repository root on the default branch. Select Actions → Build ProMotionLock120 → Run workflow. Extract the artifact ZIP to obtain the Debian package. No local SDK required.
