// SPDX-License-Identifier: MIT
 pragma solidity 0.8.27;

// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// internal & private view & pure functions
// external & public view & pure functions

/** 
* @title GovToke
* @notice ERC20 Governance Token
* @author Sebi de la Mata
*/

//////////////////
// Imports ///////
//////////////////

import {TimelockController} from "@openzeppelin/contracts/governance/TimelockController.sol";

contract Timelock is TimelockController{
    constructor(
        uint256 _minDelay,
        address[] memory _proposers,
        address[] memory _executors
    ) TimelockController(
        _minDelay,
        _proposers,
        _executors,
        msg.sender
    ){}
}