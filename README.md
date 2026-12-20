# ERC20 102 (Foundry)

Solution du workshop [ERC20 102](https://github.com/Elli610/Blockchain-101/tree/main/workshops/solidity/erc20-102).

- `src/ExerciseSolution.sol` : garde les ClaimableTokens des utilisateurs (claim, dépôt par `transferFrom`, retrait).
- `src/ExerciseSolutionToken.sol` : ERC20 de dépôt, mintable uniquement par `ExerciseSolution`. 1 EST = 1 ClaimableToken en garde.
- `src/td/` : contrats du TD, copiés tels quels (sauf `increaseAllowance` ajouté à `ERC20Claimable` pour compiler avec OpenZeppelin v5).

## Tests

```sh
forge test                                                     # TD complet redéployé en local
forge test --match-contract SepoliaFork --fork-url sepolia      # contre les contrats Sepolia
```

> Sur Sepolia, l'Evaluator s'écrit « Exercice » : `submitExercice`, `ex4_approvedExerciceSolution`, `ex5_revokedExerciceSolution`.

## Adresses Sepolia du TD

- Evaluator : `0x822aF04084720Ade89E34e316c169435bBA9C886`
- ClaimableToken : `0xD829b447AbABDb689C1F6DC81CCe3d29b37c5992`
- TDToken : `0xeaD7680f5Bdb0aAa450399E8F49d4Efb9040Da08`
