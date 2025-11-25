# WorldChain

A decentralized registry for tokenized ownership claims of metaverse environments and virtual world designs on the Stacks blockchain.

## Description

WorldChain is a smart contract that enables users to register, manage, and trade ownership claims for virtual world designs and metaverse environments. Built on the Stacks blockchain using Clarity, it provides a secure and transparent system for creators to establish provable ownership of their virtual world designs through NFT technology.

## Features

- **NFT-Based Ownership**: Each virtual world design is represented as a unique non-fungible token
- **Comprehensive Metadata Storage**: Store world name, description, type, creator information, and metadata URIs
- **Built-in Marketplace**: List worlds for sale and purchase directly through the contract
- **Ownership Transfer**: Transfer world ownership between principals
- **Metadata Updates**: World owners can update metadata while maintaining provenance
- **Platform Fee System**: Configurable platform fees with a maximum cap of 10%
- **Creator Tracking**: Track the number of worlds created by each user
- **Transparent History**: All ownership changes are recorded on the blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Token Standard**: Non-Fungible Token (NFT)
- **Contract Name**: WorldChain
- **Version**: 1.0.0

### Contract Constants

- `contract-owner`: The deployer of the contract (immutable)
- `platform-fee-percentage`: Default 2.5% (250 basis points out of 10,000)

### Data Structures

**Virtual World NFT**
```clarity
(define-non-fungible-token virtual-world uint)
```

**World Metadata**
- Name: ASCII string, max 100 characters
- Description: UTF-8 string, max 500 characters
- World Type: ASCII string, max 50 characters
- Creator: Principal address
- Created At: Block height
- Metadata URI: ASCII string, max 256 characters

**Marketplace Listing**
- Price: uint (in microSTX)
- Seller: Principal address

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) - For mainnet/testnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd WorldChain
```

2. Install dependencies:
```bash
cd WorldChain_contract
npm install
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Registering a Virtual World

```clarity
(contract-call? .WorldChain register-world
  "Cyber City Alpha"
  u"A futuristic cyberpunk metropolis with neon-lit streets and towering skyscrapers"
  "urban-cyberpunk"
  "ipfs://QmXxxx...")
```

Returns the newly created world ID on success.

### Transferring World Ownership

```clarity
(contract-call? .WorldChain transfer-world
  u1
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

### Listing a World for Sale

```clarity
(contract-call? .WorldChain list-world-for-sale
  u1
  u100000000) ;; 100 STX in microSTX
```

### Purchasing a Listed World

```clarity
(contract-call? .WorldChain buy-world u1)
```

The contract automatically:
- Transfers payment to the seller (minus platform fee)
- Transfers platform fee to contract owner
- Transfers NFT ownership to buyer
- Removes the listing

### Updating World Metadata

```clarity
(contract-call? .WorldChain update-world-metadata
  u1
  "Cyber City Alpha v2"
  u"Updated with new districts and enhanced infrastructure"
  "ipfs://QmYyyy...")
