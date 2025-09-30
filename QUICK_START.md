# PersonalCashBook - Quick Start Guide

Get PersonalCashBook running in **under 15 minutes**!

---

## 🚀 Prerequisites (2 minutes)

- ✅ macOS 13.0+
- ✅ Xcode 15.0+ installed
- ✅ Google account
- ✅ Apple Developer account

---

## ⚡ Step 1: Firebase Setup (5 minutes)

### 1.1 Create Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com/)
2. Click **"Add project"**
3. Name it **"PersonalCashBook"**
4. Disable Analytics → **Create project**

### 1.2 Add iOS App
1. Click **iOS icon** (⟨/⟩)
2. Bundle ID: `com.yourname.PersonalCashBook`
3. Click **"Register app"**
4. **Download** `GoogleService-Info.plist`

### 1.3 Enable Services
**Authentication:**
- Click **Authentication** → **Get started**
- Enable **Email/Password**
- Enable **Apple** (add your Team ID from developer.apple.com)

**Firestore:**
- Click **Firestore Database** → **Create database**
- Start in **test mode**
- Choose location → **Enable**

**Storage:**
- Click **Storage** → **Get started**
- Start in **test mode** → **Done**

---

## 📱 Step 2: Xcode Setup (5 minutes)

### 2.1 Open Project
```bash
cd /path/to/PersonalCashBook
open PersonalCashBook.xcodeproj
```

### 2.2 Add Firebase Config
1. Drag `GoogleService-Info.plist` into Xcode project
2. ✅ Check **"Copy items if needed"**
3. ✅ Check **"PersonalCashBook" target**
4. Click **Add**

### 2.3 Configure Signing
1. Select project → **PersonalCashBook target**
2. Go to **Signing & Capabilities**
3. Bundle Identifier: `com.yourname.PersonalCashBook` (SAME as Firebase!)
4. Select your **Team**
5. Click **+ Capability** → Add **"Sign in with Apple"**

---

## 🎯 Step 3: Build & Run (3 minutes)

### 3.1 Build
Press **Cmd + B** or click ▶️ Build

Wait 2-3 minutes for first build...

### 3.2 Run
1. Select **iPhone 17** simulator
2. Press **Cmd + R** or click ▶️ Run

---

## ✅ Step 4: Test (2 minutes)

### Create Test Account
1. App launches → **Sign Up**
2. Enter:
   - Name: Test User
   - Email: test@example.com
   - Password: test123
3. Tap **Sign Up**

### Add Transaction
1. Dashboard → Tap **+** button
2. Amount: **50**
3. Category: **Food & Dining**
4. Tap **Save**

### Create Budget
1. Tap **Budgets** tab → **+**
2. Category: **Food & Dining**
3. Amount: **500**
4. Tap **Save**

---

## 🎉 Success!

You should now see:
- ✅ Dashboard with balance and transaction
- ✅ Transaction in Transactions tab
- ✅ Budget in Budgets tab
- ✅ Data synced to Firebase

---

## 🐛 Quick Fixes

### Build Fails?
```bash
# Clean and rebuild
Cmd + Shift + K
Cmd + B
```

### "No such module 'FirebaseAuth'"?
1. File → Packages → **Reset Package Caches**
2. Clean build → Rebuild

### App Crashes?
1. Check `GoogleService-Info.plist` is in project
2. Verify Bundle ID matches Firebase
3. Check Xcode console for errors

### Authentication Fails?
1. Verify Email/Password enabled in Firebase Console
2. Check internet connection
3. Look for errors in Xcode console

---

## 📚 Next Steps

Now that it's running:

1. **Read Documentation**
   - `README.md` - Project overview
   - `DOCUMENTATION.md` - Architecture details
   - `API_REFERENCE.md` - API usage
   - `SETUP_GUIDE.md` - Detailed setup

2. **Explore Features**
   - Add more transactions
   - Set up budgets with alerts
   - View reports and analytics
   - Export PDF reports

3. **Customize**
   - Modify categories in `Models/Category.swift`
   - Change color scheme
   - Add new features

4. **Test on Device**
   - Connect iPhone via USB
   - Select device in Xcode
   - Build and run

---

## 🔥 Firebase Quick Reference

### View Data
- **Authentication**: Users list
- **Firestore Database**: Collections → transactions, budgets
- **Storage**: Receipt images

### Update Rules (Production)

**Firestore Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 💡 Pro Tips

1. **Keep Console Open**
   - View → Debug Area → Show Debug Area
   - Monitor logs in real-time

2. **Use Breakpoints**
   - Click line numbers to add breakpoints
   - Debug issues step-by-step

3. **Cmd + Shortcuts**
   - `Cmd + B` - Build
   - `Cmd + R` - Run
   - `Cmd + .` - Stop
   - `Cmd + Shift + K` - Clean
   - `Cmd + /` - Comment code

4. **Simulator Tips**
   - `Cmd + Shift + H` - Home
   - `Cmd + K` - Toggle keyboard
   - Hardware → Shake Gesture

---

## 📞 Need Help?

1. **Check Troubleshooting**
   - See SETUP_GUIDE.md Part 8

2. **Common Issues**
   - Bundle ID mismatch → Update in Xcode AND Firebase
   - Signing error → Select Team in Xcode
   - Package error → Reset Package Caches

3. **Resources**
   - Firebase Docs: firebase.google.com/docs
   - SwiftUI Docs: developer.apple.com/swiftui
   - Project Docs: Read DOCUMENTATION.md

---

## ⏱️ Time Breakdown

- Firebase Setup: **5 min**
- Xcode Configuration: **5 min**
- Build & Run: **3 min**
- Testing: **2 min**
- **Total: ~15 minutes**

---

## 🎯 Checklist

Before reporting issues, verify:

- [ ] GoogleService-Info.plist is in Xcode project
- [ ] Bundle ID matches in Xcode AND Firebase
- [ ] Team selected in Signing & Capabilities
- [ ] Email/Password enabled in Firebase Auth
- [ ] Firestore database created
- [ ] Storage enabled
- [ ] Internet connection working
- [ ] Latest Xcode version installed
- [ ] Packages resolved successfully

---

**🎊 Congratulations!** You're ready to use PersonalCashBook!

Start tracking your finances with a beautiful, native iOS experience.

---

**Quick Links:**
- [Firebase Console](https://console.firebase.google.com)
- [Apple Developer](https://developer.apple.com)
- [Xcode Downloads](https://developer.apple.com/xcode)

**Last Updated:** October 2025
