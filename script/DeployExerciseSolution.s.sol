// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ExerciseSolution} from "../src/ExerciseSolution.sol";
import {IERC20Claimable} from "../src/interfaces/IERC20Claimable.sol";
import {IExerciseSolution} from "../src/td/IExerciseSolution.sol";

interface IEvaluator102 {
    function submitExercice(IExerciseSolution studentExercise) external;
}

/// @notice Déploie ExerciseSolution sur Sepolia puis le soumet à l'Evaluator.
/// Attention : sur Sepolia, l'Evaluator s'écrit « Exercice » (submitExercice, ex4/ex5), contrairement au repo du TD.
/// Usage :
///   forge script script/DeployExerciseSolution.s.sol --rpc-url sepolia --account td-wallet --broadcast
contract DeployExerciseSolution is Script {
    address constant EVALUATOR = 0x822aF04084720Ade89E34e316c169435bBA9C886;
    address constant CLAIMABLE = 0xD829b447AbABDb689C1F6DC81CCe3d29b37c5992;

    function run() external {
        vm.startBroadcast();
        ExerciseSolution solution = new ExerciseSolution(IERC20Claimable(CLAIMABLE));
        IEvaluator102(EVALUATOR).submitExercice(IExerciseSolution(address(solution)));
        vm.stopBroadcast();

        console.log("ExerciseSolution:", address(solution));
        console.log("ExerciseSolutionToken:", solution.getERC20DepositAddress());
    }
}
