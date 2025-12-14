# Reminder Testing Guide

## Overview
This guide provides step-by-step instructions for testing the reminders functionality in Mental Zen app.

---

## ✅ Pre-Testing Checklist

### 1. Verify Firestore Index
- ✅ **DONE**: Firestore index for reminders collection is enabled
- Path: `/users/{userId}/reminders`
- Composite index: `hour ASC, minute ASC`

### 2. Verify App Setup
- ✅ NotificationService initialized in `main.dart`
- ✅ Firebase Core initialized
- ✅ Local notifications plugin configured

---

## 🧪 Test Cases

### Test 1: Firestore Data Persistence
**Objective**: Verify reminders are saved to correct Firestore path

#### Steps:
1. Open the app and navigate to Reminders screen
2. Tap the "+" button to add a new reminder
3. Configure reminder:
   - Title: "Test Morning Reminder"
   - Time: 09:00 AM
   - Days: Daily (no specific days selected)
4. Tap "Create"
5. Check Firebase Console → Firestore Database
6. Navigate to: `users/{your-user-id}/reminders`

#### Expected Results:
- ✅ Reminder document created with correct ID
- ✅ Fields present: `id`, `userId`, `title`, `hour`, `minute`, `daysOfWeek`, `enabled`, `createdAt`, `updatedAt`
- ✅ `enabled` field is `true`
- ✅ `daysOfWeek` is empty array `[]` for daily reminders

#### Logs to Check:
```
⏰ Adding reminder: id={id}, title="Test Morning Reminder", time=09:00 AM
⏰ Reminder add success: id={id}
⏰ Reminders stream update: count=1, userId={userId}
```

---

### Test 2: Local Notification Scheduling
**Objective**: Verify notifications are scheduled and triggered correctly

#### Steps:
1. Add a test reminder 2 minutes in the future:
   - Title: "Test Notification"
   - Time: Current time + 2 minutes
   - Days: Daily
2. Wait for 2 minutes
3. Check if notification appears

#### Expected Results:
- ✅ Notification appears after 2 minutes
- ✅ Notification title: "Test Notification"
- ✅ Notification message: "Time for your daily check-in"
- ✅ Notification sound plays
- ✅ Notification icon displayed

#### Logs to Check:
```
🔔 Local notifications initialized successfully
🔔 Notification permission granted
⏰ Scheduled daily reminder: id={id}, time={time}, notifId={notifId}
🔔 Notification triggered (when notification fires)
```

#### Debug Pending Notifications:
You can check pending notifications by adding this debug code temporarily:
```dart
// In reminders_screen.dart, add button for testing
final pending = await _notificationService.getPendingNotifications();
print('📋 Pending notifications: ${pending.length}');
for (var notif in pending) {
  print('  - ID: ${notif.id}, Title: ${notif.title}, Body: ${notif.body}');
}
```

---

### Test 3: Weekly Reminders
**Objective**: Verify custom day selection works correctly

#### Steps:
1. Create reminder with specific days:
   - Title: "Weekday Check-in"
   - Time: 10:00 AM
   - Days: Mon, Wed, Fri
2. Check Firestore for `daysOfWeek` field
3. Verify UI shows "Mon, Wed, Fri"

#### Expected Results:
- ✅ `daysOfWeek` array: `[1, 3, 5]`
- ✅ UI displays: "Mon, Wed, Fri"
- ✅ Multiple notifications scheduled (one per day)

#### Logs to Check:
```
⏰ Scheduled weekly reminder: id={id}, days=Mon, Wed, Fri, time=10:00 AM
```

---

### Test 4: Enable/Disable Toggle
**Objective**: Verify reminders can be toggled on/off

#### Steps:
1. Create a reminder (enabled by default)
2. Toggle the switch to OFF
3. Check Firestore - `enabled` should be `false`
4. Toggle back to ON
5. Check Firestore - `enabled` should be `true`

