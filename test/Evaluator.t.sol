// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC20_102} from "../src/td/ERC20_102.sol";
import {ERC20Claimable} from "../src/td/ERC20Claimable.sol";
import {Evaluator} from "../src/td/Evaluator.sol";

/// @notice Rejoue le TD en local, dans l'ordre où il sera fait sur Sepolia.
contract EvaluatorTest is Test {
    ERC20_102 td;
    ERC20Claimable claimable;
    Evaluator evaluator;
    address student = makeAddr("student");

    function setUp() public {
        td = new ERC20_102("TD-ERC20-102", "TD-ERC20-102", 0);
        claimable = new ERC20Claimable("ClaimableToken", "CLTK", 0);
        evaluator = new Evaluator(td, claimable);
        td.setTeacher(address(evaluator), true);
    }

    function points() internal view returns (uint256) {
        return td.balanceOf(student) / 1e18;
    }

    function test_AllExercises() public {
        vm.startPrank(student);

        claimable.claimTokens();
        evaluator.ex1_claimedPoints();
        assertEq(points(), 5, "ex1");

        vm.stopPrank();
    }
}
