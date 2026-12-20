// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ExerciseSolution} from "../src/ExerciseSolution.sol";
import {IERC20Claimable} from "../src/interfaces/IERC20Claimable.sol";
import {IExerciseSolution} from "../src/td/IExerciseSolution.sol";

/// @dev Noms tels que déployés sur Sepolia (« Exercice », pas « Exercise »).
interface IEvaluatorSepolia {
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

/// @notice Fait tout le TD depuis ton wallet : claim, ex1, déploiement, soumission, ex2 à ex9.
/// Simulation : forge script script/CompleteWorkshop.s.sol --rpc-url sepolia --sender <wallet>
/// Envoi :      forge script script/CompleteWorkshop.s.sol --rpc-url sepolia --account td-wallet --broadcast
contract CompleteWorkshop is Script {
    IEvaluatorSepolia constant EVALUATOR = IEvaluatorSepolia(0x822aF04084720Ade89E34e316c169435bBA9C886);
    IERC20Claimable constant CLAIMABLE = IERC20Claimable(0xD829b447AbABDb689C1F6DC81CCe3d29b37c5992);
    IERC20 constant TD = IERC20(0xeaD7680f5Bdb0aAa450399E8F49d4Efb9040Da08);

    function run() external {
        vm.startBroadcast();
        // msg.sender n'est pas le wallet dans un script : on lit l'adresse qui signe le broadcast.
        (, address student,) = vm.readCallers();

        // Setting Up
        CLAIMABLE.claimTokens();
        EVALUATOR.ex1_claimedPoints();

        // Calling Another Contract from Your Contract
        ExerciseSolution solution = new ExerciseSolution(CLAIMABLE);
        EVALUATOR.submitExercice(IExerciseSolution(address(solution)));
        EVALUATOR.ex2_claimedFromContract();
        EVALUATOR.ex3_withdrawFromContract();

        // Approve and transferFrom
        CLAIMABLE.approve(address(solution), 1);
        EVALUATOR.ex4_approvedExerciceSolution();
        CLAIMABLE.approve(address(solution), 0);
        EVALUATOR.ex5_revokedExerciceSolution();
        EVALUATOR.ex6_depositTokens();

        // Tracking User Deposits with a Deposit Wrapper ERC20
        EVALUATOR.ex7_createERC20();
        EVALUATOR.ex8_depositAndMint();
        EVALUATOR.ex9_withdrawAndBurn();

        vm.stopBroadcast();

        console.log("ExerciseSolution:", address(solution));
        console.log("ExerciseSolutionToken:", solution.getERC20DepositAddress());
        console.log("Points TD-ERC20-102:", TD.balanceOf(student) / 1e18);
        require(TD.balanceOf(student) >= 20e18, "Il manque des points");
    }
}
