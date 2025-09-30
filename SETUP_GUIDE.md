# PersonalCashBook - Complete Setup Guide

## Prerequisites Checklist

Before you begin, ensure you have:

- [ ] macOS 13.0 or later
- [ ] Xcode 15.0 or later installed
- [ ] Apple Developer account (free or paid)
- [ ] Google account for Firebase
- [ ] Internet connection
- [ ] At least 2GB free disk space

---

## Part 1: Development Environment Setup

### Step 1: Install Xcode

1. Open App Store on your Mac
2. Search for "Xcode"
3. Click "Get" or "Install"
4. Wait for installation to complete (this may take 30-60 minutes)
5. Open Xcode and agree to license agreement
6. Install additional components when prompted

**Verify Installation:**
```bash
xcode-select --version
# Should output: xcode-select version 2384 or higher
```

---

### Step 2: Install Command Line Tools

```bash
xcode-select --install
```

Click "Install" in the dialog that appears.

---

### Step 3: Download the Project

#### Option A: From Git Repository
```bash
# Navigate to your projects folder
cd ~/Desktop/Projects

# Clone the repository
git clone <repository-url>
cd PersonalCashBook
```

#### Option B: From ZIP file
1. Download and extract the ZIP file
2. Move the folder to your preferred location
3. Open Terminal and navigate to the folder:
```bash
cd /path/to/PersonalCashBook
```

---

## Part 2: Firebase Setup (Critical)

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or "Create a project"
3. Enter project name: `PersonalCashBook` (or your preferred name)
4. Click "Continue"
5. **Disable** Google Analytics (optional, recommended for development)
6. Click "Create project"
7. Wait for project creation (1-2 minutes)
8. Click "Continue" when ready

---

### Step 2: Register iOS App

1. In Firebase Console, click the iOS icon (⟨/⟩)
2. **Enter iOS bundle ID:**
   - Default: `com.yourcompany.PersonalCashBook`
   - **Important:** Remember this - you'll need it in Xcode
3. **App nickname:** `PersonalCashBook` (optional)
4. **App Store ID:** Leave blank
5. Click "Register app"

---

### Step 3: Download Configuration File

1. Click "Download GoogleService-Info.plist"
2. Save the file to your Downloads folder
3. **Do NOT click "Next" yet**

---

### Step 4: Add Configuration to Xcode

1. Open Xcode
2. Open `PersonalCashBook.xcodeproj`
3. In Project Navigator (left sidebar), right-click on "PersonalCashBook" folder (blue icon)
4. Select "Add Files to PersonalCashBook..."
5. Navigate to Downloads folder
6. Select `GoogleService-Info.plist`
7. **IMPORTANT:** Check "Copy items if needed"
8. **IMPORTANT:** Ensure "PersonalCashBook" target is checked
9. Click "Add"

**Verify:**
- The file should appear in Project Navigator under PersonalCashBook folder
- Click on it to ensure it's in the project

---

### Step 5: Enable Firebase Services

#### A. Authentication Setup

1. In Firebase Console, click "Authentication" in left menu
2. Click "Get started"
3. Click "Sign-in method" tab

**Enable Email/Password:**
1. Click "Email/Password"
2. Toggle "Enable"
3. Click "Save"

**Enable Apple Sign-In:**
1. Click "Apple"
2. Toggle "Enable"
3. You'll need:
   - **Apple Developer Team ID:** Find it at [developer.apple.com/account](https://developer.apple.com/account) under Membership
   - Enter it in the field
4. Click "Save"

---

#### B. Firestore Database Setup

1. In Firebase Console, click "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select your preferred location (choose closest to you)
5. Click "Enable"
6. Wait for database creation (1-2 minutes)

**Set Up Security Rules:**
1. Click "Rules" tab
2. Replace the content with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Transactions collection
    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null &&
        request.resource.data.userId == request.auth.uid;
    }

    // Budgets collection
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null &&
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

3. Click "Publish"

---

#### C. Storage Setup

