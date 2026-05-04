// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

abstract contract ManagedAccess {
    address public owner;
    // address public manager;

    mapping(address => bool) public isManager;
    address[] internal managers;

    mapping(address => bool) internal confirmed;
    uint256 internal confirmedCount;

    constructor(address _owner, address _manager) {
        owner = _owner;
        _addManager(_manager);
    }
    modifier onlyOwner() {
        require(msg.sender == owner, "You are not authorized");
        _;
    }

    modifier onlyManager() {
        // require(
        //     msg.sender == manager,
        //     "You are not authorized to manage this contract"
        // ):
        require(isManager[msg.sender], "You are not a manager");
        _;
    }

    modifier onlyAllConfirmed() {
        require(isManager[msg.sender], "You are not a manager");
        require(
            managers.length >= 3 && confirmedCount == managers.length,
            "Not all confirmed yet"
        );
        _;
        _resetConfirmations();
    }

    function addManager(address _manager) external onlyOwner {
        _addManager(_manager);
    }

    function confirm() external onlyManager {
        require(!confirmed[msg.sender], "Already confirmed");

        confirmed[msg.sender] = true;
        confirmedCount += 1;
    }

    function _addManager(address _manager) internal {
        require(_manager != address(0), "Invalid manager");
        require(!isManager[_manager], "Already manager");

        isManager[_manager] = true;
        managers.push(_manager);
    }

    function _resetConfirmations() internal {
        for (uint256 i = 0; i < managers.length; i++) {
            confirmed[managers[i]] = false;
        }

        confirmedCount = 0;
    }
}
