# 🔥 FIREBASE CONSOLE SETUP GUIDE
## Step-by-Step Configuration for Eureka Square

**Time Required**: 10-15 minutes  
**Firebase Project**: eureka-square  
**URL**: https://console.firebase.google.com/project/eureka-square

---

## 📋 STEP 1: ENABLE AUTHENTICATION (5 minutes)

### **1.1 Navigate to Authentication**
```
1. Go to: https://console.firebase.google.com/project/eureka-square
2. Log in with your Google account
3. Click "Authentication" in the left sidebar
4. Click "Get started" if this is your first time
```

### **1.2 Enable Email/Password Authentication**
```
1. Click "Sign-in method" tab
2. Find "Email/Password" in the "Native providers" section
3. Click on "Email/Password"
4. Toggle "Enable" to ON
5. Click "Save"

✅ Expected result: Email/Password shows as "Enabled"
```

### **1.3 Enable Phone Authentication**
```
1. Still in "Sign-in method" tab
2. Find "Phone" in the "Native providers" section
3. Click on "Phone"
4. Toggle "Enable" to ON
5. Click "Save"

⚠️ Note: For production, you'll need to:
   - Add authorized domains
   - Configure reCAPTCHA
   - For testing, default settings work fine

✅ Expected result: Phone shows as "Enabled"
```

### **1.4 (Optional) Enable Google Sign-In**
```
1. Find "Google" in the providers list
2. Click on "Google"
3. Toggle "Enable" to ON
4. Enter your support email
5. Click "Save"

Note: We disabled this in code pending API updates
```

---

## 📋 STEP 2: CREATE FIRESTORE DATABASE (3 minutes)

### **2.1 Navigate to Firestore**
```
1. Click "Firestore Database" in the left sidebar
2. Click "Create database"
```

### **2.2 Choose Security Rules**
```
Select: "Start in production mode"
(We'll update rules later for development)

Click "Next"
```

### **2.3 Select Region**
```
Choose: "us-central1" (Iowa)
or: Your preferred region closer to your users

Click "Enable"

⏳ Wait ~30 seconds for database creation
✅ Expected result: "Cloud Firestore" dashboard appears
```

### **2.4 Update Security Rules (Important!)**
```
1. Click "Rules" tab
2. Replace the rules with:

rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow authenticated users to read public data
    match /{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}

3. Click "Publish"

✅ Expected result: "Your rules have been published"
```

---

## 📋 STEP 3: CREATE STORAGE BUCKET (2 minutes)

### **3.1 Navigate to Storage**
```
1. Click "Storage" in the left sidebar
2. Click "Get started"
```

### **3.2 Choose Security Rules**
```
Select: "Start in production mode"
Click "Next"
```

### **3.3 Select Region**
```
Choose: Same region as Firestore (us-central1)
Click "Done"

⏳ Wait ~10 seconds
✅ Expected result: "Files" tab appears
```

### **3.4 Update Security Rules (Important!)**
```
1. Click "Rules" tab
2. Replace the rules with:

rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // User files
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Public files (if needed)
    match /public/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}

3. Click "Publish"

✅ Expected result: "Your rules have been published"
```

---

## 📋 STEP 4: VERIFY CRASHLYTICS (1 minute)

### **4.1 Check Crashlytics**
```
1. Click "Crashlytics" in the left sidebar
2. You should see: "Waiting for data..."

This is normal! Crashlytics will show data after the app runs for a while.

✅ Expected result: Dashboard waiting for crash data
```

---

## 📋 STEP 5: TEST AUTHENTICATION (10 minutes)

Now that Firebase is configured, let's test the authentication!

### **5.1 Test Email/Password Sign Up**

**In your running app (iOS or Android):**

```
1. You should see the Login screen
2. Look for a "Sign Up" or "Create Account" button
3. Enter test credentials:
   Email: test@example.com
   Password: Test123456!
   
4. Click "Sign Up"

✅ Expected: Account created successfully
✅ Check Firebase Console → Authentication → Users
   You should see: test@example.com in the list
```

### **5.2 Test Email/Password Sign In**

