# AA Wallet

A modular smart contract wallet implementation and test suite, focused on Ethereum Account Abstraction (ERC-4337) and related infrastructure.

## Features

- MinimalAccount contract for account abstraction
- ERC-4337 and EIP-7702 support
- UserOperation packing and signature validation
- Integration with EntryPoint contract
- Mock ERC20 token for testing
- Comprehensive Foundry test suite

## Project Structure

- `src/ethereum/MinimalAccount.sol` — Main smart contract
- `test/MinimalAccountTest.t.sol` — Foundry tests for MinimalAccount
- `script/` — Deployment and helper scripts
- `lib/account-abstraction/` — ERC-4337 reference implementation and interfaces
- `lib/openzeppelin-contracts/` — OpenZeppelin contracts

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/) (for Solidity development and testing)

### Install

```bash
# Clone the repository
$ git clone <repo-url>
$ cd aa-wallet

# Install Node.js dependencies (for scripts)
$ cd lib/account-abstraction
$ npm install
```

### Build & Test

```bash
# Run all tests
$ forge test
```

### Gas Analysis

Scripts for gas usage analysis are in `lib/account-abstraction/gascalc/` and `scripts/`.

## Contracts

- **MinimalAccount**: A minimal smart contract wallet supporting account abstraction.
- **EntryPoint**: Interface for ERC-4337 entry point.
- **ERC20Mock**: Mock token for testing.

## Scripts

- `DeployMinimal.s.sol`: Deploys MinimalAccount
- `SendPackedUserOp.s.sol`: Generates and sends packed user operations
- `HelperConfig.s.sol`: Network and config helpers

## Testing

Tests are written in Solidity using Foundry. See `test/MinimalAccountTest.t.sol` for examples.

## License

SPDX-License-Identifier: UNLICENSED (see individual files for details)

### Anvil

```shell
$ anvil
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
