# Token Airdrop Distribution System

A comprehensive smart contract system for managing cryptocurrency token airdrops to pre-approved recipients with administrative controls and security features.

## Overview

This smart contract provides a secure and efficient platform for distributing tokens through an airdrop mechanism. It includes advanced features such as multi-tier reward systems, administrative controls, batch processing capabilities, and comprehensive audit trails.

## Core Features

- **Secure Whitelist Management**: Control eligible token recipients through a managed registry
- **One-Time Token Claiming**: Prevent duplicate claims with built-in protection mechanisms
- **Administrative Controls**: Pause/resume distribution capabilities for emergency management
- **Multi-Tier Reward System**: Customizable reward amounts based on recipient tiers (Bronze, Silver, Gold, Platinum)
- **Automatic Token Recovery**: Reclaim unclaimed tokens after configurable time periods
- **Batch Processing**: Efficient whitelist management through bulk operations
- **Comprehensive Logging**: Complete event logging and audit trail capabilities
- **Mathematical Safety**: Overflow protection and safety checks throughout

## Token Information

- **Token Name**: airdrop-reward-token
- **Total Supply**: 1,000,000,000 tokens
- **Decimals**: 6 (standard Stacks token format)

## Tier System

The contract supports a four-tier reward system:

- **Bronze Tier (1)**: Default tier, configurable reward amount
- **Silver Tier (2)**: Enhanced reward amount
- **Gold Tier (3)**: Premium reward amount  
- **Platinum Tier (4)**: Maximum reward amount

## Contract Variables

### Core Configuration
- `contract-administrator`: Principal address with administrative privileges
- `is-distribution-enabled`: Boolean flag controlling distribution status
- `individual-reward-amount`: Base reward amount (default: 100 tokens)
- `token-lockup-period-blocks`: Time period before unclaimed tokens can be reclaimed (default: 10,000 blocks)

### Tier System Configuration
- `tier-system-enabled`: Boolean flag for tier system activation
- `bronze-tier-reward`: Reward amount for Bronze tier (default: 100 tokens)
- `silver-tier-reward`: Reward amount for Silver tier (default: 250 tokens)
- `gold-tier-reward`: Reward amount for Gold tier (default: 500 tokens)
- `platinum-tier-reward`: Reward amount for Platinum tier (default: 1,000 tokens)

## Error Codes

- `u100`: ERR-UNAUTHORIZED-ACCESS - Caller lacks administrative privileges
- `u101`: ERR-DUPLICATE-CLAIM-ATTEMPT - Recipient has already claimed tokens
- `u102`: ERR-RECIPIENT-NOT-ELIGIBLE - Address not in eligible recipients registry
- `u103`: ERR-INSUFFICIENT-TOKEN-BALANCE - Not enough tokens available for distribution
- `u104`: ERR-DISTRIBUTION-CURRENTLY-PAUSED - Token distribution is temporarily disabled
- `u105`: ERR-INVALID-REWARD-AMOUNT - Provided reward amount is invalid
- `u106`: ERR-PREMATURE-RECLAIM-ATTEMPT - Lockup period has not expired
- `u107`: ERR-RECIPIENT-ALREADY-WHITELISTED - Address already exists in registry
- `u108`: ERR-INVALID-TIME-PERIOD - Invalid time period specified
- `u109`: ERR-MATHEMATICAL-OVERFLOW-DETECTED - Arithmetic overflow prevention
- `u110`: ERR-ZERO-AMOUNT-PROVIDED - Zero amount specified where positive value required
- `u111`: ERR-TOKEN-MINTING-FAILURE - Token minting operation failed
- `u112`: ERR-INVALID-PRINCIPAL-ADDRESS - Invalid or restricted principal address
- `u113`: ERR-INVALID-TIER-LEVEL - Tier level outside valid range
- `u114`: ERR-TIER-ALREADY-SET - Tier already assigned to recipient

## Administrative Functions

### Ownership Management
- `transfer-administrative-control(new-administrator-address)`: Transfer contract ownership
- `get-current-administrator()`: Query current administrator

### Distribution Control
- `toggle-distribution-status()`: Enable/disable token distribution
- `get-distribution-status()`: Check current distribution status

