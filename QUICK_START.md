# Job Tracker Mobile App - Quick Start Guide

## 🚀 Installation

### 1. Install the APK
```bash
# Option 1: USB Installation (requires adb)
adb install /home/agh0ri/job_tracker_mobile/build/app/outputs/flutter-apk/app-debug.apk

# Option 2: Manual Installation
# - Copy app-debug.apk to your phone
# - Open file manager and tap on the APK
# - Follow installation prompts
# - Enable "Install from Unknown Sources" if prompted
```

### 2. Start the Flask Backend
```bash
cd /home/agh0ri/job-tracker-app
python3 app.py
# Backend should be running at http://192.168.88.253:5000
```

### 3. Launch the App
- Open "Job Tracker" app on your phone
- The dashboard will load automatically

---

## 📱 Using the App

### Bottom Navigation Bar

The app has three main sections accessible via the bottom navigation bar:

1. **📊 Dashboard** - Overview and statistics
2. **💼 Applications** - Browse and manage job applications
3. **🔔 Notifications** - View and manage notifications (shows badge with count)

---

## 📊 Dashboard Screen

**What you'll see:**
- Total applications count
- Status breakdown (color-coded)
- Platform breakdown (LinkedIn, Indeed, etc.)
- Notification statistics (Upcoming/Expired/Removed)
- Recent applications (last 5)
- Monthly trends chart

**Actions:**
- **Tap on recent application** → View full details
- **Pull down** → Refresh data
- **Tap refresh icon** → Reload statistics

---

## 💼 Applications Screen

### Viewing Applications

**List View Shows:**
- Company name and logo
- Position title
- Current status (color-coded)
- Notification count (if any)
- Overdue indicator (red exclamation mark)

**Actions:**
- **Tap on application** → View full details
- **Pull down** → Refresh list
- **Tap filter icon** → Filter by status
- **Tap theme icon** → Switch dark/light mode
- **Tap FAB (+)** → Create new application

### Creating New Application

1. Tap the **+ (FAB)** button
2. Fill in the form:
   - **Company Name** (required)
   - **Position** (required)
   - Application Type (dropdown)
   - Status (dropdown)
   - Application Date (tap to select)
   - Optional fields: Salary, Roles, Skills, etc.
3. Tap **Save** icon or **Create Application** button
4. Success message appears, returns to list

### Viewing Application Details

**Tap on any application card to see:**
- Company and position
- Current status with color indicator
- Notification badges
- All application information organized in sections:
  - Basic Information
  - Contact Information
  - Job Details
  - Job Description
  - Communication
  - Submission Details
  - CV/Resume

**Actions:**
- **Edit icon** → Edit application
- **Delete icon** → Delete (with confirmation)
- **Refresh icon** → Reload data
- **Update Status button** → Change status

### Editing Application

1. Tap **Edit icon** on detail screen
2. Modify any fields
3. Tap **Save** or **Update Application**
4. Changes are saved and reflected immediately

### Deleting Application

1. Tap **Delete icon** on detail screen
2. Confirm deletion in dialog
3. Application is removed from list

### Updating Status

1. Tap **Update Status** button on detail screen
2. Select new status from dialog
3. Status updates with workflow validation
4. Detail screen refreshes automatically

---

## 🔔 Notifications Screen

### Three Tabs

1. **Upcoming** - Future notifications (default)
2. **Expired** - Overdue notifications (red badge)
3. **Removed** - Dismissed/completed notifications

### Filtering (Upcoming Tab)

1. Tap **Filter icon** (top right)
2. Select time range:
   - All Upcoming
   - Next 3 Days
   - Next 5 Days
   - Next 7 Days
3. List updates automatically
4. Badge shows active filter

### Notification Card

**Information Shown:**
- Company name
- Notification message
- Scheduled date (with relative time)
- Days until/overdue
- Position (if available)
- Priority badge (Urgent, High, Medium, Low)
- Type badge

**Actions (for pending notifications):**

1. **Done** - Mark as completed
   - Tap **Done** button
   - Notification removed from list
   - Moved to Removed tab

2. **Snooze** - Postpone notification
   - Tap **Snooze** button
   - Select duration: 3, 7, or 14 days
   - Notification rescheduled
   - Disappears from current view

3. **Dismiss** - Remove notification
   - Tap **Dismiss** button
   - Optionally enter reason
   - Tap **Dismiss** to confirm
   - Moved to Removed tab

**Viewing Details:**
- Tap on notification card
- Dialog shows full information
- Tap **Close** to return

---

## 🎨 Theme Switching

**Dark/Light Mode Toggle:**
1. Go to Applications screen
2. Tap **sun/moon icon** (top right)
3. Theme switches immediately
4. Preference is saved

