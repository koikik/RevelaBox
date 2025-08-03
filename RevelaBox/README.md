# RevelaBox Smart Contract

[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-purple)](https://stacks.co)
[![Clarity](https://img.shields.io/badge/Language-Clarity-blue)](https://clarity-lang.org)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A decentralized mystery box system built on the Stacks blockchain using Clarity smart contracts. Users can purchase mystery boxes of different tiers and reveal them to receive random STX rewards.

## 🎁 What is RevelaBox?

RevelaBox is a gamified DeFi experience that combines the excitement of mystery boxes with blockchain transparency. Users purchase sealed boxes at different price points and reveal them to receive random STX rewards. The system uses on-chain randomness to ensure fair and transparent reward distribution.

## ✨ Features

### Core Functionality
- **Multi-Tier Mystery Boxes**: Bronze, Silver, and Gold tiers with different risk/reward profiles
- **Transparent Randomness**: Uses block hash and transaction data for pseudo-random reward generation
- **Instant Rewards**: Immediate STX payouts upon box revelation
- **Comprehensive Statistics**: Track user activity and contract-wide metrics

### Box Tiers

| Tier | Price | Min Reward | Max Reward | Expected Return |
|------|-------|------------|------------|-----------------|
| 🥉 Bronze | 1 STX | 0.5 STX | 2 STX | 1.25 STX |
| 🥈 Silver | 5 STX | 2.5 STX | 10 STX | 6.25 STX |
| 🥇 Gold | 10 STX | 7.5 STX | 25 STX | 16.25 STX |

### User Features
- Purchase multiple boxes across different tiers
- Reveal boxes at any time after purchase
- View personal statistics and box history
- Track total spent and rewards earned

### Admin Features
- Create and modify box tiers
- Pause/unpause contract operations
- Withdraw contract funds
- Monitor system-wide statistics

## 🚀 Getting Started

### Prerequisites
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli)
- [Clarinet](https://github.com/hirosystems/clarinet) (recommended for development)
- STX tokens for purchasing boxes

### Installation

1. **Clone the contract** (or copy the contract code)
2. **Deploy to Stacks blockchain**:
   ```bash
   # Using Stacks CLI
   stx deploy_contract revelabox contract-file.clar --testnet
   
   # Using Clarinet
   clarinet deploy --testnet
   ```

### Quick Start

1. **Purchase a Box**:
   ```clarity
   (contract-call? .revelabox purchase-box u1) ;; Buy Bronze box
   ```

2. **Reveal Your Box**:
   ```clarity
   (contract-call? .revelabox reveal-box u1) ;; Reveal box ID 1
   ```

3. **Check Your Stats**:
   ```clarity
   (contract-call? .revelabox get-user-stats tx-sender)
   ```

## 📋 Contract Functions

### Public Functions

#### User Functions

**`purchase-box (tier-id uint)`**
- Purchase a mystery box of the specified tier
- Transfers STX from user to contract
- Returns the new box ID
- **Parameters**: `tier-id` - The tier of box to purchase (1=Bronze, 2=Silver, 3=Gold)
- **Returns**: `(response uint uint)` - Box ID on success

**`reveal-box (box-id uint)`**
- Reveal a purchased box to receive random reward
- Transfers reward STX to box owner
- Can only be called by box owner
- **Parameters**: `box-id` - ID of the box to reveal
- **Returns**: `(response uint uint)` - Reward amount on success

#### Admin Functions

**`set-box-tier (tier-id uint) (name string) (price uint) (min-reward uint) (max-reward uint) (active bool)`**
- Create or update a box tier
- Only callable by contract owner
- **Parameters**: Tier configuration details
- **Returns**: `(response bool uint)` - Success boolean

**`set-contract-paused (paused bool)`**
- Pause or unpause contract operations
- Only callable by contract owner
- **Parameters**: `paused` - True to pause, false to unpause
- **Returns**: `(response bool uint)` - Success boolean

**`withdraw-funds (amount uint)`**
- Withdraw STX from contract balance
- Only callable by contract owner
- **Parameters**: `amount` - Amount of STX to withdraw (in microSTX)
- **Returns**: `(response bool uint)` - Success boolean

### Read-Only Functions

**`get-box (box-id uint)`**
- Get information about a specific box
- **Returns**: Box data including owner, tier, revealed status, and reward

**`get-box-tier (tier-id uint)`**
- Get information about a box tier
- **Returns**: Tier data including name, price, and reward range

**`get-user-stats (user principal)`**
- Get statistics for a specific user
- **Returns**: User stats including boxes purchased/revealed and total spent/rewards

**`get-contract-stats ()`**
- Get overall contract statistics
- **Returns**: Contract-wide metrics and current state

**`is-box-owner (box-id uint) (user principal)`**
- Check if a user owns a specific box
- **Returns**: `bool` - True if user owns the box

**`get-contract-owner ()`**
- Get the contract owner address
- **Returns**: `principal` - Contract owner address

**`is-contract-paused ()`**
- Check if contract is currently paused
- **Returns**: `bool` - True if paused

## 🎯 Usage Examples

### Frontend Integration

```javascript
// Purchase a Silver box
const purchaseBox = async (tierID) => {
  const transaction = await openContractCall({
    contractAddress: 'YOUR_CONTRACT_ADDRESS',
    contractName: 'revelabox',
    functionName: 'purchase-box',
    functionArgs: [uintCV(tierID)],
    network: new StacksTestnet()
  });
  return transaction;
};

// Reveal a box
const revealBox = async (boxID) => {
  const transaction = await openContractCall({
    contractAddress: 'YOUR_CONTRACT_ADDRESS',
    contractName: 'revelabox',
    functionName: 'reveal-box',
    functionArgs: [uintCV(boxID)],
    network: new StacksTestnet()
  });
  return transaction;
};

// Get user statistics
const getUserStats = async (userAddress) => {
  const result = await callReadOnlyFunction({
    contractAddress: 'YOUR_CONTRACT_ADDRESS',
    contractName: 'revelabox',
    functionName: 'get-user-stats',
    functionArgs: [principalCV(userAddress)],
    network: new StacksTestnet()
  });
  return result;
};
```

### CLI Usage

```bash
# Purchase Bronze box
stx call_contract_func YOUR_ADDRESS revelabox purchase-box -e u1 --testnet

# Reveal box ID 1
stx call_contract_func YOUR_ADDRESS revelabox reveal-box -e u1 --testnet

# Check contract stats
stx call_read_only_func YOUR_ADDRESS revelabox get-contract-stats --testnet
```

## 🔒 Security Features

### Access Control
- **Owner-only functions**: Critical admin functions restricted to contract deployer
- **Ownership verification**: Users can only reveal boxes they own
- **Pause mechanism**: Emergency stop functionality for contract operations

### Input Validation
- **Tier validation**: Ensures only active tiers can be purchased
- **Balance checks**: Verifies sufficient STX balance before purchase
- **State validation**: Prevents double-revealing of boxes

### Randomness
- **Block hash entropy**: Uses recent block hashes for randomness
- **Multi-factor seeding**: Combines block data, transaction data, and box ID
- **Transparent algorithm**: All randomness generation is on-chain and auditable

## 📊 Economics

### Revenue Model
- **House Edge**: Contract retains difference between box prices and average rewards
- **Tier Profitability**: Higher tiers generally more favorable to users
- **Volume Incentives**: Bulk purchasing through multiple transactions

### Reward Distribution
- **Fair Probability**: All outcomes within tier range equally likely
- **Immediate Payout**: Rewards transferred instantly upon revelation
- **Transparent Odds**: All reward ranges publicly visible

## 🛠 Development

### Testing

```bash
# Run Clarinet tests
clarinet test

# Check contract syntax
clarinet check

# Console testing
clarinet console
```

### Local Development

1. **Setup Clarinet project**:
   ```bash
   clarinet new revelabox-project
   cd revelabox-project
   ```

2. **Add contract**:
   ```bash
   clarinet contract new revelabox
   # Copy contract code to contracts/revelabox.clar
   ```

3. **Test locally**:
   ```bash
   clarinet console
   ```

### Deployment

#### Testnet Deployment
```bash
# Using Clarinet
clarinet deploy --testnet

# Using Stacks CLI
stx deploy_contract revelabox contracts/revelabox.clar \
  --testnet \
  --broadcast
```

#### Mainnet Deployment
```bash
# Using Clarinet
clarinet deploy --mainnet

# Using Stacks CLI
stx deploy_contract revelabox contracts/revelabox.clar \
  --mainnet \
  --broadcast
```

## 🔧 Configuration

### Default Box Tiers
The contract initializes with three default tiers:

```clarity
;; Bronze Box: 1 STX → 0.5-2 STX
;; Silver Box: 5 STX → 2.5-10 STX  
;; Gold Box: 10 STX → 7.5-25 STX
```

### Customization
Contract owner can modify tiers using `set-box-tier`:

```clarity
;; Add Diamond tier
(contract-call? .revelabox set-box-tier 
  u4 
  "Diamond Box" 
  u50000000  ;; 50 STX
  u25000000  ;; Min: 25 STX
  u150000000 ;; Max: 150 STX
  true)
```

## 📈 Monitoring

### Key Metrics
- **Total boxes sold**: Overall platform usage
- **Revenue generated**: Total STX collected
- **Rewards distributed**: Total STX paid out
- **User engagement**: Active users and repeat purchases

### Analytics Queries

```clarity
;; Get contract performance
(contract-call? .revelabox get-contract-stats)

;; Monitor user activity
(contract-call? .revelabox get-user-stats 'SP1234...)

;; Check tier popularity
(contract-call? .revelabox get-box-tier u1)
```

## ⚠️ Important Notes

### Risks
- **Gambling Nature**: This is a game of chance with potential for loss
- **Smart Contract Risk**: Code bugs could result in loss of funds
- **Regulatory Risk**: Gambling regulations vary by jurisdiction

### Best Practices
- **Start Small**: Begin with Bronze boxes to understand the system
- **Set Limits**: Only invest what you can afford to lose
- **Understand Odds**: Review tier statistics before purchasing

### Limitations
- **Pseudo-randomness**: Uses deterministic blockchain data (not true randomness)
- **Gas Costs**: Each transaction requires STX for network fees
- **Timing**: Block confirmation times affect transaction speed

## 🤝 Contributing

### Bug Reports
1. Check existing issues
2. Create detailed bug report
3. Include transaction IDs and error messages

### Feature Requests
1. Describe the feature and use case
2. Consider security and economic implications
3. Provide implementation suggestions

### Pull Requests
1. Fork the repository
2. Create feature branch
3. Add tests for new functionality
4. Submit PR with detailed description