# macOS Testing Guide

## What Was Fixed

The macOS app now works as a **background agent** that stays alive and displays exercise reminders as **force-front modals**:

1. **App Lifecycle**: Starts hidden on launch, runs as a background process
2. **Tray Integration**: System tray icon in menu bar (click to manage)
3. **Reminders**: Fires at exact clock hours (10:00, 18:00, 19:00, 20:00, 21:00)
4. **Exercise Modal**: Pops up center-screen, forces attention, auto-closes after completion
5. **Auto-Hide**: Window hides back to tray after exercise completes

---

## ⚠️ Critical: App Must Stay Running

**The app window can be hidden, but the app PROCESS must be running for reminders to fire.**

- If you **close the app completely** (quit from tray menu), reminders will NOT fire
- If you **close the window** (press the red X button), the app stays alive in the background ✓
- You can minimize or hide the window, but don't quit the app
- Keep Console.app open to see when reminders fire

---

## 🧪 Quick Testing (5 or 10 minute intervals)

### Why I Provided Quick Intervals

With exact-hour scheduling (10:00, 18:00-21:00), you'd wait hours to test! Instead:

1. **New Option**: Settings now include **5 min** and **10 min** intervals (marked "test")
2. **Turn Off Exact Hours**: In Settings, toggle OFF **"Run at exact clock hours"**
3. **Select 5 min or 10 min**: From the "Reminder interval" dropdown
4. **Keep App Open**: Don't close the window or quit the app
5. **Wait**: In 5-10 minutes, notification should appear
6. **Check Console.app**: Watch for: `🔔 Reminder due at...` and `✅ Notification shown`

### Step-by-Step Test Setup

```
Settings Screen:
  ✅ Allow notifications: ENABLED (you already have this)
  
  Reminders section:
    ❌ Toggle OFF: "Run at exact clock hours" 
       (This was ON by default)
    
    ✓ Select: "Reminder interval" → "5 min (test)"
       (Shows in dropdown now)
    
  System section:
    ✅ "Start at login": You can keep this ON or OFF
  
  After changing these:
    → App will re-arm scheduler for next 5-min reminder
    → Console logs will show: "Scheduler started: every 5 min."
```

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

#### Option A: Quick Test (Recommended First Step)
1. Go to **Settings** tab
2. **Toggle OFF**: "Run at exact clock hours" 
3. **Select** "Reminder interval" → **"5 min (test)"**
4. Leave the app open for ~5 minutes
5. You should see:
   - 🔔 **Notification** in the top-right corner
   - 🪟 **Exercise modal** pops up center-screen
6. Check Console.app logs for:
   ```
   Scheduler started: every 5 min.
   🔔 Reminder due at HH:MM:SS
   ✅ Notification shown. Triggering exercise modal.
   ```

#### Option B: Wait for Next Scheduled Hour (If You Keep Exact Hours ON)
- Scheduled hours: **10:00, 18:00, 19:00, 20:00, 21:00**
- At the next hour, you should see the notification + exercise modal

#### Option C: Trigger Manually (Immediate Test)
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

### ❌ App Not Running / Process Exited
**Issue**: After a few minutes, app is no longer in Activity Monitor

**Fix**:
1. Click the tray icon (if visible) → "Open TKK EyeGuard"
2. Or open Terminal and run:
   ```bash
   ps aux | grep -i eyeguard
   # If nothing appears, app process is not running
   ```
3. If the app is quitting unexpectedly:
   - Reinstall the DMG (app might be corrupted)
   - Check Console.app for crash logs

### ❌ Closed the App Window (Red X Button) — Is It Really Running?
**What should happen**: Clicking the red X button **hides** the window, NOT quits the app
- The process should still be running (check Activity Monitor or `ps aux`)
- Tray icon should still be visible in menu bar
- Reminders should still fire

**If the process exited instead**:
- There may be a crash; check Console.app logs
- Verify notification permissions are granted
- Try reopening from Finder

### ❌ Quit the App (From Tray Menu)
**Important**: Don't click **"Quit"** from the tray menu unless you want to stop the app
- Only click **"Quit"** if you want to stop reminders completely
- To pause temporarily, just close the window (red X button) — app stays alive ✓



### ❌ No Notification after 5 or 10 Minutes (Test Mode)
**Issue**: You enabled test mode (5 min interval, exact hours OFF) but no reminder after 5 minutes

**Checklist**:
1. ✅ App process running? → `ps aux | grep -i eyeguard`
2. ✅ Tray icon visible in menu bar (top-right)?
3. ✅ Settings changed and saved? → Try closing/reopening the app window
4. ✅ Notification permission granted? → System Preferences → Notifications
5. ✅ Keep app open? → Don't click "Quit" from tray menu
6. ✅ Console logs showing scheduler restarted? → Check for "Scheduler started: every 5 min"

**If still no notification**:
- Click tray → **"Remind me now"** to test the notification path
- If that works, the scheduler might not be reconfiguring properly (try app restart)
- Check Console.app for errors (search "EyeGuard")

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