**Themes apply to:**
- All screens
- Status colors
- Cards and buttons
- Navigation bar

---

## 🔄 Pull-to-Refresh

**All screens support pull-to-refresh:**
1. Swipe down from top of screen
2. Release to refresh
3. Loading indicator appears
4. Data updates automatically

**Works on:**
- Dashboard
- Applications list
- All notification tabs
- Application detail screen

---

## 💡 Tips & Tricks

### Efficient Navigation
- Use bottom nav for quick screen switching
- Back button always returns to previous screen
- App preserves state when switching tabs

### Managing Notifications
- Check badge on Notifications tab for count
- Overdue notifications appear in Expired tab
- Use day filter to focus on immediate tasks
- Snooze feature helps with time management

### Application Management
- Filter by status to track progress
- Update status directly from detail screen
- Use form validation to ensure data quality
- Edit anytime to keep information current

### Dashboard Insights
- Check monthly trends to see application patterns
- Review status breakdown for overview
- Tap recent applications for quick access
- Notification stats show what needs attention

---

## ⚠️ Troubleshooting

### "Cannot connect to backend"

**Check:**
1. Flask backend is running:
   ```bash
   ps aux | grep "python.*app.py"
   ```

2. Backend is accessible:
   ```bash
   curl http://192.168.88.253:5000/api/config/statuses
   ```

3. Firewall allows port 5000:
   ```bash
   sudo ufw allow 5000
   ```

4. Your computer's IP address hasn't changed
   - If changed, update `lib/services/api_service.dart` line 10
   - Rebuild APK: `flutter build apk --debug`

### "App shows empty list"

1. Check backend has data:
   ```bash
   sqlite3 /home/agh0ri/job-tracker-app/job_tracker.db "SELECT COUNT(*) FROM applications;"
   ```

2. Test API directly:
   ```bash
   curl http://192.168.88.253:5000/api/applications
   ```

3. Pull down to refresh in app

### "App crashes on startup"

1. Clear app data:
   - Settings → Apps → Job Tracker → Storage → Clear Data

2. Reinstall APK:
   ```bash
   adb uninstall com.example.job_tracker_mobile
   adb install app-debug.apk
   ```

3. Check backend is running

4. View logs:
   ```bash
   adb logcat | grep flutter
   ```

---

## 🔐 Security Notes

**This is a development build:**
- ⚠️ HTTP (not HTTPS) - local network only
- ⚠️ No authentication - single user
- ⚠️ Debug APK - not for production

**For production use:**
1. Implement authentication
2. Use HTTPS
3. Sign APK for release
4. Add rate limiting
5. Enable input validation

---

## 📖 Screen Navigation Flow

```
App Launch
    ↓
Home Screen (Dashboard)
    ↓
┌─────────────┬──────────────┬───────────────┐
│  Dashboard  │ Applications │ Notifications │
└─────────────┴──────────────┴───────────────┘
       │             │               │
       │             ↓               │
       │      Application Card       │
       │             │               │
       │             ↓               │
       │   Application Detail        │
       │      ↙        ↘             │
       │   Edit      Delete          │
       │     │                       │
       │     ↓                       │
       │  Form Screen                │
       │                             │
       └─────────────────────────────┘
```

---

## 🎯 Key Features Summary

### ✅ What You Can Do

**Applications:**
- View all applications in a beautiful list
- Filter by status (10 statuses)
- See full details for each application
- Create new applications with complete form
- Edit existing applications
- Delete applications (with confirmation)
- Update status with one tap
- See notification badges

**Notifications:**
- View upcoming notifications
- Check overdue notifications
- Review removed notifications
- Filter by time range (3, 5, 7 days)
- Snooze for later (3, 7, 14 days)
- Mark as done
- Dismiss with reason
- See priority indicators

**Dashboard:**
- View total applications
- Check status breakdown
- See platform distribution
- Review notification statistics
- Access recent applications
- Analyze monthly trends

**General:**
- Switch between dark/light themes
- Pull-to-refresh on all screens
- Bottom navigation with badges
- Smooth animations
- Error handling
- Loading states

---

## 📞 Support

**Need help?**
1. Check this Quick Start Guide
2. Read COMPLETION_SUMMARY.md for details
3. Review API_REFERENCE.md for backend info
4. Check backend logs: `tail -f /path/to/flask.log`
5. Check app logs: `adb logcat | grep flutter`

---

## 🎉 Enjoy Your Mobile Job Tracker!

The app is fully functional and ready to help you manage your job search on the go. All features from the web app are now available on your mobile device!

**Happy job hunting! 🚀**

---

**Last Updated:** October 18, 2025
**Version:** 1.0.0 (Complete)
