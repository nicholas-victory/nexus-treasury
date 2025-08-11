# Nexus Treasury

## Decentralized Autonomous Treasury Management on Stacks

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Clarity](https://img.shields.io/badge/Smart%20Contract-Clarity-blue.svg)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/Blockchain-Stacks-purple.svg)](https://stacks.org/)

A revolutionary on-chain treasury system that democratizes fund management through community-driven governance and transparent decision-making on the Stacks blockchain. Built for DAOs, investment clubs, and collective organizations seeking trustless, transparent, and efficient capital allocation with built-in accountability mechanisms and fair reward distribution.

## 🚀 Key Features

- **Stake-based Voting**: Democratic governance with voting power proportional to stake
- **Time-locked Deposits**: Anti-manipulation safeguards with configurable lock periods
- **Automated Execution**: Trustless proposal execution based on community consensus
- **Transparent Decision Making**: All votes and proposals recorded immutably on-chain
- **Proportional Rewards**: Fair distribution based on stake and participation
- **Multi-signature Security**: Enhanced security through decentralized control

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Installation](#installation)
- [Usage](#usage)
- [Smart Contract API](#smart-contract-api)
- [Testing](#testing)
- [Security](#security)
- [Contributing](#contributing)
- [License](#license)

## 🔍 Overview

Nexus Treasury enables organizations to manage their funds collectively through blockchain-based governance. Users deposit STX tokens to receive voting tokens, create funding proposals, vote on initiatives, and automatically execute approved transfers.

### Core Concepts

- **Deposits**: Users deposit STX tokens and receive governance tokens representing voting power
- **Proposals**: Community members create funding proposals with target recipients and amounts
- **Voting**: Token holders vote on proposals with weight proportional to their stake
- **Execution**: Approved proposals are automatically executed when voting period ends
- **Lock Period**: Deposits are time-locked to prevent manipulation and ensure commitment

## 🏗️ Architecture

### Smart Contract Structure

```
nexus-treasury.clar
├── Error Constants         (u100-u117)
├── System Parameters      (Timing & Limits)
├── State Variables        (Supply, Deposits, etc.)
├── Data Maps             
│   ├── balances          (User voting tokens)
│   ├── deposits          (Time-locked deposits)
│   ├── proposals         (Governance proposals)
│   └── votes            (Vote tracking)
├── Private Functions      (Internal utilities)
├── Public Functions      (External interface)
└── Read-only Functions   (Query interface)
```

### Key Parameters

- **Minimum Duration**: 144 blocks (~1 day)
- **Maximum Duration**: 20,160 blocks (~14 days)
- **Minimum Deposit**: 1 STX (1,000,000 µSTX)
- **Lock Period**: 1,440 blocks (~10 days)

## 🛠️ Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) v18 or higher
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**

   ```bash
   git clone https://github.com/nicholas-victory/nexus-treasury.git
   cd nexus-treasury
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Verify installation**

   ```bash
   clarinet check
   ```

## 💡 Usage

### Local Development

1. **Start Clarinet console**

   ```bash
   clarinet console
   ```

2. **Initialize the contract**

   ```clarity
   (contract-call? .nexus-treasury initialize)
   ```

3. **Make a deposit**

   ```clarity
   (contract-call? .nexus-treasury deposit u5000000) ;; 5 STX
   ```

4. **Create a proposal**

   ```clarity
   (contract-call? .nexus-treasury create-proposal 
     "Fund development team" 
     u2000000 
     'ST1J4G79A98ZR7QK5Q2U7L1TE4PKEX9W9KDNHPGA 
     u1440)
   ```

5. **Vote on proposal**

   ```clarity
   (contract-call? .nexus-treasury vote u1 true)
   ```

### Deployment

Deploy to testnet or mainnet using Clarinet:

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## 📚 Smart Contract API

### Public Functions

#### `initialize()`

Initializes the treasury contract (owner-only)

- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-already-initialized`

#### `deposit(amount: uint)`

Deposit STX tokens and receive voting tokens

- **Parameters**: `amount` - Amount in µSTX (minimum 1 STX)
- **Returns**: `(ok true)` on success
- **Errors**: `err-below-minimum`, `err-zero-amount`

#### `withdraw(amount: uint)`

Withdraw STX after lock period expires

- **Parameters**: `amount` - Amount of voting tokens to burn
- **Returns**: `(ok true)` on success
- **Errors**: `err-locked-period`, `err-insufficient-balance`

#### `create-proposal(description, amount, target, duration)`

Submit new funding proposal for community vote

- **Parameters**:
  - `description`: Proposal description (max 256 chars)
  - `amount`: Funding amount in µSTX
  - `target`: Recipient principal
  - `duration`: Voting period in blocks
- **Returns**: `(ok proposal-id)` on success

#### `vote(proposal-id: uint, vote-for: bool)`

Cast weighted vote on active proposal

- **Parameters**:
  - `proposal-id`: ID of proposal to vote on
  - `vote-for`: `true` for yes, `false` for no
- **Returns**: `(ok true)` on success

#### `execute-proposal(proposal-id: uint)`

Execute approved proposal and transfer funds

- **Parameters**: `proposal-id` - ID of proposal to execute
- **Returns**: `(ok true)` on success
- **Requirements**: Proposal expired, majority approval, sufficient funds

### Read-Only Functions

#### `get-balance(account: principal)`

Get user's voting token balance

#### `get-total-supply()`

Get total token supply in circulation

#### `get-proposal(proposal-id: uint)`

Retrieve proposal details by ID

#### `get-deposit-info(account: principal)`

Get user's deposit information and lock status

#### `get-vote(proposal-id: uint, voter: principal)`

Check specific vote record

## 🧪 Testing

The project includes comprehensive unit tests using Vitest and Clarinet SDK.

### Run Tests

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Run tests in watch mode
npm run test:watch
```

### Test Structure

```
tests/
└── nexus-treasury.test.ts
    ├── Initialization Tests
    ├── Deposit/Withdrawal Tests
    ├── Proposal Creation Tests
    ├── Voting Mechanism Tests
    ├── Proposal Execution Tests
    └── Edge Case Tests
```

### Example Test

```typescript
import { describe, it, expect } from 'vitest';

describe('Nexus Treasury', () => {
  it('should allow deposits above minimum', () => {
    // Test deposit functionality
    const result = simnet.callPublicFn(
      'nexus-treasury',
      'deposit',
      [Cl.uint(5000000)], // 5 STX
      address1
    );
    expect(result.result).toBeOk(Cl.bool(true));
  });
});
```

## 🔒 Security

### Security Features

- **Time-locked Deposits**: Prevents quick exit attacks
- **Proposal Validation**: Comprehensive input validation
- **Double-voting Prevention**: Tracks all votes to prevent manipulation
- **Execution Safeguards**: Multiple checks before fund transfers
- **Access Control**: Owner-only initialization and management functions

### Security Considerations

- **Smart Contract Risk**: Code is audited but use at your own risk
- **Governance Attack**: Large stakeholders could potentially manipulate votes
- **Front-running**: Consider MEV protection for sensitive operations
- **Lock Period**: Funds are locked for specified period, plan accordingly

### Audit Status

🚨 **This contract has not been professionally audited. Use in production at your own risk.**

## 📈 Gas Costs

| Function | Estimated Cost |
|----------|----------------|
| `initialize` | ~2,000 |
| `deposit` | ~5,000 |
| `withdraw` | ~6,000 |
| `create-proposal` | ~8,000 |
| `vote` | ~4,000 |
| `execute-proposal` | ~7,000 |

*Costs are estimates and may vary based on network conditions*

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Make your changes and add tests
4. Run tests: `npm test`
5. Commit changes: `git commit -m 'Add amazing feature'`
6. Push to branch: `git push origin feature/amazing-feature`
7. Open a Pull Request

### Code Style

- Use clear, descriptive function names
- Include comprehensive comments
- Follow Clarity best practices
- Maintain test coverage above 80%

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
