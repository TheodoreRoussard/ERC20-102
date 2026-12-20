// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IExerciseSolution} from "../src/td/IExerciseSolution.sol";
import {IERC20Claimable} from "../src/interfaces/IERC20Claimable.sol";
import {ExerciseSolution} from "../src/ExerciseSolution.sol";

interface IEvaluator102 {
    function submitExercice(IExerciseSolution) external;
    function ex1_claimedPoints() external;
    function ex2_claimedFromContract() external;
    function ex3_withdrawFromContract() external;
    function ex4_approvedExerciceSolution() external;
    function ex5_revokedExerciceSolution() external;
    function ex6_depositTokens() external;
    function ex7_createERC20() external;
    function ex8_depositAndMint() external;
    function ex9_withdrawAndBurn() external;
}

/// @notice Même parcours que EvaluatorTest, mais contre les contrats réellement déployés sur Sepolia.
/// Lancer : forge test --match-contract SepoliaFork --fork-url sepolia
contract SepoliaForkTest is Test {
    IEvaluator102 constant EVALUATOR = IEvaluator102(0x822aF04084720Ade89E34e316c169435bBA9C886);
    IERC20Claimable constant CLAIMABLE = IERC20Claimable(0xD829b447AbABDb689C1F6DC81CCe3d29b37c5992);
    IERC20 constant TD = IERC20(0xeaD7680f5Bdb0aAa450399E8F49d4Efb9040Da08);

    function test_AllExercisesOnSepoliaFork() public {
        if (block.chainid != 11155111) return; // ignoré hors fork
        address student = makeAddr("fork-student");
        vm.startPrank(student);

        CLAIMABLE.claimTokens();
        EVALUATOR.ex1_claimedPoints();
        ExerciseSolution solution = new ExerciseSolution(CLAIMABLE);
        EVALUATOR.submitExercice(IExerciseSolution(address(solution)));
        EVALUATOR.ex2_claimedFromContract();
        EVALUATOR.ex3_withdrawFromContract();
        CLAIMABLE.approve(address(solution), 1);
        EVALUATOR.ex4_approvedExerciceSolution();
        CLAIMABLE.approve(address(solution), 0);
        EVALUATOR.ex5_revokedExerciceSolution();
        EVALUATOR.ex6_depositTokens();
        EVALUATOR.ex7_createERC20();
        EVALUATOR.ex8_depositAndMint();
        EVALUATOR.ex9_withdrawAndBurn();

        vm.stopPrank();
        assertEq(TD.balanceOf(student), 20e18);
    }
}
