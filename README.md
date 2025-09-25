# Brand Identity Smart Contract

A comprehensive IP registry smart contract for corporate brand identity and visual trademark management built on the Stacks blockchain using Clarity.

## Overview

The Brand Identity contract enables companies and organizations to register, manage, and transfer ownership of their brand identities and visual trademarks on the blockchain. It provides a decentralized registry system with built-in ownership verification, transfer mechanisms, and administrative controls.

## Features

- **Brand Registration**: Register unique brand identities with trademark and logo hash storage
- **Ownership Management**: Secure ownership tracking and verification
- **Transfer System**: Two-phase transfer process with expiration timeouts
- **Brand Updates**: Allow owners to update descriptions and logo hashes
- **Administrative Controls**: Contract owner can suspend brands when necessary
- **Name Uniqueness**: Prevents duplicate brand name registration
- **Event Logging**: Comprehensive event emissions for all major actions
- **Status Tracking**: Brand status management (active, suspended, transferred)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Brand Registry
- **Brand ID**: Unique identifier (uint)
- **Name**: ASCII string (max 64 characters)
- **Description**: UTF-8 string (max 256 characters)
- **Owner**: Principal address
- **Trademark Hash**: 32-byte buffer for trademark verification
- **Logo Hash**: Optional 32-byte buffer for logo verification
- **Timestamps**: Creation and last update block heights
- **Status**: Current brand status (active, suspended, transferred)

#### Transfer System
- **Two-phase transfers**: Request and acceptance mechanism
- **24-hour expiration**: Transfer requests expire after ~144 blocks
- **Security**: Only designated recipients can accept transfers

## Installation

### Prerequisites

1. [Clarinet CLI](https://docs.hiro.so/clarinet/) installed
2. [Stacks CLI](https://docs.hiro.so/get-started/command-line-interface) (optional, for deployment)
3. Node.js (for testing and interaction scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd brand-identity
```

2. Navigate to the contract directory:
```bash
cd brand-identity_contract
```

3. Install dependencies and verify setup:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a New Brand

```clarity
(contract-call? .brand-identity register-brand
    "MyBrand"
    u"A premium consumer electronics brand"
    0x1234567890abcdef1234567890abcdef12345678
    (some 0xfedcba0987654321fedcba0987654321fedcba09))
```

### Update Brand Information

```clarity
(contract-call? .brand-identity update-brand
    u1
    u"Updated brand description with new product lines"
    (some 0xnewlogohash1234567890abcdef12345678))
```

### Request Brand Transfer

```clarity
(contract-call? .brand-identity request-transfer
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Accept Brand Transfer

```clarity
(contract-call? .brand-identity accept-transfer u1)
```

### Query Brand Information

```clarity
(contract-call? .brand-identity get-brand u1)
(contract-call? .brand-identity get-brand-by-name "MyBrand")
(contract-call? .brand-identity is-brand-owner 'SP1234... u1)
```

## Contract Functions

### Public Functions

#### `register-brand`
Registers a new brand identity.
- **Parameters**: name, description, trademark-hash, logo-hash (optional)
- **Returns**: Brand ID on success
- **Access**: Any user
- **Validation**: Unique name requirement, non-empty name

#### `update-brand`
Updates brand description and logo hash.
- **Parameters**: brand-id, description, logo-hash (optional)
- **Returns**: Boolean success
- **Access**: Brand owner only
- **Validation**: Owner verification, brand existence

#### `request-transfer`
Initiates a brand ownership transfer.
- **Parameters**: brand-id, new-owner
- **Returns**: Boolean success
- **Access**: Brand owner only
- **Validation**: Owner verification, different recipient, brand existence

#### `accept-transfer`
Accepts a pending brand transfer.
- **Parameters**: brand-id
- **Returns**: Boolean success
- **Access**: Designated recipient only
- **Validation**: Valid transfer request, within expiration period

#### `suspend-brand`
Suspends a brand (administrative function).
- **Parameters**: brand-id
- **Returns**: Boolean success
- **Access**: Contract owner only
- **Validation**: Contract owner verification, brand existence

### Read-Only Functions

#### `get-brand`
Retrieves complete brand information by ID.
- **Parameters**: brand-id
- **Returns**: Brand details or none

#### `get-brand-by-name`
Retrieves brand information by name.
- **Parameters**: name
- **Returns**: Brand details or none

#### `is-brand-owner`
Checks if a principal owns a specific brand.
- **Parameters**: owner, brand-id
- **Returns**: Boolean

#### `get-transfer-request`
Retrieves pending transfer request details.
- **Parameters**: brand-id
- **Returns**: Transfer request details or none

#### `get-brand-counter`
Gets the current brand counter (total brands registered).
- **Returns**: Current counter value

#### `get-contract-owner`
Gets the contract owner address.
- **Returns**: Contract owner principal

#### `is-name-available`
Checks if a brand name is available for registration.
- **Parameters**: name
- **Returns**: Boolean

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Interact with functions in the console environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet first

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- **Owner-only functions**: Brand updates, transfer requests require ownership verification
- **Administrative functions**: Brand suspension restricted to contract owner
- **Transfer safety**: Two-phase transfer process prevents accidental transfers

### Data Integrity
- **Unique names**: Prevents brand name conflicts
- **Immutable trademarks**: Trademark hashes cannot be modified after registration
- **Status tracking**: Comprehensive status management with audit trail

### Best Practices
- **Hash verification**: Store trademark and logo hashes for content verification
- **Event logging**: All major actions emit events for transparency
- **Expiration handling**: Transfer requests automatically expire for security

### Known Limitations
- **No content validation**: Contract doesn't validate hash contents
- **Centralized suspension**: Contract owner has suspension authority
- **Block time dependency**: Transfer expiration based on block height (~10 minutes per block)

## Error Codes

- `u400`: Invalid input parameters
- `u401`: Unauthorized access attempt
- `u403`: Not the owner of the brand
- `u404`: Brand not found
- `u409`: Brand name already exists
- `u500`: Transfer operation failed

## License

This project is part of a blockchain-based IP registry system. Please ensure compliance with relevant intellectual property laws and regulations in your jurisdiction.

## Support

For technical support, contract audits, or deployment assistance, please refer to the Stacks documentation and community resources:

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Guide](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)