### Tier System Management
- `toggle-tier-system()`: Enable/disable tier-based rewards
- `configure-tier-rewards(bronze, silver, gold, platinum)`: Set tier-specific reward amounts
- `get-tier-system-status()`: Check tier system status
- `get-tier-reward-amounts()`: Get all tier reward amounts

### Recipient Management
- `register-eligible-recipient(recipient-address)`: Add single recipient to whitelist
- `register-recipient-with-tier(recipient-address, tier-level)`: Add recipient with specific tier
- `register-multiple-recipients(recipient-list)`: Batch register recipients
- `register-recipients-with-tiers(recipient-tier-list)`: Batch register with tier assignments
- `update-recipient-tier(recipient-address, new-tier-level)`: Update recipient's tier
- `remove-recipient-eligibility(recipient-address)`: Remove recipient from whitelist

### Configuration Management
- `update-individual-reward-amount(new-amount)`: Modify base reward amount
- `configure-lockup-duration(new-period)`: Set token lockup period

### Token Recovery
- `reclaim-remaining-tokens(destination-address)`: Reclaim unclaimed tokens after lockup

## Public Functions

### Token Claiming
- `claim-airdrop-tokens()`: Claim allocated tokens (one-time per recipient)

## Read-Only Functions

### Recipient Information
- `check-recipient-eligibility(recipient-address)`: Verify eligibility status
- `get-recipient-tier(recipient-address)`: Get recipient's tier level
- `get-recipient-potential-reward(recipient-address)`: Get potential reward amount
- `verify-claim-status(recipient-address)`: Check if tokens have been claimed
- `get-claimed-token-amount(recipient-address)`: Get amount already claimed

### Contract Statistics
- `get-cumulative-distribution-total()`: Total tokens distributed
- `get-current-reward-amount()`: Current base reward amount
- `get-configured-lockup-period()`: Current lockup period
- `get-deployment-block-height()`: Contract deployment block

### Audit Functions
- `retrieve-event-details(event-id)`: Get specific event log entry

## Usage Examples

### For Administrators

1. **Register eligible recipients**:
   ```clarity
   (contract-call? .airdrop-contract register-eligible-recipient 'SP1ABC...)
   ```

2. **Register recipient with tier**:
   ```clarity
   (contract-call? .airdrop-contract register-recipient-with-tier 'SP1ABC... u3)
   ```

3. **Enable tier system and configure rewards**:
   ```clarity
   (contract-call? .airdrop-contract toggle-tier-system)
   (contract-call? .airdrop-contract configure-tier-rewards u100 u250 u500 u1000)
   ```

4. **Pause distribution in emergency**:
   ```clarity
   (contract-call? .airdrop-contract toggle-distribution-status)
   ```

### For Recipients

1. **Check eligibility**:
   ```clarity
   (contract-call? .airdrop-contract check-recipient-eligibility tx-sender)
   ```

2. **Claim tokens**:
   ```clarity
   (contract-call? .airdrop-contract claim-airdrop-tokens)
   ```

## Security Features

- **Access Control**: Administrative functions protected by caller verification
- **Duplicate Prevention**: One-time claiming mechanism prevents double-spending
- **Mathematical Safety**: Overflow protection in all arithmetic operations
- **Principal Validation**: Input validation for all address parameters
- **Audit Trail**: Comprehensive event logging for all contract interactions

## Deployment Notes

1. The contract automatically mints 1 billion tokens to the deployer upon initialization
2. The deployer becomes the initial contract administrator
3. Distribution is enabled by default upon deployment
4. Tier system is disabled by default and must be explicitly activated

## Best Practices

- Always verify recipient eligibility before adding to whitelist
- Configure appropriate lockup periods based on distribution timeline
- Monitor total distribution amounts to prevent over-allocation
- Use batch functions for efficient large-scale recipient management
- Regularly review event logs for audit purposes
- Test tier configurations before enabling tier system

## Integration

This contract can be integrated with:
- Frontend applications for recipient management
- Analytics dashboards for distribution monitoring  
- Automated systems for batch processing
- Audit systems for compliance tracking