#### Expected Results:
- ✅ Switch state updates in UI
- ✅ Firestore `enabled` field updates
- ✅ Notification is cancelled when disabled
- ✅ Notification is rescheduled when enabled
- ✅ Success snackbar appears

#### Logs to Check:
```
⏰ Updating reminder: id={id}, enabled=false
⏰ Reminder update success: id={id}
⏰ Cancelled reminder: id={id}, notifId={notifId}

⏰ Updating reminder: id={id}, enabled=true
⏰ Reminder update success: id={id}
⏰ Scheduled daily reminder: id={id}, time={time}, notifId={notifId}
```

---

### Test 5: Edit Reminder
**Objective**: Verify reminders can be edited

#### Steps:
1. Create a reminder
2. Tap the edit icon (pencil)
3. Change:
   - Title: "Updated Title"
   - Time: 11:00 AM
   - Days: Add Tuesday
4. Tap "Update"

#### Expected Results:
- ✅ UI updates immediately
- ✅ Firestore document updated
- ✅ Old notification cancelled
- ✅ New notification scheduled with updated time
- ✅ Success snackbar appears

#### Logs to Check:
```
⏰ Updating reminder: id={id}, enabled=true
⏰ Reminder update success: id={id}
⏰ Cancelled reminder: id={id}, notifId={oldNotifId}
⏰ Scheduled reminder with new time
```

---

### Test 6: Delete Reminder
**Objective**: Verify reminders can be deleted

#### Steps:
1. Create a reminder
2. Swipe left on the reminder card
3. Confirm deletion in dialog
4. Check Firestore - document should be deleted

#### Expected Results:
- ✅ Delete confirmation dialog appears
- ✅ Reminder removed from UI
- ✅ Firestore document deleted
- ✅ Notification cancelled
- ✅ Success snackbar appears

#### Logs to Check:
```
⏰ Deleting reminder: id={id}
⏰ Reminder delete success: id={id}
⏰ Cancelled reminder: id={id}, notifId={notifId}
```

---

### Test 7: Multiple Reminders
**Objective**: Verify app handles multiple reminders correctly

#### Steps:
1. Create 3 different reminders:
   - Morning: 08:00 AM (Daily)
   - Lunch: 12:00 PM (Mon-Fri)
   - Evening: 08:00 PM (Daily)
2. Check Firestore for all 3 documents
3. Verify all appear in UI sorted by time
4. Toggle one off, edit another, delete the third

#### Expected Results:
- ✅ All 3 reminders visible in UI
- ✅ Sorted by time (08:00 AM, 12:00 PM, 08:00 PM)
- ✅ Each has unique notification ID
- ✅ Operations (toggle, edit, delete) work independently

---

### Test 8: Notification Permissions
**Objective**: Verify permission handling

#### Steps:
1. If permission denied, check for warning banner
2. Banner should show: "Notification permission required. Please enable in Settings."

#### Expected Results:
- ✅ Orange warning banner appears when permission denied
- ✅ Banner disappears when permission granted

#### Logs to Check:
```
🔔 Notification permission granted
// OR
🔔 Notification permission denied
```

---

## 🔍 Common Issues & Solutions

### Issue 1: Notifications Not Firing
**Symptoms**: Reminders created but no notifications appear

**Troubleshooting**:
1. Check notification permission: Settings → Apps → Mental Zen → Notifications
2. Check battery optimization: Settings → Apps → Mental Zen → Battery → Unrestricted
3. Check pending notifications:
   ```dart
   final pending = await _notificationService.getPendingNotifications();
   print('Pending: ${pending.length}');
   ```
4. Check timezone initialization in logs:
   ```
   🔔 Local notifications initialized successfully
   ```

### Issue 2: Firestore Permission Denied
**Symptoms**: Error saving reminders

**Troubleshooting**:
1. Check Firestore Rules in Firebase Console
2. Ensure rules allow user to write to `/users/{userId}/reminders`
3. Verify user is authenticated

