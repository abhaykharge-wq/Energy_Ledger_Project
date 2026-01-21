# 📱 Deployment Guide: Running on a Real Android Phone

Since you are moving from the Emulator to a Physical Device, the networking rules change. Your phone cannot understand `localhost` or `10.0.2.2`. It needs to talk to your PC over the Wi-Fi network.

---

## 🛑 Step 1: Configure Network Access (Crucial)

### 1. Update the API URL
I found your local IP address is **`192.168.0.25`**. You need to tell the app to look here.

1. Open `mobile_app/lib/api_service.dart`.
2. Find this line:
   ```dart
   static const String baseUrl = "http://10.0.2.2:3000";
   ```
3. **Change it to:**
   ```dart
   static const String baseUrl = "http://192.168.0.25:3000";
   ```

### 2. Connect to the Same Wi-Fi
*   Ensure your **PC** and **Android Phone** are connected to the EXACT same Wi-Fi network.
*   *Note: Some public/university Wi-Fi networks block device-to-device communication. A home Wi-Fi or Mobile Hotspot works best.*

### 3. Allow Port 3000 (Windows Firewall)
Your PC might block incoming connections from the phone.
1.  Press `Win + S`, search for **"Firewall & network protection"**.
2.  Click **"Advanced Settings"**.
3.  Go to **Inbound Rules** -> **New Rule**.
4.  Select **Port** -> **TCP** -> Specific Local Ports: **`3000`**.
5.  Select **Allow the connection**.
6.  Name it "Node Backend".

---

## 🔌 Step 2: Prepare Your Android Phone

1.  **Enable Developer Mode:**
    *   Go to **Settings** -> **About Phone**.
    *   Tap **Build Number** 7 times until it says "You are a developer".
2.  **Enable USB Debugging:**
    *   Go to **Settings** -> **System** -> **Developer Options**.
    *   Turn on **USB Debugging**.
3.  **Connect via USB:**
    *   Plug your phone into the PC.
    *   A prompt will appear on the phone: *"Allow USB debugging?"* -> Tap **Allow**.

---

## 🚀 Step 3: Deploy the App

1.  Open your terminal in VS Code.
2.  Navigate to the mobile app folder:
    ```powershell
    cd mobile_app
    ```
3.  Check if your phone is detected:
    ```powershell
    flutter devices
    ```
    *You should see your phone listed (e.g., `SM-G991B`).*
4.  Run the app:
    ```powershell
    flutter run
    ```
    *Use `flutter run --release` for a faster, production-ready version.*

---

## 🖥️ Step 4: Keep the Servers Running
For the app to work, your PC must stay on, and the servers must be running:

1.  **Blockchain:** `npx hardhat node` (in `blockchain/`)
2.  **Backend:** `node server.js` (in `backend/`)

*If you close these terminals, the app on your phone will lose connection.*