```

### Removing a Listing

```clarity
(contract-call? .WorldChain unlist-world u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-world`
Registers a new virtual world design and mints an NFT to the creator.

**Parameters:**
- `name` (string-ascii 100): World name
- `description` (string-utf8 500): World description
- `world-type` (string-ascii 50): Category/type of world
- `metadata-uri` (string-ascii 256): URI pointing to additional metadata (e.g., IPFS)

**Returns:** `(response uint uint)` - World ID on success

**Errors:**
- `u108`: Invalid metadata (empty name or URI)

#### `transfer-world`
Transfers world ownership to another principal.

**Parameters:**
- `world-id` (uint): ID of the world to transfer
- `recipient` (principal): Address of the new owner

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Not the token owner
- `u103`: World not found

#### `list-world-for-sale`
Lists a world for sale on the marketplace.

**Parameters:**
- `world-id` (uint): ID of the world
- `price` (uint): Sale price in microSTX

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Not the token owner
- `u103`: World not found
- `u104`: Invalid price (must be > 0)

#### `unlist-world`
Removes a world from the marketplace.

**Parameters:**
- `world-id` (uint): ID of the world

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Not the token owner
- `u103`: World not found
- `u105`: Listing not found

#### `buy-world`
Purchases a listed world from the marketplace.

**Parameters:**
- `world-id` (uint): ID of the world to purchase

**Returns:** `(response bool uint)`

**Errors:**
- `u105`: Listing not found
- `u106`: Cannot buy your own world
- `u107`: Insufficient payment

#### `update-world-metadata`
Updates the metadata of a world (owner only).

**Parameters:**
- `world-id` (uint): ID of the world
- `name` (string-ascii 100): New name
- `description` (string-utf8 500): New description
- `metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Not the token owner
- `u103`: World not found
- `u108`: Invalid metadata

#### `set-platform-fee`
Updates the platform fee percentage (contract owner only).

**Parameters:**
- `new-fee` (uint): New fee in basis points (max 1000 = 10%)

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Owner only
- `u104`: Invalid price (exceeds 10%)

### Read-Only Functions

#### `get-world`
Retrieves world metadata.

**Parameters:**
- `world-id` (uint)

**Returns:** `(optional {name, description, world-type, creator, created-at, metadata-uri})`

#### `get-world-owner`
Gets the current owner of a world.

**Parameters:**
- `world-id` (uint)

**Returns:** `(response (optional principal) uint)`

#### `get-listing`
Retrieves marketplace listing information.

**Parameters:**
- `world-id` (uint)

**Returns:** `(optional {price, seller})`

#### `get-total-worlds`
Returns the total number of worlds registered.

**Returns:** `(response uint uint)`

#### `get-user-world-count`
Gets the number of worlds created by a user.

**Parameters:**
- `user` (principal)

**Returns:** `(response uint uint)`

#### `get-platform-fee`
Returns the current platform fee percentage.

**Returns:** `(response uint uint)`

#### `get-contract-owner`
Returns the contract owner address.

**Returns:** `(response principal uint)`

#### `world-exists`
Checks if a world ID exists.

**Parameters:**
- `world-id` (uint)

**Returns:** `(response bool uint)`

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify the contract on the [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update deployment configuration for mainnet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify on [Stacks Explorer](https://explorer.stacks.co/)

**Important:** Ensure you have sufficient STX for deployment fees and that the deploying principal is secure, as it becomes the immutable contract owner.

## Security Notes

### Contract Security Features

1. **Ownership Validation**: All ownership-sensitive operations verify that `tx-sender` is the current NFT owner
2. **Input Validation**: All user inputs are validated before processing
3. **Immutable Contract Owner**: The contract owner is set at deployment and cannot be changed
4. **Platform Fee Cap**: Maximum platform fee is hardcoded to 10% to prevent exploitation
5. **No Reentrancy**: Clarity's design prevents reentrancy attacks
6. **Atomic Operations**: All state changes in transactions are atomic

### Best Practices

1. **Metadata URIs**: Use decentralized storage (IPFS, Arweave) for metadata to ensure permanence
2. **Price Verification**: Always verify listing prices before purchasing
3. **Double-Check Transfers**: Verify recipient addresses before transferring ownership
4. **Metadata Backup**: Keep backups of metadata as updates replace previous data
5. **Test Transactions**: Test all operations on testnet before using on mainnet

### Known Limitations

1. **Metadata Mutability**: Owners can update metadata, which may affect historical representation
2. **No Royalties**: Secondary sales do not automatically compensate original creators (only platform fee)
3. **No Batch Operations**: Each world must be registered, transferred, or listed individually
4. **Fixed Fee Structure**: Platform fee applies to all sales equally

### Audit Status

This contract has not undergone a formal security audit. Users should exercise caution and conduct their own due diligence before interacting with the contract on mainnet.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires contract owner privileges |
| u101 | err-not-token-owner | Caller is not the NFT owner |
| u102 | err-world-already-exists | World ID already exists (unused) |
| u103 | err-world-not-found | Specified world does not exist |
| u104 | err-invalid-price | Price is invalid (zero or exceeds limits) |
| u105 | err-listing-not-found | No marketplace listing exists for this world |
| u106 | err-cannot-buy-own-world | Seller cannot purchase their own listing |
| u107 | err-insufficient-payment | Payment amount is insufficient |
| u108 | err-invalid-metadata | Metadata validation failed |

## Development

### Running Tests

```bash
cd WorldChain_contract
npm test
```

### Watch Mode

```bash
npm run test:watch
```

### Coverage Report

```bash
npm run test:report
```

### Code Structure

```
WorldChain_contract/
├── contracts/
│   └── WorldChain.clar      # Main contract
├── tests/
│   └── *.test.ts            # Test files
├── settings/
│   └── ...                  # Clarinet settings
├── Clarinet.toml            # Clarinet configuration
├── package.json             # Node dependencies
└── vitest.config.js         # Test configuration
```

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass and follow the existing code style.

## Support

For issues, questions, or contributions, please open an issue in the repository.
