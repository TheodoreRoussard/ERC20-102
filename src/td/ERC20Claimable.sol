// SPDX-License-Identifier: MIT

pragma solidity >=0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract ERC20Claimable is ERC20 {
    uint256 public distributedAmount = 100002500002300000;

    constructor(
        string memory name,
        string memory symbol,
        uint256 initialSupply
    ) ERC20(name, symbol) {
        _mint(msg.sender, initialSupply);
    }

    // Ajout local : increaseAllowance a été retiré d'OpenZeppelin v5, mais
    // l'Evaluator l'appelle (ex6/ex8). Le contrat déployé sur Sepolia l'a déjà.
    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, allowance(msg.sender, spender) + addedValue);
        return true;
    }

    function claimTokens() public returns (uint256) {
        _mint(msg.sender, distributedAmount);
        return distributedAmount;
    }
}
