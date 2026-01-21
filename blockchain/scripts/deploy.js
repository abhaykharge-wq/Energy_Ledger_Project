const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
    const DeviceRegistry = await hre.ethers.getContractFactory("DeviceRegistry");
    const deviceRegistry = await DeviceRegistry.deploy();

    await deviceRegistry.waitForDeployment();

    const address = await deviceRegistry.getAddress();
    console.log(`DeviceRegistry deployed to ${address}`);

    // Save address and ABI to backend
    const backendDir = path.join(__dirname, "../../backend");
    if (!fs.existsSync(backendDir)) {
        fs.mkdirSync(backendDir, { recursive: true });
    }

    // Artifacts for CJS/Hardhat are usually accessible via artifacts/contracts/... 
    const artifact = await hre.artifacts.readArtifact("DeviceRegistry");

    const config = {
        address: address,
        abi: artifact.abi
    };

    fs.writeFileSync(
        path.join(backendDir, "contractConfig.json"),
        JSON.stringify(config, null, 2)
    );
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
