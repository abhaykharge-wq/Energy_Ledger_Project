// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract DeviceRegistry {
    struct Device {
        string deviceId;
        string manufacturer;
        uint256 registeredAt;
        bool isVerified;
        bool isRevoked;
    }

    struct AttackLog {
        string deviceId;
        string reason;
        uint256 timestamp;
    }

    address public admin;
    mapping(string => Device) public devices;
    AttackLog[] public attackLogs;
    string[] public registeredDeviceIds;
    bool public isPaused;

    event DeviceRegistered(string deviceId, string manufacturer, uint256 timestamp);
    event DeviceVerified(string deviceId, bool isValid);
    event DeviceRevoked(string deviceId, uint256 timestamp);
    event AttackDetected(string deviceId, string reason, uint256 timestamp);
    event SystemLockdown(bool isPaused, uint256 timestamp);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    function setLockdown(bool _status) public onlyAdmin {
        isPaused = _status;
        emit SystemLockdown(_status, block.timestamp);
    }

    function registerDevice(string memory _deviceId, string memory _manufacturer) public onlyAdmin {
        require(!isPaused, "System is in Lockdown");
        require(bytes(devices[_deviceId].deviceId).length == 0, "Device already registered");
        
        devices[_deviceId] = Device({
            deviceId: _deviceId,
            manufacturer: _manufacturer,
            registeredAt: block.timestamp,
            isVerified: true,
            isRevoked: false
        });

        registeredDeviceIds.push(_deviceId);

        emit DeviceRegistered(_deviceId, _manufacturer, block.timestamp);
    }

    function revokeDevice(string memory _deviceId) public onlyAdmin {
        require(!isPaused, "System is in Lockdown");
        require(bytes(devices[_deviceId].deviceId).length > 0, "Device not registered");
        require(!devices[_deviceId].isRevoked, "Device already revoked");

        devices[_deviceId].isRevoked = true;
        devices[_deviceId].isVerified = false; 

        emit DeviceRevoked(_deviceId, block.timestamp);
    }

    function verifyDevice(string memory _deviceId) public view returns (bool) {
        if (devices[_deviceId].isRevoked) {
            return false;
        }
        return devices[_deviceId].isVerified;
    }

    function logAttack(string memory _deviceId, string memory _reason) public onlyAdmin {
        attackLogs.push(AttackLog({
            deviceId: _deviceId,
            reason: _reason,
            timestamp: block.timestamp
        }));

        emit AttackDetected(_deviceId, _reason, block.timestamp);
    }

    function getAttackLogs() public view returns (AttackLog[] memory) {
        return attackLogs;
    }

    function getAllDeviceIds() public view returns (string[] memory) {
        return registeredDeviceIds;
    }
}
