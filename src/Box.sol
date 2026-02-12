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
* @title Box
* @notice Minimmal contract for DAO to change parameters to
* @author Sebi de la Mata
*/

//////////////////
// Imports ///////
//////////////////

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Box is Ownable{

    uint256 private s_number;

    event Box__NumberChanged(uint256 number);


    constructor() Ownable(msg.sender){}

    function store(uint256 _newValue) public onlyOwner {
        s_number = _newValue;
        emit Box__NumberChanged(_newValue);
    }

    function getNumber() public view returns(uint256 number){
        number = s_number;
    }
}