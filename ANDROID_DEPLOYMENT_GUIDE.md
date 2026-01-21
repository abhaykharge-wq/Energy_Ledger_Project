# 📱 Ultimate Android Deployment Guide

Follow this guide exactly to run the app on your physical Android phone.

## ✅ Pre-requisites (Check these first)

1.  **Code Updated:** I have already updated `mobile_app/lib/api_service.dart` to use your IP: **`192.168.0.25`**.
2.  **Servers Running:**
    *   **Easy Way:** Double-click the **`START_SERVERS.bat`** file I just created in your project folder. It will open two black windows—keep them open!
    *   **Manual Way:** Run `npx hardhat node` (in blockchain folder) and `node server.js` (in backend folder).
3.  **Same Wi-Fi:** Your Phone and PC **MUST** be on the same Wi-Fi network.

---

## 🛠️ Step 1: Prepare the Phone

1.  **Enable Developer Options:**
    *   Settings > About Phone > Tap **Build Number** 7 times.
2.  **Enable USB Debugging:**
    *   Settings > System > Developer Options > Toggle **USB Debugging** ON.
3.  **Connect to PC:**
    *   Plug your phone into your PC via USB.
    *   **Unlock your phone**. A popup will appear: "Allow USB Debugging?".
    *   Check "Always allow from this computer" and tap **Allow**.

---

## 💻 Step 2: Prepare the Code (Terminal Action)

Open a **new** terminal in VS Code (Keep the other two running!) and run these commands:

1.  **Navigate to the app folder:**
    ```powershell
    cd mobile_app
    ```

2.  *(Important)* **Check for Android Folder:**
    *   Look at your file explorer. If you **DO NOT** see an `android` folder inside `mobile_app`, run this command to generate it:
    ```powershell
    flutter create .
    ```

3.  **Install Dependencies:**
    ```powershell
    flutter pub get
    ```

4.  **Verify Device Connection:**
    ```powershell
    flutter devices
    ```
    *   *Success:* You see your phone model (e.g., `SM-G991B` or `Pixel 6`).
    *   *Failure:* If it only says `Windows` or `Chrome`, check your USB cable and drivers.

---

## 🚀 Step 3: Launch the App

Run this command to install the app on your phone:

```powershell
flutter run
```

*   **First time?** It might take 2-5 minutes to compile (Gradle build).
*   **White Screen?** Wait a moment, it's loading.

---

## 🔥 Step 4: Testing

1.  **Register a Device:**
    *   On the phone, tap **Register**.
    *   Enter ID: `0x7777777777777777777777777777777777777777` (count 40 digits or copy-paste).
    *   Enter Manufacturer: `My Phone`.
    *   Tap **Register**.
    *   *Result:* Green Success Message.
    *   *Check PC:* Look at the Web Dashboard (`http://localhost:3000`), you should see it appear there!

2.  **Simulate Attack:**
    *   Go to **Attack Sim**.
    *   Enter a random junk ID.
    *   Tap **Attempt Access**.
    *   *Result:* Red Warning "Cyber-Attack Detected".

---

## ❓ Troubleshooting

*   **"Connection Refused" / "SocketException"**
    *   **Fix 1:** Windows Firewall is blocking Port 3000. 
        *   Open "Firewall & network protection".
        *   Turn off "Public/Private network" temporarily OR add a rule allowing Port 3000.
    *   **Fix 2:** You are on different networks. Double-check PC and Phone Wi-Fi.

*   **"Gradle Build Failed"**
    *   Run `flutter clean` then try `flutter run` again.
