# ✅ Reminder Testing Checklist

Use this checklist to track your testing progress.

---

## 📋 Pre-Test Setup

### Environment Setup
- [ ] Device/emulator connected
- [ ] Firebase project configured
- [ ] Firestore index enabled (reminders collection)
- [ ] App built successfully
- [ ] Logs terminal open

### Verification
```bash
# Check device
flutter devices

# Check Firebase
flutter run --verbose | grep "Firebase"

# Expected: ✅ Firebase initialized successfully
```

---

## 🧪 Core Functionality Tests

### Test 1: Add Daily Reminder ⏰
- [ ] Navigate to Reminders screen
- [ ] Tap **+** button
- [ ] Enter title: "Morning Check-in"
- [ ] Set time: 09:00 AM
- [ ] Keep days empty (Daily)
- [ ] Tap **Create**
- [ ] ✅ Reminder appears in list
- [ ] ✅ Shows "Daily" under time
- [ ] ✅ Toggle is ON by default
- [ ] ✅ Snackbar: "Reminder created!"

**Expected Logs**:
```
⏰ Adding reminder: id=..., title="Morning Check-in", time=09:00 AM
⏰ Reminder add success: id=...
🔔 Scheduled daily reminder: id=..., time=09:00 AM, notifId=...
⏰ Reminders stream update: count=1, userId=...
```

**Firestore Check**:
- [ ] Document exists at: `users/{userId}/reminders/{reminderId}`
- [ ] Fields correct: id, userId, title, hour=9, minute=0, daysOfWeek=[], enabled=true

---

### Test 2: Add Weekly Reminder 📅
- [ ] Tap **+** button
- [ ] Enter title: "Weekday Reminder"
- [ ] Set time: 12:00 PM
- [ ] Select days: **Mon, Wed, Fri**
- [ ] Tap **Create**
- [ ] ✅ Reminder appears in list
- [ ] ✅ Shows "Mon, Wed, Fri" under time
- [ ] ✅ Toggle is ON

**Expected Logs**:
```
⏰ Adding reminder: id=..., title="Weekday Reminder", time=12:00 PM
⏰ Reminder add success: id=...
⏰ Scheduled weekly reminder: id=..., days=Mon, Wed, Fri, time=12:00 PM
⏰ Reminders stream update: count=2, userId=...
```

**Firestore Check**:
- [ ] daysOfWeek=[1, 3, 5]

---

### Test 3: Edit Reminder ✏️
- [ ] Tap **pencil icon** on first reminder
- [ ] Change title to: "Updated Morning"
- [ ] Change time to: 10:00 AM
- [ ] Add day: **Tuesday**
- [ ] Tap **Update**
- [ ] ✅ UI updates immediately
- [ ] ✅ Shows new time and days
- [ ] ✅ Snackbar: "Reminder updated!"

**Expected Logs**:
```
⏰ Updating reminder: id=..., enabled=true
⏰ Reminder update success: id=...
⏰ Cancelled reminder: id=..., notifId=...
🔔 Scheduled reminder: id=..., time=10:00 AM
```

**Firestore Check**:
- [ ] Document updated with new values
- [ ] updatedAt timestamp changed

---

### Test 4: Toggle Reminder ON/OFF 🔄
**Toggle OFF**:
- [ ] Toggle switch to **OFF**
- [ ] ✅ Reminder card grays out
- [ ] ✅ Icon becomes gray
- [ ] ✅ Snackbar: "Reminder disabled"

**Expected Logs**:
```
⏰ Updating reminder: id=..., enabled=false
⏰ Reminder update success: id=...
⏰ Cancelled reminder: id=..., notifId=...
```

**Toggle ON**:
- [ ] Toggle switch to **ON**
- [ ] ✅ Reminder card becomes colorful again
- [ ] ✅ Icon becomes colored
- [ ] ✅ Snackbar: "Reminder enabled"

**Expected Logs**:
```
⏰ Updating reminder: id=..., enabled=true
⏰ Reminder update success: id=...
🔔 Scheduled reminder: id=..., time=...
```

**Firestore Check**:
- [ ] enabled field changes to false/true

---

### Test 5: Delete Reminder 🗑️
- [ ] **Swipe left** on a reminder card
- [ ] ✅ Delete dialog appears: "Delete 'Reminder Title'?"
- [ ] Tap **Delete**
- [ ] ✅ Reminder removed from list
- [ ] ✅ Snackbar: "Reminder deleted"

**Expected Logs**:
```
⏰ Deleting reminder: id=...
⏰ Reminder delete success: id=...
⏰ Cancelled reminder: id=..., notifId=...
⏰ Reminders stream update: count=X, userId=...
```

**Firestore Check**:
- [ ] Document deleted from Firestore

---

### Test 6: Empty State 🎨
- [ ] Delete all reminders
- [ ] ✅ Empty state appears with:
  - ⏰ Icon
  - "No Reminders Yet"
  - "Create your first reminder to get daily check-in notifications"
  - **Add Reminder** button

- [ ] Tap **Add Reminder** button
- [ ] ✅ Add sheet opens

---

## 🔔 Notification Tests

### Test 7: Notification Delivery 📬
- [ ] Create reminder **2 minutes from now**
  - Example: If 2:30 PM now, set to 2:32 PM
- [ ] Title: "Test Notification"
- [ ] Daily reminder
- [ ] Tap **Create**
- [ ] **Wait 2 minutes** ⏳
- [ ] ✅ Notification appears
- [ ] ✅ Title: "Test Notification"
- [ ] ✅ Body: "Time for your daily check-in"
- [ ] ✅ Notification sound plays
- [ ] ✅ App icon shown

