const blockchainService = require('./services/blockchainService');

const devices = [
    // VALID DEVICES (To be registered)
    { id: '0x1111111111111111111111111111111111111111', type: 'Living Room Camera (Active)' },
    { id: '0x2222222222222222222222222222222222222222', type: 'Front Door Smart Lock' },
    { id: '0x3333333333333333333333333333333333333333', type: 'Kitchen Smoke Detector' },
    { id: '0x4444444444444444444444444444444444444444', type: 'Garage Motion Sensor' },
    { id: '0x5555555555555555555555555555555555555555', type: 'Master Bedroom Thermostat' }
];

async function seed() {
    console.log("🚀 Registering 5 Valid Devices...");

    for (const [index, device] of devices.entries()) {
        try {
            console.log(`[${index + 1}/5] Registering ${device.type}...`);
            await blockchainService.registerDevice(device.id, device.type);
            console.log(`   ✅ Success: ${device.id}`);
            // Small delay to ensure block mining
            await new Promise(r => setTimeout(r, 500));
        } catch (error) {
            console.error(`   ❌ Failed: ${error.message}`);
        }
    }
    console.log("\n✨ Setup Complete!");
}

seed();
