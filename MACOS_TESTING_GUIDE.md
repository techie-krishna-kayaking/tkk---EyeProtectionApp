# macOS Testing Guide

## 🎯 How It Works Now

**Hourly Reminders — Every Hour On The Hour**

- App launches at **9:15 AM** → First reminder at **10:00 AM** ✅
- Next reminder at **11:00 AM** ✅
- Then **12:00 PM, 1:00 PM, 2:00 PM**, etc. (every hour until you turn off the computer)
- **If in a meeting** (microphone detected) → Reminder skipped for that hour
- **If you quit the app** → Reminders stop (no background process running)

---

## ⚠️ Critical: App Must Stay Running

**The app window can be hidden, but the app PROCESS must be running for reminders to fire.**

- If you **close the app completely** (quit from tray menu), reminders will NOT fire
- If you **close the window** (press the red X button), the app stays alive in the background ✓
- You can minimize or hide the window, but don't quit the app
- Keep Console.app open to see when reminders fire

---

## 🧪 Quick Testing (5 or 10 minute intervals)

### Why Test Intervals Exist

By default, the app uses **hourly-on-the-hour mode**. To test reminders work **without waiting 1 hour**:

1. Go to **Settings** → **Test Mode** section
2. Toggle interval to **5 min** or **10 min**
3. The app will remind you every 5/10 minutes instead (for testing only)
4. Once verified, switch back to **Settings** (hourly mode, no settings needed)

---

### Step-by-Step Test Setup

```
App is launched with HOURLY MODE by default ✅
(No configuration needed for normal use)

To quickly verify hourly reminders work:
  Test Mode section (in Settings):
    ✓ Click "Quick test reminder" dropdown
    ✓ Select "5 min (test)" or "10 min (test)"
  
  After changing:
    → App will re-arm for next 5-min test reminder
    → Console logs: "Scheduler started: every 5 min."
    → After app is verified working, switch back to hourly
```

**Then, to return to normal hourly mode**:
```
Settings → Test Mode → "Quick test reminder" → [Any option]
(But hourly mode will resume after app restart or when you close it)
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

### 4. **Check Tray Icon**
Look at **top-right of menu bar** (next to system icons like time, WiFi, battery):
- Should see a **small eye icon** 🔍 or 👀
- Click it to open the context menu
- Status: App is running and ready for hourly reminders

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

#### Option A: Quick Test (Recommended First Step) — 5 or 10 Minutes
1. Go to **Settings** tab
2. Scroll to **Test Mode** section
3. **Select** "Quick test reminder" → **"5 min (test)"**
4. **IMPORTANT**: Keep the app open for ~5 minutes (don't close the window)
5. You should see:
   - 🔔 **Notification** in the top-right corner
   - 🪟 **Exercise modal** pops up center-screen
6. Check Console.app logs for:
   ```
   Scheduler started: every 5 min.
   Hourly reminder armed for HH:MM (in Xm Ys).
   🔔 Reminder due at HH:MM:SS
   ✅ Notification shown. Triggering exercise modal.
   ```

#### Option B: Wait for Next Hour Boundary (Production Default)
- App is already set to **hourly mode** by default
- No settings needed!
- If you launch at 9:15 AM → next reminder at **10:00 AM**
- Then 11:00 AM, 12:00 PM, etc.
- Watch Console.app logs for:
  ```
  Scheduler started: hourly reminders (every hour on the hour).
  Hourly reminder armed for 10:00 (in XXm YYs).
  🔔 Reminder due at 10:00:00
  ✅ Notification shown. Triggering exercise modal.
  ```

#### Option C: Trigger Manually (Immediate Test, Any Time)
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



### ❌ No Notification at Expected Hour
**Issue**: You started the app at 9:15 AM, but didn't see a notification at 10:00 AM

**Checklist**:
1. ✅ App process running at 10:00 AM? → `ps aux | grep -i eyeguard`
2. ✅ Tray icon visible in menu bar?
3. ✅ Notification permission granted? → System Preferences → Notifications → TKK EyeGuard
4. ✅ Do Not Disturb is OFF? → Click the 🔊 icon in top-right
5. ✅ Did you quit the app? → If you clicked "Quit" from tray menu, process is not running
6. ✅ Check Console logs for:
   - `Scheduler started: hourly reminders...`
   - `Hourly reminder armed for 10:00...`
   - `🔔 Reminder due at 10:00:00`

**If missing a specific hour's reminder**:
- Check if you were in a meeting (microphone in use) → Reminder deferred
- Check if app was closed at that time → No reminders until reopened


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
- ✅ Hourly reminders on-the-hour (next hour after launch)
- ✅ Exercise pops up as modal
- ✅ Auto-hides after completion
- ✅ Test intervals for quick verification
- ⭕ Consider: Persistent tray menu (always visible)
- ⭕ Consider: Analytics dashboard in app (daily/weekly stats)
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

