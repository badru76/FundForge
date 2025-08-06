# FundForge 🚀
### *Decentralized Crowdfunding with Guaranteed Returns*

FundForge is a revolutionary crowdfunding smart contract built on the Stacks blockchain that creates a unique investment opportunity where campaign creators can offer guaranteed returns to their backers. Unlike traditional crowdfunding platforms, FundForge operates on a one-creator-one-backer model with built-in reward mechanisms.

## ✨ Key Features

- **Guaranteed Returns**: Creators can set reward percentages for their backers
- **Transparent Funding**: All campaigns are publicly visible on the blockchain
- **Time-Based Rewards**: Rewards are locked until the campaign duration expires
- **Wallet Management**: Built-in wallet system for managing funds
- **State Tracking**: Complete campaign lifecycle management

## 🏗️ Contract Architecture

### Campaign Lifecycle

```
SEEKING → FUNDED → COMPLETED
```

1. **SEEKING**: Campaign is created and looking for a backer
2. **FUNDED**: A backer has invested in the campaign
3. **COMPLETED**: Creator has paid out rewards to the backer

### Data Structures

#### Campaign Map
```clarity
{
  creator: principal,
  backer: (optional principal),
  target-amount: uint,
  reward-percentage: uint,
  duration: uint,
  launch-block: (optional uint),
  state: (string-ascii 20)
}
```

#### Creator Wallets
Simple mapping of principals to their wallet balances for internal fund management.

## 🚀 Getting Started

### Prerequisites

- Stacks blockchain environment
- Clarity development tools
- STX tokens for transactions

### Deployment

1. Deploy the contract to your Stacks network
2. The contract initializes with a campaign counter at 0
3. Users can immediately start creating campaigns

## 📖 Function Reference

### Public Functions

#### `launch-campaign`
Creates a new crowdfunding campaign.

```clarity
(launch-campaign (target-amount uint) (reward-percentage uint) (duration uint))
```

**Parameters:**
- `target-amount`: Amount of STX needed for the campaign
- `reward-percentage`: Percentage reward offered to backers (e.g., 10 = 10%)
- `duration`: Campaign duration in blocks

**Returns:** `(ok campaign-id)` on success

**Example:**
```clarity
(contract-call? .fundforge launch-campaign u1000 u15 u1440) ;; 1000 STX, 15% reward, ~10 days
```

#### `back-campaign`
Back an existing campaign with the full target amount.

```clarity
(back-campaign (campaign-id uint))
```

**Parameters:**
- `campaign-id`: ID of the campaign to back

**Requirements:**
- Campaign must be in "SEEKING" state
- Campaign must not already have a backer
- Backer must have sufficient funds in their wallet

**Returns:** `(ok true)` on success

#### `claim-rewards`
Creator claims rewards after campaign duration expires.

```clarity
(claim-rewards (campaign-id uint))
```

**Parameters:**
- `campaign-id`: ID of the campaign

**Requirements:**
- Must be called by the campaign creator
- Campaign must be in "FUNDED" state
- Duration must have expired
- Creator must have sufficient funds for rewards

**Returns:** `(ok true)` on success

### Read-Only Functions

#### `get-campaign`
Retrieve campaign details.

```clarity
(get-campaign (campaign-id uint))
```

**Returns:** Campaign data or `none` if not found

#### `get-wallet-balance`
Check a user's wallet balance.

```clarity
(get-wallet-balance (user principal))
```

**Returns:** User's current balance in the contract

## 💡 Usage Examples

### Creating a Campaign
```clarity
;; Create a campaign seeking 5000 STX with 20% reward over 30 days
(contract-call? .fundforge launch-campaign u5000 u20 u4320)
```

### Backing a Campaign
```clarity
;; Back campaign #1 (requires 5000 STX in wallet)
(contract-call? .fundforge back-campaign u1)
```

### Claiming Rewards
```clarity
;; Creator claims rewards after 30 days
(contract-call? .fundforge claim-rewards u1)
;; Backer receives: 5000 + (5000 * 20 / 100) = 6000 STX
```

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u200 | `ERR-UNAUTHORIZED-ACCESS` | Only campaign creator can perform this action |
| u201 | `ERR-CAMPAIGN-ALREADY-BACKED` | Campaign already has a backer |
| u202 | `ERR-WALLET-INSUFFICIENT` | Insufficient funds in wallet |
| u203 | `ERR-CAMPAIGN-INACTIVE` | Campaign doesn't exist or is not in correct state |
| u204 | `ERR-FUNDING-PERIOD-ACTIVE` | Campaign duration hasn't expired yet |

## 🔐 Security Considerations

### Validated Checks
- ✅ Authorization verification for sensitive functions
- ✅ State transition validation
- ✅ Sufficient balance checks
- ✅ Time-based constraints

### Important Notes
- **One Backer Per Campaign**: Each campaign can only have one backer
- **Full Funding Required**: Backers must provide the entire target amount
- **Reward Guarantee**: Creators must have sufficient funds to pay rewards
- **Time-Locked Rewards**: Rewards can only be claimed after duration expires

## 🛠️ Development

### Testing Scenarios

1. **Happy Path**: Create → Back → Wait → Claim Rewards
2. **Insufficient Funds**: Attempt to back without enough balance
3. **Unauthorized Access**: Non-creator trying to claim rewards
4. **Early Claim**: Attempting to claim before duration expires
5. **Double Backing**: Multiple users trying to back same campaign

### Integration Tips

- Always check campaign state before operations
- Validate user balances before transactions
- Handle error cases gracefully in your dApp
- Monitor block height for time-based operations

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request
