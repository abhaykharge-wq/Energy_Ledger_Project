# Secure IoT Device Registration & Cyber-Attack Detection System

This project demonstrates an end-to-end IoT security system using **Blockchain** (Ethereum/Hardhat), **Node.js** (Backend), and **Flutter** (Android App).

## Prerequisites
- Node.js v22+
- Flutter SDK (for Android App)
- Android Studio / Android Emulator

## Project Structure
- `blockchain/`: Smart contracts and deployment scripts.
- `backend/`: Express.js server acting as the IoT Gateway.
- `mobile_app/`: Flutter mobile application.

## Setup Instructions

### 1. Blockchain Setup
Navigate to the `blockchain` folder:
```bash
cd blockchain
npm install
```

Start the local Hardhat Node (Simulated Blockchain):
```bash
npx hardhat node
```

In a *new terminal*, deploy the smart contract:
```bash
cd blockchain
npx hardhat run scripts/deploy.js --network localhost
```
*This will create a `contractConfig.json` in the `backend` folder.*

### 2. Backend Setup
Navigate to the `backend` folder:
```bash
cd backend
npm install
node server.js
```
The server will start on `http://localhost:3000`.

### 3. Mobile App Setup (Android)
Navigate to the `mobile_app` folder:
```bash
cd mobile_app
flutter pub get
```

**Run on Emulator:**
```bash
flutter run
```
*Note: The app is configured to talk to `http://10.0.2.2:3000` (Android Emulator's loopback to host localhost).*

## Cyber-Attack Simulation
1. Open the App in the Emulator.
2. Go to **Register Device** -> Register a manufacturer.
3. Go to **Verify Device** -> It should show "Verified (Green)".
4. Go to **Attack Sim** -> Click "Simulate Fake Device ID".
5. Go to **Audit Logs** -> You should see the "Unauthorized Device Signature" log, recorded immutably on the blockchain.

## Troubleshooting
- If you see `Hardhat only supports ESM` errors, ensure `package.json` in `blockchain` does NOT have `"type": "module"`, or rename `hardhat.config.js` to `hardhat.config.cjs`.
- Ensure the Hardhat node is running while using the app.

## 🧠 System Functions & Architecture Explained

This section describes every major function in the code in plain English, so beginners can understand how the security logic works.

### 1. Smart Contract (`DeviceRegistry.sol`)
*The "Brain" of the system. It lives on the Blockchain and cannot be tampered with.*

*   **`registerDevice(string _deviceId, string _manufacturer)`**
    *   **What it does:** Creates a new digital identity for an IoT device.
    *   **How it works:** It checks if the ID is already taken. If not, it saves the ID, manufacturer name, and registration time to the blockchain.
    *   **Security:** Only the **Admin** can call this. It ensures no hackers can register themselves without permission.
    *   **Lockdown Check:** Fails if the system is in "Lockdown Mode".

*   **`verifyDevice(string _deviceId)`**
    *   **What it does:** Checks if a device is legitimate.
    *   **How it works:** It looks up the ID in the blockchain's memory. Returns `true` only if the device exists AND is not revoked.
    *   **Use Case:** The Mobile App calls this every time it connects to ensure it's talking to a real device.

*   **`revokeDevice(string _deviceId)`**
    *   **What it does:** Permanently bans a device.
    *   **How it works:** It flips a switch (`isRevoked = true`) for that specific ID.
    *   **Use Case:** If a device is stolen or cloned, the Admin calls this. Even if the device has the correct keys, the Blockchain will now say "Access Denied".

*   **`logAttack(string _deviceId, string _reason)`**
    *   **What it does:** Records a crime scene on the immutable ledger.
    *   **How it works:** It stores the Hacker's ID (or the Fake ID) and the reason (e.g., "Unauthorized Signature") forever.
    *   **Why:** Audit trails. Nobody can delete this log later to cover their tracks.

*   **`setLockdown(bool _status)`**
    *   **What it does:** The "Emergency Kill Switch".
    *   **How it works:** Pauses the entire contract. Prevents ANY new registrations or revocations.
    *   **Use Case:** Used if the Admin detects a massive botnet attack and wants to freeze the system to prevent damage.

*   **`getAttackLogs()` & `getAllDeviceIds()`**
    *   **What they do:** Reporting tools.
    *   **How it works:** Fetches the list of all historical data for the Dashboard charts and tables.

---

### 2. Backend Gateway (`server.js` & `blockchainService.js`)
*The "Bridge" connecting the Mobile App/Dashboard to the Blockchain.*

*   **`POST /register`**
    *   **Logic:** Receives a request from the App. It uses the Admin's private key to sign a transaction and sends it to the Blockchain function `registerDevice()`.
    
*   **`POST /verify`**
    *   **Logic:** Asks the Blockchain: "Is this ID valid?". It returns `true` or `false` to the App. The App doesn't need to know *how* to talk to the Blockchain; the server does it for them.

*   **`POST /lockdown`**
    *   **Logic:** The toggle switch on the Dashboard hits this endpoint. It triggers the `setLockdown()` transaction on the Blockchain.

*   **`GET /logs`**
    *   **Logic:** Fetches raw logs from the Blockchain and "beautifies" them (e.g., converting "1705493200" timestamp to "5:30 PM") before sending them to the Dashboard for the graphs.

---

### 3. Mobile App (`api_service.dart`)
*The "Remote Control" for the user.*

*   **`registerDevice()`**
    *   **Action:** user types an ID and clicks Register.
    *   **Result:** Sends the data to the Backend.

*   **`verifyDevice()`**
    *   **Action:** user clicks "Verify".
    *   **Result:** Asks the backend to check the ID. If valid, shows a Green Shield. If invalid (or Revoked), shows a Red Alert.

*   **`simulateAttack()`**
    *   **Action:** user clicks "Simulate Attack".
    *   **Result:** Intentionally sends a BAD ID to the server to prove that the system catches it and logs it in red.
