// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC20_102} from "../src/td/ERC20_102.sol";
import {ERC20Claimable} from "../src/td/ERC20Claimable.sol";
import {Evaluator} from "../src/td/Evaluator.sol";
import {IExerciseSolution} from "../src/td/IExerciseSolution.sol";
import {IERC20Claimable} from "../src/interfaces/IERC20Claimable.sol";
import {ExerciseSolution} from "../src/ExerciseSolution.sol";

/// @notice Rejoue le TD en local, dans l'ordre où il sera fait sur Sepolia.
contract EvaluatorTest is Test {
    ERC20_102 td;
    ERC20Claimable claimable;
    Evaluator evaluator;
    ExerciseSolution solution;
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

        // IExerciseSolution(address(...)) : ExerciseSolution n'implémente pas encore toute l'interface.
        solution = new ExerciseSolution(IERC20Claimable(address(claimable)));
        evaluator.submitExercise(IExerciseSolution(address(solution)));
        assertEq(points(), 6, "submit");

        evaluator.ex2_claimedFromContract();
        assertEq(points(), 8, "ex2");

        evaluator.ex3_withdrawFromContract();
        assertEq(points(), 10, "ex3");

        claimable.approve(address(solution), 1);
        evaluator.ex4_approvedExerciseSolution();
        assertEq(points(), 11, "ex4");

        claimable.approve(address(solution), 0);
        evaluator.ex5_revokedExerciseSolution();
        assertEq(points(), 12, "ex5");

        evaluator.ex6_depositTokens();
        assertEq(points(), 14, "ex6");

        vm.stopPrank();
    }
}
