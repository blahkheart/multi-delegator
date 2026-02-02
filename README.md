# MultiDelegator - Flexible DAO Governance Delegation

A Solidity smart contract that enables ERC20Votes token holders to delegate their voting power to multiple addresses simultaneously, providing more flexibility than standard single-delegate governance systems.

## Overview

Traditional governance tokens (ERC20Votes) only allow delegation to a single address at a time. MultiDelegator solves this limitation by creating individual delegation contracts for each owner-delegatee pair, enabling users to split their voting power across multiple trusted delegates.

## Key Features

- **Multi-Delegation**: Delegate different amounts of tokens to multiple addresses simultaneously
- **Flexible Management**: Easily delegate, undelegate, and track delegations
- **Gas Efficient**: Uses custom errors and optimized patterns
- **Secure**: Built with OpenZeppelin upgradeable contracts and ReentrancyGuard protection
- **Transparent**: Query delegation balances, voting power, and contract addresses on-chain

## Use Cases

- DAO members who want to support multiple delegates
- Token holders seeking diversified representation in governance
- Projects enabling liquid democracy or quadratic voting systems
- Organizations with complex governance structures

## Technical Details

- Compatible with any ERC20Votes token
- Uses minimal proxy pattern for delegation contracts
- Immutable token address for security
- Full event emission for off-chain tracking

## Credits

Original concept by [Julien Genestoux](https://github.com/unlock-protocol/unlock/pull/16173)  
Modified by [Danny Thomx](https://github.com/blahkheart)
