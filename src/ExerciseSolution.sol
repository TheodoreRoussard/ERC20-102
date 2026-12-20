// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20Claimable} from "./interfaces/IERC20Claimable.sol";

/// @notice Garde des ClaimableTokens pour le compte des utilisateurs.
contract ExerciseSolution {
    using SafeERC20 for IERC20Claimable;

    IERC20Claimable public immutable claimable;

    /// @notice ClaimableTokens gardés ici pour chaque utilisateur.
    mapping(address => uint256) public tokensInCustody;

    constructor(IERC20Claimable claimable_) {
        claimable = claimable_;
    }

    /// @notice Réclame des ClaimableTokens, gardés ici et crédités à l'appelant.
    function claimTokensOnBehalf() external {
        uint256 amount = claimable.claimTokens();
        tokensInCustody[msg.sender] += amount;
    }

    /// @notice Dépose des ClaimableTokens : l'appelant doit d'abord faire approve(ExerciseSolution, amount).
    function depositTokens(uint256 amount) external returns (uint256) {
        claimable.safeTransferFrom(msg.sender, address(this), amount);
        tokensInCustody[msg.sender] += amount;
        return amount;
    }

    /// @notice Rend à l'appelant des ClaimableTokens qu'il a en garde.
    function withdrawTokens(uint256 amount) external returns (uint256) {
        tokensInCustody[msg.sender] -= amount; // revert si solde insuffisant
        claimable.safeTransfer(msg.sender, amount);
        return amount;
    }
}