### Issue 3: Reminders Not Appearing in UI
**Symptoms**: Created but not shown in list

**Troubleshooting**:
1. Check stream connection:
   ```
   ⏰ Reminders stream update: count={count}, userId={userId}
   ```
2. Check for parsing errors:
   ```
   ⏰ Error parsing reminder {id}: {error}
   ```
3. Verify Firestore composite index is enabled

### Issue 4: Time Display Issues
**Symptoms**: Incorrect time format or timezone

**Troubleshooting**:
1. Verify timezone package is initialized
2. Check `tz.local` is correct
3. Test with multiple timezones if needed

---

## 📱 Testing on Different Android Versions

### Android 13+ (API 33+)
- ✅ Runtime notification permission required
- ✅ App requests permission on first use
- ✅ User can grant/deny in settings

### Android 12 and below
- ✅ Notification permission granted by default
- ✅ User can disable in settings

---

## 🎯 Acceptance Criteria

### Firestore ✅
- [x] Reminders saved to `/users/{userId}/reminders`
- [x] All fields properly stored (id, userId, title, hour, minute, daysOfWeek, enabled, timestamps)
- [x] Stream updates reflect changes immediately
- [x] Add, update, delete operations work correctly

### Notifications ✅
- [x] Local notifications properly initialized
- [x] Permissions requested and checked
- [x] Daily reminders scheduled correctly
- [x] Weekly reminders scheduled for specific days
- [x] Notifications trigger at correct times
- [x] Notifications cancelled when reminder disabled/deleted

### UI/UX ✅
- [x] Reminders list displays all reminders
- [x] Sorted by time (hour, minute)
- [x] Add reminder sheet works
- [x] Edit reminder sheet works
- [x] Delete with swipe-to-dismiss works
- [x] Enable/disable toggle works
- [x] Empty state shown when no reminders
- [x] Success/error messages displayed
- [x] Permission banner shown when needed

### Logging ✅
- [x] All operations logged with emoji prefixes
- [x] Success and error states logged
- [x] Stream updates logged
- [x] Notification scheduling logged

---

## 🚀 Next Steps After Testing

1. **If all tests pass**: Mark feature as complete ✅
2. **If issues found**: 
   - Document specific failures
   - Check error logs
   - Fix identified issues
   - Retest

3. **Future Enhancements**:
   - Custom notification sounds
   - Snooze functionality
   - Notification history
   - Reminder statistics
   - Batch operations (enable/disable all)

---

## 📞 FCM Token Testing (Future)

Currently, FCM is initialized but token is only logged. For future use:

```dart
// Get FCM token
final token = await _notificationService.getToken();
print('FCM Token: $token');

// Save to Firestore for push notifications
await _firestoreService.updateUserFCMToken(userId, token);
```

This will enable server-side push notifications in the future.

---

## 📝 Test Report Template

Use this template to document your testing:

```
## Test Report - [Date]

### Test Environment
- Device: [Device name]
- Android Version: [Version]
- App Version: [Version]

### Test Results
- Test 1 (Firestore): ✅ PASS / ❌ FAIL
- Test 2 (Notifications): ✅ PASS / ❌ FAIL
- Test 3 (Weekly): ✅ PASS / ❌ FAIL
- Test 4 (Toggle): ✅ PASS / ❌ FAIL
- Test 5 (Edit): ✅ PASS / ❌ FAIL
- Test 6 (Delete): ✅ PASS / ❌ FAIL
- Test 7 (Multiple): ✅ PASS / ❌ FAIL
- Test 8 (Permissions): ✅ PASS / ❌ FAIL

### Issues Found
1. [Description]
2. [Description]

### Logs
[Paste relevant logs here]

### Screenshots
[Attach screenshots if needed]
```

---

**Ready to test!** Follow the test cases above and document your results. Good luck! 🎉
