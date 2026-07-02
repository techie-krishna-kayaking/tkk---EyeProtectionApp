# macOS Testing Guide

## What Was Fixed

The macOS app now works as a **background agent** that stays alive and displays exercise reminders as **force-front modals**:

1. **App Lifecycle**: Starts hidden on launch, runs as a background process
2. **Tray Integration**: System tray icon in menu bar (click to manage)
3. **Reminders**: Fires at exact clock hours (10:00, 18:00, 19:00, 20:00, 21:00)
4. **Exercise Modal**: Pops up center-screen, forces attention, auto-closes after completion
5. **Auto-Hide**: Window hides back to tray after exercise completes

---

## Step-by-Step Testing

### 1. **Download & Install Latest DMG**
- Go to [GitHub Actions Build Artifacts](https://github.com/techie-krishna-kayaking/tkk---EyeProtectionApp/actions?query=workflow:build-artifacts)
- Download the latest `TKKEyeGuard-MacOS.dmg`
- Double-click to open, drag app to Applications folder
- Open Applications folder and double-click `TKK EyeGuard` to launch

### 2. **Grant Notification Permissions**
When first launched, macOS will prompt:
- **"TKK EyeGuard would like to send notifications"** → Click **Allow**
- This is **required** for reminders to work

### 3. **Check App Running**
After launching, the **main window should NOT be visible** (that's expected on macOS):

**Verify app is running:**
```bash
# In Terminal, run:
ps aux | grep -i eyeguard
# or
ps aux | grep -i "tkk"
```

**Expected output:** You should see a process named something like `TKKEyeGuard` or `eyeguard`

### 4. **Check Tray Icon**
Look at **top-right of menu bar** (next to system icons like time, WiFi, battery):
- Should see a **small eye icon** 🔍 or 👀
- Click it to open the context menu

### 5. **Open Console to See Logs**
To debug, open **Console.app** and watch for startup messages:

```bash
# In Terminal, run:
open /Applications/Utilities/Console.app
```

Then in Console:
- Search for **"EyeGuard"** or **"TKK"** in the search box
- You should see:
  - `🔔 Reminder due at HH:MM:SS`
  - `✅ Notification shown. Triggering exercise modal.`
  - `Desktop window ready`
  - `Scheduler started: exact hours 10, 18, 19, 20, 21`

### 6. **Wait for a Reminder (or Test Manually)**

#### Option A: Wait for Next Scheduled Hour
- Scheduled hours: **10:00, 18:00, 19:00, 20:00, 21:00**
- At the next hour, you should see:
  - 🔔 **Notification** in the top-right corner
  - 🪟 **Exercise modal** pops up center-screen
  - Cannot minimize or interact with anything else until you complete the exercise

#### Option B: Trigger Manually (Immediate Test)
1. Click the **tray icon** (top-right menu bar)
2. Click **"Remind me now"**
3. Should immediately show the notification + exercise modal

### 7. **Complete the Exercise**
When the modal appears:
- Perform the 5 steps (each ~6 seconds):
  1. Look Far Away
  2. Blink
  3. Roll Clockwise
  4. Roll Anti-clockwise
  5. Relax
- After 30 seconds, you see **"Great job! ✓"** screen
- Click **"Done"**
- Window hides back to tray automatically ✅

### 8. **Verify in Activity Monitor** (Optional)
Open Activity Monitor:
```bash
open -a "Activity Monitor"
```
- Search for **"TKK"** or **"eyeguard"**
- App should be there, CPU usage ~0% when idle

---

## Troubleshooting

### ❌ App Not in Activity Monitor / Not Running
**Issue**: Process exited immediately

**Fix**:
1. Open Console.app (see Step 5)
2. Launch app again
3. Look for error messages (crash logs)
4. Common issues:
   - Notification permission denied → Grant in System Preferences
   - Missing framework → Reinstall DMG
   - Quarantine flag → Run: `xattr -d com.apple.quarantine /Applications/TKK\ EyeGuard.app`

### ❌ No Notification at Reminder Time
**Issue**: App is running but doesn't show notification

**Possible causes**:
1. **Notification permission not granted**
   - System Preferences → Notifications → TKK EyeGuard → Allow
   - Check "Show in Notification Center" is enabled
2. **Do Not Disturb is ON**
   - Click 🔊 or 🔕 icon in top-right, disable Do Not Disturb
3. **App didn't initialize properly**
   - Check Console.app logs for "Notification deferred" or errors
   - Manually test: Click tray icon → "Remind me now"

### ❌ Reminder Deferred (Message in Console)
**"Reminder deferred — microphone in use."**

This is correct behavior if you're in a call/meeting. App will surface the reminder after the meeting ends.

### ❌ Exercise Modal Doesn't Appear
**Symptoms**: Notification shows but exercise modal is hidden or doesn't pop up

**Fix**:
1. Click the tray icon
2. Click **"Open TKK EyeGuard"** to bring window to front
3. If still no modal, check the notification by clicking it

---

## Next Steps / Feature Requests

- ✅ App stays alive (background agent)
- ✅ Reminders fire at exact hours
- ✅ Exercise pops up as modal
- ⭕ Consider: Persistent tray menu (always visible)
- ⭕ Consider: Analytics dashboard in app
- ⭕ Consider: Weekly exercise report

---

## Support

If the app still doesn't work after these steps:

1. **Collect logs**:
   ```bash
   # Terminal
   open /Applications/Utilities/Console.app
   # Search for "EyeGuard" and screenshot any errors
   ```

2. **Check macOS version**: 
   ```bash
   # Terminal
   sw_vers
   # Should be macOS 10.15+ (Catalina or newer)
   ```

3. **Report the issue** with:
   - Console.app logs (errors related to TKK EyeGuard)
   - macOS version
   - Exact time you triggered the reminder
   - Whether notification permission was granted