1. In Firebase Console, click "Storage"
2. Click "Get started"
3. Choose "Start in test mode"
4. Click "Next"
5. Choose same location as Firestore
6. Click "Done"

**Set Up Storage Rules:**
1. Click "Rules" tab
2. Replace the content with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/receipts/{receiptId} {
      // User can only access their own receipts
      allow read, write: if request.auth != null && request.auth.uid == userId;

      // Limit file size to 5MB
      allow write: if request.resource.size < 5 * 1024 * 1024;

      // Only allow image files
      allow write: if request.resource.contentType.matches('image/.*');
    }
  }
}
```

3. Click "Publish"

---

### Step 6: Create Firestore Indexes (Optional - for Performance)

1. In Firestore Database, click "Indexes" tab
2. Click "Add index"

**Index 1: Transactions by User and Date**
- Collection ID: `transactions`
- Fields:
  - `userId` (Ascending)
  - `date` (Descending)
- Query scope: Collection
- Click "Create"

**Index 2: Budgets by User and Start Date**
- Collection ID: `budgets`
- Fields:
  - `userId` (Ascending)
  - `startDate` (Descending)
- Query scope: Collection
- Click "Create"

---

## Part 3: Xcode Project Configuration

### Step 1: Open Project

```bash
cd /path/to/PersonalCashBook
open PersonalCashBook.xcodeproj
```

Wait for Xcode to open and resolve packages (1-2 minutes).

---

### Step 2: Configure Bundle Identifier

1. In Project Navigator, click on "PersonalCashBook" (blue icon at top)
2. Select "PersonalCashBook" target (under TARGETS)
3. Go to "Signing & Capabilities" tab
4. In "Bundle Identifier" field, enter the SAME bundle ID you used in Firebase
   - Example: `com.yourcompany.PersonalCashBook`

---

### Step 3: Configure Signing

1. Still in "Signing & Capabilities" tab
2. Check "Automatically manage signing"
3. Select your "Team" from dropdown
   - If you don't see your team:
     - Go to Xcode → Settings → Accounts
     - Click "+" and add your Apple ID
     - Select your account and click "Download Manual Profiles"
     - Return to project settings

---

### Step 4: Add Sign in with Apple Capability

1. Still in "Signing & Capabilities" tab
2. Click "+ Capability" button
3. Search for "Sign in with Apple"
4. Double-click to add it
5. Verify it appears in the capabilities list

---

### Step 5: Verify Package Dependencies

1. In Project Navigator, you should see "Package Dependencies" section
2. Expand it to see:
   - Firebase (firebase-ios-sdk)
3. If packages are missing:
   - File → Add Package Dependencies
   - Enter: `https://github.com/firebase/firebase-ios-sdk`
   - Version: 12.3.0 or later
   - Add these products:
     - FirebaseAuth
     - FirebaseFirestore
     - FirebaseStorage

---

## Part 4: Apple Developer Portal Setup (For Apple Sign-In)

### Step 1: Configure App ID

