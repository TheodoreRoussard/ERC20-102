// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IExerciseSolution} from "./td/IExerciseSolution.sol";
import {IERC20Claimable} from "./interfaces/IERC20Claimable.sol";
import {ExerciseSolutionToken} from "./ExerciseSolutionToken.sol";

/// @notice Garde des ClaimableTokens pour le compte des utilisateurs.
/// Invariant : solde d'un utilisateur en jetons EST == ClaimableTokens qu'il a en garde.
/// Le jeton de dépôt sert donc de registre (ex2/ex3) et de reçu tokenisé (ex7 à ex9).
contract ExerciseSolution is IExerciseSolution {
    using SafeERC20 for IERC20Claimable;

    IERC20Claimable public immutable claimable;
    ExerciseSolutionToken public immutable depositToken;

    constructor(IERC20Claimable claimable_) {
        claimable = claimable_;
        // Déployé ici : ExerciseSolution en devient owner et minter.
        depositToken = new ExerciseSolutionToken();
    }

    /// @notice Réclame des ClaimableTokens, gardés ici et crédités à l'appelant.
    function claimTokensOnBehalf() external {
        uint256 amount = claimable.claimTokens();
        depositToken.mint(msg.sender, amount);
    }

    function tokensInCustody(address callerAddress) external view returns (uint256) {
        return depositToken.balanceOf(callerAddress);
    }

    /// @notice Dépose des ClaimableTokens (approve préalable requis) contre des jetons EST.
    function depositTokens(uint256 amount) external returns (uint256) {
        claimable.safeTransferFrom(msg.sender, address(this), amount);
        depositToken.mint(msg.sender, amount);
        return amount;
    }

    /// @notice Rend des ClaimableTokens en échange des jetons EST, qui sont brûlés.
    function withdrawTokens(uint256 amount) external returns (uint256) {
        depositToken.transferFrom(msg.sender, address(this), amount);
        depositToken.burn(amount);
        claimable.safeTransfer(msg.sender, amount);
        return amount;
    }

    function getERC20DepositAddress() external view returns (address) {
        return address(depositToken);
    }
}
