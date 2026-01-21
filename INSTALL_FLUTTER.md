# 🛠️ How to Install Flutter (Required for Native App)

If you want to build the **Native Android App (APK)**, you MUST install the Flutter SDK on your laptop. 
*Warning: This involves downloading ~2GB+ of tools.*

## Step 1: Download Flutter SDK
1.  Go to: [https://docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows)
2.  Download the **Flutter Windows Zip**.
3.  Extract it to `C:\src\flutter` (Do not put it in "Program Files").

## Step 2: Add to Path
1.  Press `Win + S` and search **"Env"**. Click **"Edit the system environment variables"**.
2.  Click **"Environment Variables"** -> Select **"Path"** -> **Edit**.
3.  Click **New** -> Add `C:\src\flutter\bin`.
4.  Click OK -> OK.

## Step 3: Install Android Studio
1.  Download & Install [Android Studio](https://developer.android.com/studio).
2.  Open it -> More Actions -> **SDK Manager**.
3.  Install **"Android SDK Command-line Tools"**.

## Step 4: Verify
Open a new Terminal and run:
```powershell
flutter doctor
```
If you see checkmarks, you are ready to run the app!
