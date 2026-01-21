const blockchainService = require('./services/blockchainService');

async function main() {
    try {
        console.log("Fetching devices...");
        const devices = await blockchainService.getAllDeviceIds();
        console.log("Registered Devices:", devices);

        if (devices.length === 0) {
            console.log("No devices found. You can register one using the app or by calling registerDevice.");
        } else {
            // Fetch details for each device to see which are revoked
            for (const id of devices) {
                const details = await blockchainService.getDeviceDetails(id);
                // details is likely an array-like object from Solidity: [manufacturer, registeredAt, isRevoked]
                // or an object if Ethers parses it.
                // Let's print it to see.
                console.log(`ID: ${id}, Details:`, details);
            }
        }
    } catch (e) {
        console.error("Error:", e.message);
    }
}

main();
