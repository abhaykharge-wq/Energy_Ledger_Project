const blockchainService = require('./services/blockchainService');

const devices = [
    { id: '0x71C7656EC7ab88b098defB751B7401B5f6d8976F', type: 'Living Room Camera' },
    { id: '0xeb85a5557e5bdc274394966225e0c529df340f62', type: 'Smart Lock (Front Door)' },
    { id: '0x2a9732890a2c89284209c8230942380928340923', type: 'Industrial Temp Sensor' },
    { id: '0x15d34aaf54267db7d7c367839aa71837fc508799', type: 'Motion Detector (Hall)' },
    { id: '0x3297328492384923048230948230948230948230', type: 'HVAC Controller' },
    { id: '0x5409ed021d9299bf6814279a6a1411a7e866a631', type: 'Bio-Scanner Alpha' },
    { id: '0x6Ecbe1DB9EF729CBe972C83FB886247691Fb6beb', type: 'Main Gateway Hub' },
    { id: '0xE592427A0AEce92De3Edee1F18E0157C05861564', type: 'Smart Meter V2' },
    { id: '0x70997970C51812dc3A010C7d01b50e0d17dc79C8', type: 'Drone Patrol Unit 1' },
    { id: '0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC', type: 'Fire Alarm System' }
];

async function seed() {
    console.log("🚀 Starting Device Registration seeding...");

    for (const [index, device] of devices.entries()) {
        try {
            console.log(`[${index + 1}/10] Registering ${device.type} (${device.id})...`);
            try {
                // Check if already registered first to avoid errors
                const existing = await blockchainService.verifyDevice(device.id);
                if (existing) {
                    console.log(`   ⚠️ Already Registered`);
                    continue;
                }
            } catch (e) {
                // Ignore error if verification fails (might not exist)
            }

            await blockchainService.registerDevice(device.id, device.type);
            console.log(`   ✅ Success`);

            // Artificial delay to let the node catch up
            await new Promise(r => setTimeout(r, 500));
        } catch (error) {
            console.error(`   ❌ Failed: ${error.reason || error.message}`);
        }
    }

    console.log("\n🎉 Seeding Complete! Verifying count...");
    const registered = await blockchainService.getAllDeviceIds();
    console.log(`Total Devices on Blockchain: ${registered.length}`);
}

seed();