**Expected Logs** (when notification fires):
```
🔔 Notification triggered
```

---

### Test 8: Pending Notifications 🔍
**Debug Method** (Optional):
Add temporary debug button to see pending notifications:

```dart
// In reminders_screen.dart AppBar actions:
IconButton(
  icon: Icon(Icons.bug_report),
  onPressed: () async {
    final pending = await _notificationService.getPendingNotifications();
    print('📋 Pending: ${pending.length}');
    for (var n in pending) {
      print('  ID: ${n.id}, Title: ${n.title}');
    }
  },
)
```

- [ ] Tap debug button
- [ ] ✅ Logs show pending notification count
- [ ] ✅ Each enabled reminder has notification scheduled

---

## 🔐 Permission Tests

### Test 9: Permission Granted ✅
**If permission granted**:
- [ ] ✅ No orange banner at top
- [ ] ✅ Can create reminders
- [ ] ✅ Notifications fire

**Expected Logs**:
```
🔔 Local notifications initialized successfully
🔔 Notification permission granted
```

---

### Test 10: Permission Denied ⚠️
**If permission denied** (test by denying in Settings):
- [ ] ✅ Orange warning banner appears
- [ ] ✅ Banner text: "Notification permission required. Please enable in Settings."
- [ ] Can still create reminders (they just won't notify)

**Expected Logs**:
```
🔔 Local notifications initialized successfully
🔔 Notification permission denied
```

**To fix**:
- Settings → Apps → Mental Zen → Notifications → Enable
- Restart app
- [ ] ✅ Banner disappears

---

## 📊 Advanced Tests

### Test 11: Multiple Reminders 📚
- [ ] Create **5 different reminders**:
  1. 08:00 AM - Daily
  2. 10:00 AM - Mon, Wed, Fri
  3. 12:00 PM - Daily
  4. 03:00 PM - Weekends (Sat, Sun)
  5. 08:00 PM - Daily

- [ ] ✅ All 5 appear in list
- [ ] ✅ Sorted by time (08:00, 10:00, 12:00, 15:00, 20:00)
- [ ] ✅ Each has unique ID
- [ ] ✅ Toggle works independently for each
- [ ] ✅ Edit works independently for each
- [ ] ✅ Delete works independently for each

**Firestore Check**:
- [ ] 5 documents in reminders collection

---

### Test 12: Past Time Handling ⏱️
- [ ] Create reminder for time that already passed today
  - Example: If now is 2:00 PM, set reminder for 10:00 AM
- [ ] ✅ Reminder created
- [ ] ✅ Should schedule for **tomorrow** at 10:00 AM

**Expected Logs**:
```
🔔 Scheduled daily reminder: id=..., time=10:00 AM, notifId=...
```

---

### Test 13: App Restart 🔄
- [ ] Create 2-3 reminders
- [ ] Force close app (swipe away)
- [ ] Reopen app
- [ ] ✅ All reminders still visible
- [ ] ✅ Firestore data intact
- [ ] ✅ Notifications still scheduled

---

### Test 14: Device Restart 📱 (Advanced)
**Note**: This tests the boot receiver

- [ ] Create 2-3 reminders with future times
- [ ] Note the notification IDs from logs
- [ ] **Restart device**
- [ ] Wait for device to boot
- [ ] Open app
- [ ] ✅ All reminders still visible
- [ ] ✅ Notifications rescheduled (check pending list)

**Expected Logs** (after boot):
```
🔔 Local notifications initialized successfully
⏰ Reminders stream update: count=X, userId=...
```

---

## 📝 Edge Cases

### Test 15: Validation ✔️
**Empty title**:
- [ ] Create reminder without title
- [ ] ✅ Error snackbar: "Please enter a title"
- [ ] ✅ Sheet doesn't close

**Same time**:
- [ ] Create 2 reminders with same time
- [ ] ✅ Both created successfully
- [ ] ✅ Each has unique ID and notification ID

---

### Test 16: Network Offline 📶
- [ ] Turn off WiFi and mobile data
- [ ] Try to create reminder
- [ ] ✅ Error handling (Firestore error)
- [ ] Turn network back on
- [ ] Retry
- [ ] ✅ Works correctly

---

## 🎯 Final Checks

### Code Quality
- [ ] No console errors in logs
- [ ] No widget rebuild warnings
- [ ] Smooth animations
- [ ] No lag when scrolling reminders list

### Performance
- [ ] App responds quickly to taps
- [ ] Stream updates are instant (< 1 second)
- [ ] No memory leaks (test with multiple operations)

### User Experience
- [ ] All buttons work
- [ ] All text is readable
- [ ] Icons are clear
- [ ] Colors are consistent
- [ ] Snackbars appear correctly
- [ ] Dialogs are clear

---

## 📊 Test Summary

Fill this out after completing all tests:

```
## Test Summary - [Date]

### Pass Rate
- Passed: __ / 16 tests
- Failed: __ / 16 tests

### Critical Issues
- [ ] None
- [ ] List issues here

### Minor Issues
- [ ] None
- [ ] List issues here

### Device Info
- Device: _______
- Android: _______
- App Version: _______

### Overall Status
- [ ] ✅ PASS - Ready for production
- [ ] ⚠️ PARTIAL - Minor fixes needed
- [ ] ❌ FAIL - Major issues found

### Next Steps
- [ ] Fix identified issues
- [ ] Retest failed cases
- [ ] Deploy to production
```

---

## 🎉 Completion

Once all tests pass:
1. ✅ Mark all checkboxes
2. 📝 Document any issues found
3. 🔧 Fix critical issues
4. ✅ Retest
5. 🚀 Ready for production!

---

**Good luck with testing!** 🎊
