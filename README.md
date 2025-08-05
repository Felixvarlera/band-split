# Band Split - Music Royalty Distribution Smart Contract

A Clarity smart contract for the Stacks blockchain that automatically distributes NFT royalties among music band members based on predefined percentages.

## Overview

Band Split solves the problem of fair and transparent royalty distribution in the music industry. Instead of manual calculations and payments, this smart contract automatically splits incoming royalties among band members according to their agreed-upon percentages.

## Features

- **Automated Distribution**: Instantly split royalties among all active band members
- **Flexible Percentages**: Set custom royalty percentages for each member
- **Member Management**: Add, update, or deactivate band members
- **Earnings Tracking**: Monitor total earnings for each member
- **Security**: Owner-only controls with comprehensive error handling
- **Gas Efficient**: Optimized for low transaction costs

## Contract Functions

### Setup Functions

#### `initialize-band`
```clarity
(initialize-band (name (string-ascii 50)))
```
Initialize the band with a name. Only callable by contract owner.

#### `add-member`
```clarity
(add-member (member principal) (name (string-ascii 30)) (percentage uint))
```
Add a new band member with their royalty percentage (1-100%). Only callable by contract owner.

### Management Functions

#### `update-member-percentage`
```clarity
(update-member-percentage (member principal) (new-percentage uint))
```
Update a member's royalty percentage. Only callable by contract owner.

#### `deactivate-member`
```clarity
(deactivate-member (member principal))
```
Deactivate a member (they won't receive future royalties but keep their history). Only callable by contract owner.

### Royalty Functions

#### `receive-royalty`
```clarity
(receive-royalty)
```
Send STX to the contract as royalty payment. Anyone can call this function.

#### `distribute-royalties`
```clarity
(distribute-royalties)
```
Distribute all accumulated royalties to active band members based on their percentages. Anyone can call this function.

### Query Functions

#### `get-band-info`
```clarity
(get-band-info)
```
Returns band name, total members, and contract balance.

#### `get-member-info`
```clarity
(get-member-info (member principal))
```
Returns member details including name, percentage, total earnings, and active status.

#### `is-band-member`
```clarity
(is-band-member (member principal))
```
Check if an address is a registered band member.

## Usage Example

### 1. Deploy and Initialize
```clarity
;; Deploy the contract
;; Initialize with band name
(contract-call? .band-split initialize-band "The Blockchain Band")
```

### 2. Add Band Members
```clarity
;; Add lead vocalist (40% share)
(contract-call? .band-split add-member 'SP1ALICE "Alice" u40)

;; Add guitarist (30% share)
(contract-call? .band-split add-member 'SP2BOB "Bob" u30)

;; Add drummer (20% share)
(contract-call? .band-split add-member 'SP3CHARLIE "Charlie" u20)

;; Add bassist (10% share)
(contract-call? .band-split add-member 'SP4DAVE "Dave" u10)
```

### 3. Receive and Distribute Royalties
```clarity
;; Someone sends royalties to the contract
(contract-call? .band-split receive-royalty)

;; Distribute accumulated royalties
(contract-call? .band-split distribute-royalties)
```

### 4. Check Member Earnings
```clarity
;; View Alice's earnings
(contract-call? .band-split get-member-info 'SP1ALICE)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller is not authorized for this action |
| u101 | ERR-INVALID-PERCENTAGE | Percentage must be between 1-100 |
| u102 | ERR-MEMBER-NOT-FOUND | Member address not found |
| u103 | ERR-INSUFFICIENT-BALANCE | Not enough balance for operation |
| u104 | ERR-DISTRIBUTION-FAILED | Distribution process failed |
| u105 | ERR-ALREADY-MEMBER | Address is already a band member |

## Technical Specifications

- **Blockchain**: Stacks (STX)
- **Language**: Clarity
- **Maximum Members**: 10
- **Percentage Range**: 1-100%
- **Currency**: STX tokens

## Security Features

- **Owner Controls**: Only contract deployer can manage band members
- **Input Validation**: All inputs are validated before processing
- **Error Handling**: Comprehensive error codes for all failure scenarios
- **Balance Protection**: Contract prevents overdrafts and invalid transfers

## Gas Optimization

The contract uses efficient patterns to minimize transaction costs:
- Fold operations instead of recursion
- Minimal storage operations
- Batch processing for distributions

## Integration

### Frontend Integration
```javascript
// Example using Stacks.js
import { makeContractCall } from '@stacks/transactions';

const addMemberTx = await makeContractCall({
  contractAddress: 'YOUR_CONTRACT_ADDRESS',
  contractName: 'band-split',
  functionName: 'add-member',
  functionArgs: [
    principalCV('SP1MEMBER'),
    stringAsciiCV('Alice'),
    uintCV(40)
  ],
  // ... other transaction options
});
```

### NFT Marketplace Integration
```clarity
;; Example: Automatic royalty payment from NFT sale
(define-public (buy-nft (nft-id uint) (price uint))
  (let ((royalty-amount (/ (* price u5) u100))) ;; 5% royalty
    ;; Transfer NFT to buyer
    (try! (nft-transfer? my-nft nft-id seller buyer))
    
    ;; Send royalty to band split contract
    (try! (contract-call? .band-split receive-royalty))
    
    (ok true)
  )
)
```

## Best Practices

1. **Percentage Validation**: Always ensure total percentages don't exceed 100%
2. **Regular Distribution**: Distribute royalties regularly to keep gas costs manageable
3. **Member Communication**: Coordinate with band members before making changes
4. **Backup Plans**: Keep emergency withdrawal available for contract owner

## Deployment

1. Deploy the contract to Stacks blockchain
2. Initialize with your band name
3. Add all band members with agreed percentages
4. Test with small amounts first
5. Integrate with your NFT or music platform

## Support

For questions or issues:
- Review error codes for common problems
- Check that percentages are valid (1-100)
- Ensure sufficient STX balance for operations
- Verify member addresses are correct

## License

This contract is provided as-is for educational and commercial use. Please review and audit before production deployment.