# 🍊 OrangeVault - DeFi Yield Optimizer

**Automated sBTC yield optimization across Zest and Granite protocols on Stacks blockchain**

## Overview

OrangeVault is a smart contract-based DeFi yield optimizer that automatically rebalances sBTC (Stacks Bitcoin) positions across multiple lending protocols to maximize user returns. The system continuously monitors yield rates from Zest Protocol and Granite Protocol, automatically moving funds to the highest-yielding opportunity.

## 🎯 Project Goals

- **Target Yield Improvement**: 10% yield enhancement across 20+ test scenarios
- **Automated Rebalancing**: Real-time protocol switching based on yield differentials
- **Security First**: Robust error handling and owner-only administrative functions
- **MVP Timeline**: 2 months for full deployment-ready system

## 🏗️ Architecture

### Core Components

1. **Yield Optimizer Contract** (`contracts/yield-optimizer.clar`)
   - Protocol trait definitions for standardized interactions
   - Yield rate monitoring and comparison logic  
   - User balance tracking and deposit/withdrawal functions
   - Automated protocol selection based on optimal yields

2. **Protocol Integrations**
   - **Zest Protocol**: Open-source Bitcoin lending on Stacks
   - **Granite Protocol**: DeFi lending platform integration

3. **Frontend Interface** (Coming in Build #5)
   - React-based user interface
   - Stacks.js wallet integration
   - Real-time yield monitoring dashboard

## 🔧 Technical Stack

- **Smart Contracts**: Clarity language on Stacks blockchain
- **Development**: Clarinet CLI for local testing and deployment
- **Frontend**: React + Stacks.js
- **Testing**: Clarinet test framework with TypeScript
- **Deployment**: Stacks mainnet/testnet

## 🚀 Current Features (Build #2)

### Smart Contract Functions

#### Public Functions
- `initialize()` - Initialize contract (owner only)
- `set-protocol-address(protocol, address)` - Configure protocol addresses
- `update-zest-yield(new-yield)` - Update Zest protocol yield rates
- `deposit(amount)` - Deposit sBTC tokens

#### Read-Only Functions  
- `get-user-balance(user)` - Check individual user balance
- `get-total-deposited()` - Total platform liquidity
- `get-protocol-yields()` - Current yield rates for all protocols
- `get-optimal-protocol()` - Currently selected optimal protocol
- `get-zest-yield-data()` - Detailed Zest protocol information

#### Private Functions
- `update-optimal-protocol()` - Internal logic for protocol selection

### Protocol Features
- **Yield Comparison**: Automatic comparison between Zest and Granite rates
- **Protocol Management**: Dynamic protocol address configuration
- **Balance Tracking**: Individual and aggregate balance monitoring
- **Access Control**: Owner-only administrative functions

## 📊 Development Roadmap

| Build | Status | Description |
|-------|--------|-------------|
| #1 | ✅ Complete | Project setup and basic contract skeleton |
| #2 | 🟡 Current | Zest protocol integration and yield queries |
| #3 | 📋 Planned | Granite protocol integration and comparison logic |
| #4 | 📋 Planned | Auto-rebalancing functionality and comprehensive testing |
| #5 | 📋 Planned | React frontend setup and wallet integration |
| #6 | 📋 Planned | Frontend-contract integration and user interface |
| #7 | 📋 Planned | Final testing, security audit, and deployment prep |

## 🔒 Security Features

- **Owner-only Controls**: Administrative functions restricted to contract deployer
- **Input Validation**: Amount and protocol validation on all transactions
- **Error Handling**: Comprehensive error codes and validation
- **Protocol Verification**: Whitelist-based protocol address management

### Error Codes
- `u100`: Unauthorized access attempt
- `u101`: Insufficient balance for operation
- `u102`: Protocol interaction error
- `u103`: Invalid protocol specified

## 🛠️ Development Setup

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git for version control

### Local Development
```bash
# Clone and enter project
git clone <repository-url>
cd orange-vault

# Check contract syntax
clarinet check

# Run tests
npm install
npm test

# Deploy to local testnet
clarinet console
```

### Project Structure
```
orange-vault/
├── contracts/
│   └── yield-optimizer.clar     # Main optimizer contract
├── tests/
│   └── yield-optimizer.test.ts  # TypeScript test suite
├── settings/
│   ├── Devnet.toml             # Development network config
│   ├── Testnet.toml            # Testnet deployment config
│   └── Mainnet.toml            # Production deployment config
├── Clarinet.toml               # Project configuration
├── package.json                # Node.js dependencies
└── README.md                   # This documentation
```

## 🧪 Testing Strategy

### Test Coverage Goals
- **20 User Scenarios**: Different deposit amounts, timing, and market conditions
- **Protocol Switching**: Automated rebalancing under various yield conditions
- **Error Handling**: Edge cases and invalid input handling
- **Gas Optimization**: Transaction cost analysis and optimization

### Planned Test Scenarios
1. Basic deposit/withdrawal operations
2. Yield rate updates and protocol switching
3. Multi-user concurrent operations
4. Protocol address management
5. Edge cases and error conditions

## 📈 Yield Optimization Logic

### Current Implementation
- **Simple Comparison**: Direct yield rate comparison between protocols
- **Automatic Selection**: Highest yield protocol automatically selected
- **Update Triggers**: Manual yield updates trigger rebalancing logic

### Future Enhancements (Builds #3-4)
- **Automated Yield Fetching**: Direct protocol queries
- **Rebalancing Thresholds**: Minimum yield differential requirements
- **Gas Cost Optimization**: Factor transaction costs into rebalancing decisions
- **Time-weighted Returns**: Historical performance analysis

## 🤝 Contributing

This is currently in active MVP development. The project follows a structured build approach with specific milestones and testing requirements.

### Development Process
1. Each build focuses on specific functionality
2. All changes must pass `clarinet check` compilation
3. Test coverage required for new features
4. Documentation updates with each build

## 📝 License

[License information to be added in final build]

## 🔗 Resources

- [Stacks Blockchain Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Development Tool](https://github.com/hirosystems/clarinet)
- [Zest Protocol Documentation](https://docs.zestprotocol.com/)
- [Stacks.js Library](https://docs.hiro.so/stacksjs)

---

**Current Build**: #2 - Zest Protocol Integration  
**Next Milestone**: Granite protocol integration and yield comparison  
**Target MVP Completion**: [Target Date]