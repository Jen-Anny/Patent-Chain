# Patent Chain - Fractional IP Ownership Smart Contract

## Overview

Patent Chain is a revolutionary smart contract built on the Stacks blockchain that enables fractional ownership of intellectual property assets with automated licensing and reputation management. This system allows patent holders to tokenize their intellectual property, sell fractional ownership, and automatically distribute licensing revenue to stakeholders.

## Key Features

### 🎯 Core Functionality
- **Fractional IP Ownership**: Split patent ownership into shares that can be traded
- **Automated Licensing**: Purchase licenses with automatic payment processing
- **Revenue Distribution**: Automatic distribution of licensing fees to patent owners
- **Reputation System**: Track user activity and build on-chain reputation scores
- **Time-based Licenses**: Configurable license duration with automatic expiration

### 🔒 Security Features
- Comprehensive input validation
- Authorization checks for sensitive operations
- Safe arithmetic operations
- Protected admin functions
- Error handling with descriptive error codes

## Contract Architecture

### Data Structures

#### Patents
Each patent contains:
- Title and description
- Creator information
- Total shares and ownership distribution
- Licensing price per share
- Creation timestamp and activity status

#### Ownership
- Tracks fractional ownership of patents
- Supports multiple owners per patent
- Enables share transfers between users

#### Licenses
- Time-bounded usage rights
- Configurable share amounts
- Automatic expiration handling
- Revenue tracking

#### Reputation System
- User activity metrics
- Dynamic scoring algorithm
- Platform participation tracking
- Historical data preservation

## Function Reference

### Read-Only Functions

#### `get-patent (patent-id)`
Returns patent information including title, creator, shares, and pricing.

#### `get-ownership (patent-id owner)`
Returns the number of shares owned by a specific user for a patent.

#### `get-license (license-id)`
Returns license details including duration, shares, and payment information.

#### `get-reputation (user)`
Returns comprehensive reputation data for a user including:
- Patents created
- Licenses purchased
- Revenue earned
- Reputation score

#### `is-license-valid (license-id)`
Checks if a license is currently active and not expired.

#### `calculate-reputation-score (user)`
Calculates current reputation score based on user activity.

### Public Functions

#### `register-patent (title description total-shares license-price-per-share)`
Creates a new patent entry with fractional ownership structure.

**Parameters:**
- `title`: Patent title (max 256 characters)
- `description`: Patent description (max 512 characters) 
- `total-shares`: Total number of ownership shares
- `license-price-per-share`: Cost per share for licensing

**Returns:** Patent ID

#### `transfer-shares (patent-id recipient shares)`
Transfers ownership shares between users.

**Parameters:**
- `patent-id`: Target patent identifier
- `recipient`: Receiving user's address
- `shares`: Number of shares to transfer

#### `purchase-license (patent-id shares-to-license duration-blocks)`
Purchases a license for specific patent shares.

**Parameters:**
- `patent-id`: Target patent identifier
- `shares-to-license`: Number of shares to license
- `duration-blocks`: License duration in blockchain blocks

**Returns:** License ID

#### `claim-revenue (patent-id)`
Allows patent owners to claim their share of licensing revenue.

**Parameters:**
- `patent-id`: Target patent identifier

**Returns:** Amount claimed

#### `deactivate-license (license-id)`
Deactivates a license (by licensee or after expiration).

#### `set-platform-fee (new-fee-percentage)`
Admin function to adjust platform fees (max 10%).

## Getting Started

### Prerequisites
- Stacks blockchain testnet/mainnet access
- Clarinet CLI for development and testing
- STX tokens for transactions

### Deployment

1. **Clone and Setup**
   ```bash
   git clone <repository-url>
   cd patent-chain
   npm install
   ```

2. **Compile Contract**
   ```bash
   clarinet check
   ```

3. **Run Tests**
   ```bash
   npm test
   ```

4. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

### Usage Examples

#### Registering a Patent
```clarity
(contract-call? .patent-chain register-patent 
  "AI Image Recognition System"
  "Advanced machine learning system for image classification"
  u1000    ;; 1000 total shares
  u50000   ;; 50,000 microSTX per share
)
```

#### Purchasing a License
```clarity
(contract-call? .patent-chain purchase-license
  u1        ;; Patent ID
  u100      ;; License 100 shares
  u144000   ;; Duration: ~100 days (144 blocks/day)
)
```

#### Transferring Shares
```clarity
(contract-call? .patent-chain transfer-shares
  u1                              ;; Patent ID
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; Recipient
  u250                            ;; Transfer 250 shares
)
```

## Economic Model

### Revenue Distribution
- Platform fee: 2.5% (configurable)
- Patent owners: 97.5% distributed proportionally to ownership shares
- Automatic distribution upon license purchase

### Reputation Scoring
Base score: 1000 points
- +50 points per patent created
- +25 points per license purchased
- +1 point per 1M microSTX revenue earned

### Cost Structure
- Patent registration: Gas fees only
- Share transfers: Gas fees only
- License purchases: License fee + gas fees
- Revenue claims: Gas fees only

## API Integration

### Web3 Integration Example
```javascript
import { openContractCall } from '@stacks/connect';

const purchaseLicense = async () => {
  await openContractCall({
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'patent-chain',
    functionName: 'purchase-license',
    functionArgs: [uintCV(1), uintCV(100), uintCV(144000)],
  });
};
```

## Error Codes

| Code | Description |
|------|-------------|
| u100 | Not authorized |
| u101 | Patent not found |
| u102 | Insufficient funds |
| u103 | Invalid percentage |
| u104 | Patent already exists |
| u105 | License not found |
| u106 | License expired |
| u107 | Insufficient shares |
| u108 | Invalid duration |

## Testing

The contract includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- --testNamePattern="patent-registration"

# Generate coverage report
npm run test:coverage
```

## Governance and Upgrades

### Platform Parameters
- Platform fee percentage (adjustable by contract owner)
- Maximum license duration limits
- Minimum share requirements

### Future Enhancements
- Multi-signature patent ownership
- Automated royalty splits
- Cross-chain licensing
- Oracle integration for market pricing

## Security Considerations

### Best Practices Implemented
- Input validation on all user inputs
- Overflow protection in arithmetic operations
- Access control for administrative functions
- Safe token transfers with error handling

### Audit Recommendations
- Regular security audits recommended
- Monitor for unusual transaction patterns
- Implement emergency pause functionality for mainnet deployment

## Contributing

### Development Setup
1. Fork the repository
2. Create feature branch
3. Write tests for new functionality
4. Submit pull request with detailed description

### Code Standards
- Follow Clarity best practices
- Include comprehensive test coverage
- Document all public functions
- Use descriptive variable names

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

### Documentation
- [Stacks Documentation](https://docs.stacks.co)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Contract API Reference](#function-reference)

### Community
- Discord: [Stacks Community](https://discord.gg/stacks)
- GitHub Issues: [Report bugs or request features](https://github.com/your-repo/issues)
- Email: support@patentchain.io

## Roadmap

### Phase 1 (Current)
- ✅ Core fractional ownership
- ✅ Automated licensing
- ✅ Basic reputation system

### Phase 2 (Q2 2024)
- [ ] Advanced reputation features
- [ ] Multi-patent portfolios
- [ ] Enhanced revenue analytics

### Phase 3 (Q3 2024)
- [ ] Cross-chain compatibility
- [ ] Mobile application
- [ ] Enterprise features