1. Go to [developer.apple.com](https://developer.apple.com)
2. Click "Account" → "Certificates, Identifiers & Profiles"
3. Click "Identifiers"
4. Click "+" to create new identifier (or find existing)
5. Select "App IDs" → Continue
6. Select "App" → Continue
7. Enter:
   - **Description:** PersonalCashBook
   - **Bundle ID:** Explicit - enter your bundle ID
8. Scroll to "Sign in with Apple"
9. Check the box to enable it
10. Click "Continue" → "Register"

---

### Step 2: Create Provisioning Profile

1. Still in Developer Portal
2. Go to "Profiles"
3. Click "+"
4. Select "iOS App Development" → Continue
5. Select your App ID → Continue
6. Select your development certificate → Continue
7. Select your test devices (if any) → Continue
8. Enter profile name: "PersonalCashBook Development"
9. Click "Generate"
10. Download and double-click to install

---

## Part 5: First Build and Run

### Step 1: Select Simulator

1. In Xcode toolbar (top), click on device selector
2. Choose "iPhone 17" or "iPhone 17 Pro"
3. If simulators not available:
   - Xcode → Settings → Platforms
   - Click "Get" next to iOS
   - Wait for download

---

### Step 2: Build the Project

```bash
# Option A: In Xcode
Press Cmd + B

# Option B: From Terminal
cd /path/to/PersonalCashBook
xcodebuild -scheme PersonalCashBook -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17' build
```

**Expected Build Time:** 2-5 minutes for first build

**Common Build Errors and Fixes:**

1. **"No such module 'FirebaseAuth'"**
   - File → Packages → Reset Package Caches
   - Clean Build Folder: Cmd + Shift + K
   - Rebuild: Cmd + B

2. **"Signing certificate not found"**
   - Check Signing & Capabilities tab
   - Ensure team is selected
   - Try toggling "Automatically manage signing" off and on

3. **"GoogleService-Info.plist not found"**
   - Verify file is in Project Navigator
   - Check target membership (click file → File Inspector → Target Membership)

---

### Step 3: Run the App

Press Cmd + R or click the Play button

**First Launch:**
1. Simulator will boot (30-60 seconds)
2. App will install and launch
3. You should see the Login screen

---

## Part 6: Test the App

### Test 1: Create Account

1. On Login screen, tap "Create Account"
2. Enter:
   - Display Name: Test User
   - Email: test@example.com
   - Password: password123
3. Tap "Sign Up"
4. You should be redirected to Dashboard

**Verify in Firebase:**
1. Go to Firebase Console → Authentication
2. You should see the new user

---

### Test 2: Add Transaction

1. On Dashboard, tap "+" button (top right)
2. Fill form:
   - Amount: 50
   - Type: Expense
   - Category: Food & Dining
   - Payment Mode: Cash
   - Note: Test transaction
3. Tap "Save"
4. Transaction should appear in Dashboard

**Verify in Firebase:**
1. Go to Firebase Console → Firestore Database
2. Navigate to transactions collection
3. You should see the new transaction

---

### Test 3: Create Budget

1. Tap "Budgets" tab
2. Tap "+" button
3. Fill form:
   - Category: Food & Dining
   - Amount: 500
   - Period: Monthly
   - Alert: 80%
4. Tap "Save"
5. Budget should appear with progress

---

### Test 4: View Reports

1. Tap "Reports" tab
2. You should see:
   - Financial summary
   - Category breakdown
   - Payment methods
3. Tap "Export" to test PDF generation

---

## Part 7: Testing on Physical Device

### Step 1: Connect Device

1. Connect iPhone/iPad via USB
2. Trust computer on device
3. In Xcode, device selector should show your device
4. Select your device

---

### Step 2: Register Device

1. Device will appear in Xcode automatically
2. If asked, register device in Developer Portal:
   - Go to developer.apple.com → Devices
   - Add new device with UDID

---

### Step 3: Update Provisioning

1. In Xcode: Signing & Capabilities
2. Click "Download Manual Profiles"
3. Wait for profile update

---

### Step 4: Build and Run

Press Cmd + R

**On Device:**
1. If "Untrusted Developer" error:
   - Settings → General → VPN & Device Management
   - Tap your developer account
   - Tap "Trust"
2. Relaunch app

---

## Part 8: Troubleshooting

### Issue: Build Fails with Package Errors

**Solution:**
```bash
# In Terminal
cd /path/to/PersonalCashBook
rm -rf .build
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# In Xcode
File → Packages → Reset Package Caches
File → Packages → Update to Latest Package Versions
```

---

### Issue: Firebase Not Initializing

**Checklist:**
- [ ] GoogleService-Info.plist is in project
- [ ] Bundle ID matches Firebase configuration
- [ ] Firebase is initialized in PersonalCashBookApp.swift
- [ ] Check console for error messages

**Fix:**
1. Delete app from simulator/device
2. Clean build folder (Cmd + Shift + K)
3. Rebuild and run

---

### Issue: Authentication Fails

**Checklist:**
- [ ] Email/Password enabled in Firebase Console
- [ ] Internet connection working
- [ ] Firestore rules configured correctly

**Debug:**
```swift
// Add to signIn method in AuthViewModel
print("Attempting sign in with: \(email)")
do {
    let result = try await authService.signIn(email: email, password: password)
    print("Sign in successful: \(result.user.uid)")
} catch {
    print("Sign in error: \(error.localizedDescription)")
}
```

---

### Issue: Data Not Syncing

**Solutions:**
1. Check internet connection
2. Verify Firestore security rules
3. Check console for permission errors
4. Ensure user is authenticated

**Test Firestore Connection:**
```swift
// Add to DashboardViewModel
func testFirestore() {
    let db = Firestore.firestore()
    db.collection("test").addDocument(data: ["test": "value"]) { error in
        if let error = error {
            print("Firestore error: \(error)")
        } else {
            print("Firestore working!")
        }
    }
}
```

---

### Issue: Apple Sign-In Not Working

**Checklist:**
- [ ] Capability added in Xcode
- [ ] App ID configured in Developer Portal
- [ ] Bundle ID matches everywhere
- [ ] Running on device (doesn't work well in simulator)

---

## Part 9: Production Deployment

### Step 1: Update Firebase Rules

Change Firestore rules from test mode to production:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /transactions/{transactionId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
    // Similar for other collections
  }
}
```

---

### Step 2: Create App Store Build

1. In Xcode: Product → Archive
2. Wait for archive to complete
3. Window → Organizer
4. Select latest archive
5. Click "Distribute App"
6. Follow App Store Connect workflow

---

## Part 10: Maintenance

### Daily Development

```bash
# Pull latest changes
git pull origin main

# Open project
open PersonalCashBook.xcodeproj

# Clean build if needed
# Cmd + Shift + K
```

---

### Update Dependencies

```bash
# In Xcode
File → Packages → Update to Latest Package Versions
```

---

### Backup Configuration

**Important files to backup:**
- `GoogleService-Info.plist` (keep secure, don't commit to public repos)
- `PersonalCashBook.xcodeproj`
- Provisioning profiles

---

## Useful Commands Reference

```bash
# Build from command line
xcodebuild -scheme PersonalCashBook \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build

# Run tests
xcodebuild test -scheme PersonalCashBook \
  -destination 'platform=iOS Simulator,name=iPhone 17'

# Clean
xcodebuild clean

# List available simulators
xcrun simctl list devices

# Open simulator
open -a Simulator
```

---

## Support Resources

- **Firebase Documentation:** https://firebase.google.com/docs/ios/setup
- **SwiftUI Documentation:** https://developer.apple.com/documentation/swiftui
- **Xcode Help:** https://developer.apple.com/documentation/xcode
- **Project Repository:** [Your repo URL]
- **Issue Tracker:** [Your issues URL]

---

## Checklist Summary

Before you start coding:

- [ ] Xcode installed and updated
- [ ] Firebase project created
- [ ] iOS app registered in Firebase
- [ ] GoogleService-Info.plist added to Xcode
- [ ] Authentication enabled (Email + Apple)
- [ ] Firestore database created with rules
- [ ] Storage configured with rules
- [ ] Bundle identifier configured
- [ ] Signing configured with team
- [ ] Sign in with Apple capability added
- [ ] App ID configured in Developer Portal
- [ ] Packages resolved successfully
- [ ] App builds without errors
- [ ] App runs in simulator
- [ ] Test user created successfully
- [ ] Test transaction saved to Firestore

---

**Congratulations!** You're ready to develop PersonalCashBook! 🎉

**Next Steps:**
- Read DOCUMENTATION.md for architecture details
- Review API_REFERENCE.md for API usage
- Start customizing features
- Write tests for your changes

**Need Help?**
- Check troubleshooting section
- Review Firebase Console for errors
- Check Xcode console for logs
- Create an issue on GitHub

---

**Last Updated:** October 2025
**Version:** 1.0.0
