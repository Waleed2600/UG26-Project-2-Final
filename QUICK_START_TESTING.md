# 🚀 Quick Start Testing Script

## Before You Start
Make sure your device/emulator is connected:
```bash
flutter devices
```

---

## Step 1: Clean Build
```bash
cd "c:\Users\Samia Moid\Desktop\UG26 Project 2\mental_zen"
flutter clean
flutter pub get
flutter build apk --debug
```

---

## Step 2: Run the App
```bash
flutter run
```

Or for verbose logs:
```bash
flutter run -v
```

---

## Step 3: Quick Smoke Test

### 3.1 Navigate to Reminders
1. Open app
2. Login if needed
3. Navigate to Reminders tab

### 3.2 Create Test Reminder (2 minutes from now)
1. Tap the **+** (FAB) button
2. Enter title: **"Test Alert"**
3. Set time to **current time + 2 minutes**
   - Example: If now is 2:30 PM, set to 2:32 PM
4. Leave days empty (Daily)
5. Tap **Create**

### 3.3 Watch the Logs
Open a separate terminal and run:
```bash
flutter logs
```

Look for these logs:
```
⏰ Adding reminder: id=..., title="Test Alert", time=...
⏰ Reminder add success: id=...
🔔 Scheduled daily reminder: id=..., time=..., notifId=...
⏰ Reminders stream update: count=1, userId=...
```

### 3.4 Wait for Notification
- ⏰ **Wait 2 minutes**
- 📱 **Notification should appear**
- ✅ **Check that notification says:** "Test Alert - Time for your daily check-in"

### 3.5 Verify in Firestore
1. Go to Firebase Console
2. Navigate to Firestore Database
3. Check path: `users/{your-user-id}/reminders`
4. Verify document exists with all fields

---

## Step 4: Test CRUD Operations

### Test Edit
1. Tap the **pencil icon** on reminder
2. Change time to current time + 3 minutes
3. Tap **Update**
4. **Check logs** for:
   ```
   ⏰ Updating reminder: id=..., enabled=true
   ⏰ Cancelled reminder: id=...
   🔔 Scheduled daily reminder: id=..., time=NEW_TIME
   ```

### Test Toggle
1. Toggle the **switch** to OFF
2. **Check logs** for:
   ```
   ⏰ Updating reminder: id=..., enabled=false
   ⏰ Cancelled reminder: id=...
   ```
3. Toggle back to ON
4. **Check logs** for rescheduling

### Test Delete
1. **Swipe left** on reminder card
2. Confirm deletion
3. **Check logs** for:
   ```
   ⏰ Deleting reminder: id=...
   ⏰ Reminder delete success: id=...
   ⏰ Cancelled reminder: id=...
   ```
4. Verify deleted from Firestore

---

## Step 5: Test Weekly Reminders

1. Create new reminder
2. Set time: current time + 2 minutes
3. Select specific days: **Mon, Wed, Fri**
4. Tap **Create**
5. **Check logs** for:
   ```
   ⏰ Scheduled weekly reminder: id=..., days=Mon, Wed, Fri, time=...
   ```
6. **Note**: Multiple notification IDs scheduled (one per day)

---

## Step 6: Test Permissions

### If Permission Granted
- ✅ No orange banner should appear
- ✅ Logs show: `🔔 Notification permission granted`

### If Permission Denied
- ⚠️ Orange banner appears at top
- ⚠️ Logs show: `🔔 Notification permission denied`
- To fix: Settings → Apps → Mental Zen → Notifications → Enable

---

## Step 7: Check Pending Notifications (Debug)

Add this temporary code to `reminders_screen.dart`:

```dart
// Add button in AppBar actions
actions: [
  IconButton(
    icon: Icon(Icons.bug_report),
    onPressed: () async {
      final pending = await _notificationService.getPendingNotifications();
      print('📋 Pending notifications: ${pending.length}');
      for (var notif in pending) {
        print('  - ID: ${notif.id}, Title: ${notif.title}');
      }
    },
  ),
],
```

Tap the bug icon to see pending notifications in logs.

---

## 🎯 Success Criteria

✅ **Pass**: All of the following work:
- [x] Reminder created and appears in UI
- [x] Reminder saved to Firestore
- [x] Notification fires after 2 minutes
- [x] Edit updates reminder and reschedules notification
- [x] Toggle cancels/reschedules notification
- [x] Delete removes reminder and cancels notification
- [x] All logs appear correctly

❌ **Fail**: If any of the above doesn't work, check:
1. Logs for errors
2. Firestore rules
3. Notification permissions
4. Device date/time settings
5. Battery optimization settings

---

## 📊 Expected Timeline

- **Step 1-2**: 2-3 minutes (build + run)
- **Step 3**: 5 minutes (create + wait for notification)
- **Step 4**: 3 minutes (CRUD operations)
- **Step 5**: 3 minutes (weekly reminder)
- **Step 6**: 1 minute (permission check)
- **Step 7**: 1 minute (debug)

**Total**: ~15 minutes for full smoke test

---

## 🐛 Troubleshooting

### Issue: No notification after 2 minutes
**Check**:
```bash
# In flutter logs, search for:
grep "Scheduled" flutter_logs.txt

# Check pending notifications (add debug button)
# Look for notification permission
grep "permission" flutter_logs.txt
```

### Issue: Firestore write fails
**Check**:
```bash
# Look for Firestore errors
grep "Reminder add failed" flutter_logs.txt
grep "Reminder update failed" flutter_logs.txt
```

### Issue: App crashes
**Check**:
```bash
# Get full stack trace
flutter run --verbose
# Or
adb logcat | grep -i "flutter\|fatal\|exception"
```

---

## 📝 Test Report Template

Fill this out after testing:

```
## Test Report - [Date]

### Environment
- Device: [Name]
- Android: [Version]
- Flutter: [Version]

### Results
- ✅ / ❌ Reminder creation
- ✅ / ❌ Notification delivery
- ✅ / ❌ Edit reminder
- ✅ / ❌ Toggle reminder
- ✅ / ❌ Delete reminder
- ✅ / ❌ Weekly reminders
- ✅ / ❌ Permission handling

### Logs
[Paste key logs here]

### Issues
[List any problems encountered]
```

---

## 🎉 Ready to Test!

Run through the steps above and document your results. Good luck! 🚀
