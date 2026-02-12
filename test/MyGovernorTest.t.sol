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

import {Test, console} from "forge-std/Test.sol";
import {Box} from "../src/Box.sol";
import {GovToken} from "../src/GovToken.sol";
import {MyGovernor} from "../src/MyGovernor.sol";
import {Timelock} from "../src/Timelock.sol";


contract MyGovernorTest is Test {

    Box box;
    GovToken govToken;
    MyGovernor myGovernor;
    Timelock timelock;

    address public immutable USER = makeAddr("user");
    uint256 public constant AMOUNT = 100 ether;
    uint256 public constant MIN_DELAY = 3600;
    uint256 public constant VOTING_DELAY = 7200;
    uint256 public constant VOTING_PERIOD = 50400;

    address[] proposers;
    address[] executors;
    uint256[] values;
    bytes[] callDatas;
    address[] targets;

    function setUp() public {
        govToken = new GovToken();
        govToken.mint(USER, AMOUNT);

        vm.startPrank(USER);
        govToken.delegate(USER);

        timelock = new Timelock(MIN_DELAY, proposers, executors);

        myGovernor = new MyGovernor(govToken, timelock);

        bytes32 proposerRole = timelock.PROPOSER_ROLE();
        bytes32 executorRole = timelock.EXECUTOR_ROLE();
        bytes32 adminRole = timelock.DEFAULT_ADMIN_ROLE();
        timelock.grantRole(proposerRole, address(myGovernor));
        timelock.grantRole(executorRole, address(myGovernor));
        timelock.revokeRole(adminRole, USER);

        vm.stopPrank();

        box = new Box();
        box.transferOwnership(address(timelock));


    }

    function testCannotUpdateBoxWithoutGovernance() public {
        vm.prank(USER);
        vm.expectRevert();
        box.store(42);
    }

    function testGovernanceUpdatesBox() public {
        uint256 valueToStore = 888;
        string memory description = "store 888 in Box";
        bytes memory encodedCallData = abi.encodeWithSignature(
            "store(uint256)",
            valueToStore
        );
        values.push(0);
        callDatas.push(encodedCallData);
        targets.push(address(box));

        // 1. Propose to the DAO
        uint256 proposalId = myGovernor.propose(targets, values, callDatas, description);

        // 2. View state of proposal
        console.log("Proposal state: ", uint256(myGovernor.state(proposalId)));

        vm.warp(block.timestamp + VOTING_DELAY + 1);
        vm.roll(block.number + VOTING_DELAY + 1);

        console.log("Proposal state: ", uint256(myGovernor.state(proposalId)));

        // 3. Vote on proposal
        string memory reason = "because";
        uint8 voteWay = 1;// for
        vm.prank(USER);
        myGovernor.castVoteWithReason(proposalId, voteWay, reason);
        
        vm.warp(block.timestamp + VOTING_PERIOD + 1);
        vm.roll(block.number + VOTING_PERIOD + 1);

        // 4. Queue the TX
        bytes32 descriptionHash = keccak256(abi.encodePacked(description));
        myGovernor.queue(
            targets, 
            values, 
            callDatas, 
            descriptionHash
        );
        vm.warp(block.timestamp + MIN_DELAY + 1);
        vm.roll(block.number + MIN_DELAY + 1);

        // 5. Execute the TX
        myGovernor.execute(
            targets, 
            values, 
            callDatas, 
            descriptionHash
        );

        // test
        vm.assertEq(box.getNumber(), valueToStore);
    }

}