```
1. Sign out if signed in
2. Enter the same credentials:
   Email: test@example.com
   Password: Test123456!
   
3. Click "Sign In"

✅ Expected: Successfully signed in
✅ User should be logged into the app
```

### **5.3 Test Phone OTP**

```
1. Look for "Sign in with Phone" button
2. Click it
3. Enter a test phone number:
   +1 650-555-1234 (for testing)
   
Note: For actual SMS testing, you need:
- A real phone number
- Phone to receive SMS

For now, you can:
- Add test phone numbers in Authentication → Sign-in method → Phone → Test phone numbers
- Example: +16505551234 → verification code: 123456

✅ Expected: OTP screen appears
✅ Can enter verification code
```

---

## 📋 STEP 6: TEST FIRESTORE (5 minutes)

### **6.1 Create Test Document**

Let's write a quick test in the Flutter app. I'll create a test file for you to run.

---

## 📋 STEP 7: TEST STORAGE (5 minutes)

### **7.1 Upload Test File**

Will create a test for file upload.

---

## ✅ VERIFICATION CHECKLIST

After completing all steps, verify:

```
Firebase Console Checks:
[ ] Authentication → Email/Password: Enabled
[ ] Authentication → Phone: Enabled
[ ] Firestore Database: Created in production mode
[ ] Firestore Rules: Updated
[ ] Storage: Bucket created
[ ] Storage Rules: Updated
[ ] Crashlytics: Waiting for data

App Testing:
[ ] App running on Android ✅
[ ] App running on iOS ✅
[ ] Can create account with email/password
[ ] Can sign in with email/password
[ ] Phone auth screen appears
[ ] Can sign out
[ ] Firebase initialized message appears
```

---

## 🎯 QUICK REFERENCE

### **Firebase Console URLs:**

```
Project Overview:
https://console.firebase.google.com/project/eureka-square

Authentication:
https://console.firebase.google.com/project/eureka-square/authentication/users

Firestore:
https://console.firebase.google.com/project/eureka-square/firestore

Storage:
https://console.firebase.google.com/project/eureka-square/storage

Crashlytics:
https://console.firebase.google.com/project/eureka-square/crashlytics
```

### **Test Credentials:**

```
Email/Password:
Email: test@example.com
Password: Test123456!

Test Phone Numbers (Configure these in Authentication):
Phone: +16505551234
Code: 123456
```

---

## 🚨 COMMON ISSUES & SOLUTIONS

### **Issue: "Auth domain not authorized"**
```
Solution:
1. Go to Authentication → Settings
2. Add your domain to "Authorized domains"
3. For local testing, add: localhost
```

### **Issue: "Permission denied" in Firestore**
```
Solution:
1. Check Firestore Rules
2. Ensure user is authenticated
3. Verify userId matches in rules
```

### **Issue: "Storage operation failed"**
```
Solution:
1. Check Storage Rules
2. Verify file path matches rules
3. Check user authentication
```

### **Issue: Phone OTP not received**
```
Solution:
1. Add test phone numbers in console
2. Use real phone for actual SMS
3. Check Phone auth is enabled
4. Verify app is using correct Firebase config
```

---

## 📊 EXPECTED COMPLETION TIME

```
Step 1: Enable Authentication      → 5 min
Step 2: Create Firestore           → 3 min
Step 3: Create Storage             → 2 min
Step 4: Check Crashlytics          → 1 min
Step 5: Test Authentication        → 10 min
Step 6: Test Firestore            → 5 min (optional)
Step 7: Test Storage              → 5 min (optional)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total:                             → 10-30 min
```

---

## 🎉 SUCCESS CRITERIA

**You'll know everything is working when:**

✅ Firebase Console shows:
   - Email/Password enabled
   - Phone auth enabled
   - Firestore database created
   - Storage bucket created
   - At least 1 user in Authentication

✅ App shows:
   - "Firebase initialized successfully" in console
   - Can create new account
   - Can sign in
   - Can sign out
   - No errors in console

---

**Ready to start?** 

1. Open: https://console.firebase.google.com/project/eureka-square
2. Follow Steps 1-4 above
3. Then I'll help you test everything!

Let me know when you've completed the Firebase Console setup!

