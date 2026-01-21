const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { registerDevice, verifyDevice, revokeDevice, logAttack, getAttackLogs, getDeviceDetails, getAllDeviceIds, toggleLockdown, getLockdownStatus } = require('./services/blockchainService');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(bodyParser.json());

// Serve Web Dashboard
const path = require('path');
app.use(express.static(path.join(__dirname, '../web_preview')));

// Register a new device
app.post('/register', async (req, res) => {
    try {
        const { deviceId, manufacturer } = req.body;
        if (!deviceId || !manufacturer) {
            return res.status(400).json({ error: "Missing deviceId or manufacturer" });
        }
        const tx = await registerDevice(deviceId, manufacturer);
        res.json({ success: true, txHash: tx.hash });
    } catch (error) {
        console.error("Registration Error:", error);
        res.status(500).json({ error: error.message });
    }
});

// Verify a device
app.post('/verify', async (req, res) => {
    try {
        const { deviceId } = req.body;
        if (!deviceId) return res.status(400).json({ error: "Missing deviceId" });

        const isVerified = await verifyDevice(deviceId);
        res.json({ isVerified });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Simulate and log an attack
app.post('/simulate-attack', async (req, res) => {
    try {
        const { deviceId, reason, valid_device_id_if_cloned } = req.body;

        // Logic: specific types of attacks
        // If "Cloning", we might check if the 'valid_device_id_if_cloned' is actually valid, 
        // but the 'deviceId' coming in is matching it but from wrong origin. 
        // For simplicity, we just log "Attack Detected" on chain.

        const tx = await logAttack(deviceId, reason);
        res.json({ success: true, message: "Attack Logged on Blockchain", txHash: tx.hash });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Get Logs
app.get('/logs', async (req, res) => {
    try {
        const logs = await getAttackLogs();

        // Enhance logs with Device Name lookup
        const formattedLogs = await Promise.all(logs.map(async log => {
            // Check if this device ID is registered to get its "Human Name" (Manufacturer)
            let deviceName = "Unknown / Unregistered";
            try {
                // We use verifyDevice to check existence, but we need a way to get the name.
                // Since the Smart Contract doesn't have a direct "getName" public function easily accessible 
                // without fetching the struct, we will fetch the device details.
                // However, standard getters in Solidity for mappings work: devices(id) -> (id, manufacturer, time, verified)
                const info = await deviceRegistryContract.devices(log.deviceId);
                if (info && info.manufacturer) {
                    deviceName = info.manufacturer;
                }
            } catch (e) { /* ignore look up error */ }

            return {
                deviceId: log.deviceId, // Signature
                deviceName: deviceName, // Human Name
                reason: log.reason,
                timestamp: new Date(Number(log.timestamp) * 1000).toLocaleString('en-US', { hour12: true, second: '2-digit', minute: '2-digit', hour: '2-digit', day: 'numeric', month: 'numeric', year: 'numeric' }) // e.g. 1/17/2026, 5:45:37 PM
            };
        }));

        res.json(formattedLogs);
    } catch (error) {
        console.error(error);
        res.status(500).json({ error: error.message });
    }
});

// LIST All Devices
app.get('/devices', async (req, res) => {
    try {
        const ids = await getAllDeviceIds();
        const isPaused = await getLockdownStatus(); // Check if system is locked

        // Parallel fetch of details
        const devices = await Promise.all(ids.map(async id => {
            const info = await getDeviceDetails(id);
            return {
                deviceId: id,
                manufacturer: info.manufacturer,
                isRevoked: info.isRevoked,
                isVerified: info.isVerified,
                registeredAt: new Date(Number(info.registeredAt) * 1000).toLocaleString()
            };
        }));

        res.json({ devices, isPaused });
    } catch (error) {
        console.error("Fetch Devices Error:", error);
        res.status(500).json({ error: error.message });
    }
});

// Lockdown Endpoint
app.post('/lockdown', async (req, res) => {
    try {
        const { status } = req.body; // true = LOCK, false = UNLOCK
        if (typeof status !== 'boolean') return res.status(400).json({ error: "Missing status boolean" });

        const tx = await toggleLockdown(status);
        res.json({ success: true, txHash: tx.hash, status });
    } catch (error) {
        console.error("Lockdown Error:", error);
        res.status(500).json({ error: error.message });
    }
});

// Revoke Device
app.post('/revoke', async (req, res) => {
    try {
        const { deviceId } = req.body;
        if (!deviceId) return res.status(400).json({ error: "Missing deviceId" });

        const tx = await revokeDevice(deviceId);
        res.json({ success: true, txHash: tx.hash });
    } catch (error) {
        console.error("Revocation Error:", error);
        res.status(500).json({ error: error.message });
    }
});

app.listen(PORT, () => {
    console.log(`IoT Gateway Server running on port ${PORT}`);
});
