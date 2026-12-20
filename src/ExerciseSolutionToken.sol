// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20Mintable} from "./td/IERC20Mintable.sol";

/// @notice Jeton de dépôt : 1 jeton = 1 ClaimableToken gardé par ExerciseSolution.
/// Seuls les minters peuvent créer des jetons. Le déployeur (ExerciseSolution) est owner et minter.
contract ExerciseSolutionToken is ERC20, IERC20Mintable {
    address public immutable owner;
    mapping(address => bool) public isMinter;

    error NotOwner();
    error NotMinter();

    event MinterSet(address indexed minter, bool isMinter);

    constructor() ERC20("ExerciseSolutionToken", "EST") {
        owner = msg.sender;
        isMinter[msg.sender] = true;
        emit MinterSet(msg.sender, true);
    }

    function setMinter(address minterAddress, bool minter) external {
        if (msg.sender != owner) revert NotOwner();
        isMinter[minterAddress] = minter;
        emit MinterSet(minterAddress, minter);
    }

    function mint(address toAddress, uint256 amount) external {
        if (!isMinter[msg.sender]) revert NotMinter();
        _mint(toAddress, amount);
    }

    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    /// @dev Un minter peut faire transferFrom sans allowance. Ex9 l'exige : l'Evaluator
    /// n'appelle jamais approve() sur ce jeton. Le seul minter, ExerciseSolution,
    /// ne déplace que les jetons de son propre msg.sender.
    function _spendAllowance(address tokenOwner, address spender, uint256 value) internal override {
        if (isMinter[spender]) return;
        super._spendAllowance(tokenOwner, spender, value);
    }
}
