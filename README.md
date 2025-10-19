# DisasterRelief

A multi-signature wallet smart contract for disaster aid requiring agency and recipient approval. Built on the Stacks blockchain using Clarity.

## Overview

DisasterRelief is a transparent and secure smart contract system designed to manage disaster relief funds with a two-party approval mechanism. Aid agencies can propose fund disbursements, and recipients must approve them before funds can be released, ensuring accountability and recipient consent in the distribution of humanitarian aid.

## Features

- **Multi-Signature Approval System**: Requires both agency and recipient approval before funds can be disbursed
- **Role-Based Access Control**: Distinct roles for contract owner, aid agencies, and recipients
- **Transparent Donation Tracking**: All donations are recorded on-chain with donor tracking
- **Proposal Management**: Agencies can create, and revoke proposals before recipient approval
- **Balance Management**: Real-time tracking of contract balance and available funds
- **Security Controls**: Multiple assertion checks to prevent unauthorized access and invalid operations

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-found | Proposal or entity not found |
| u102 | err-already-approved | Proposal already approved by this party |
| u103 | err-not-authorized | Caller not authorized for this action |
| u104 | err-insufficient-funds | Contract has insufficient funds |
| u105 | err-already-disbursed | Funds already disbursed for this proposal |
| u106 | err-not-approved | Proposal not fully approved |
| u107 | err-invalid-amount | Amount must be greater than zero |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14.0.0 or higher (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DisasterRelief
```

2. Navigate to the contract directory:
```bash
cd DisasterRelief_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### 1. Register an Aid Agency

Only the contract owner can register aid agencies.

```clarity
(contract-call? .DisasterRelief register-agency 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### 2. Register a Recipient

Only the contract owner can register recipients.

```clarity
(contract-call? .DisasterRelief register-recipient 'SP1Q3E6DKFQ0A8K5RW7Y4D9V3Z2H6G7N5M8X0W9C1)
```

### 3. Donate Funds

Anyone can donate STX to the contract.

```clarity
(contract-call? .DisasterRelief donate u1000000)
;; Donates 1 STX (1000000 microSTX)
```

### 4. Create a Relief Proposal

Registered agencies can create proposals for fund disbursement.

```clarity
(contract-call? .DisasterRelief create-proposal
  'SP1Q3E6DKFQ0A8K5RW7Y4D9V3Z2H6G7N5M8X0W9C1  ;; recipient
  u500000                                      ;; amount (0.5 STX)
  "Emergency medical supplies")                ;; description
```

### 5. Approve a Proposal

Recipients must approve proposals before disbursement.

```clarity
(contract-call? .DisasterRelief approve-proposal u1)
;; Approves proposal with ID 1
```

### 6. Disburse Funds

Once both parties have approved, the agency, recipient, or contract owner can trigger disbursement.

```clarity
(contract-call? .DisasterRelief disburse-funds u1)
;; Disburses funds for proposal ID 1
```

### 7. Revoke Agency Approval

Agencies can revoke their approval before the recipient approves.

```clarity
(contract-call? .DisasterRelief revoke-agency-approval u1)
;; Revokes agency approval for proposal ID 1
```

### 8. Query Functions

Check various contract states using read-only functions.

```clarity
;; Check if an address is a registered agency
(contract-call? .DisasterRelief is-agency 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Check if an address is a registered recipient
(contract-call? .DisasterRelief is-recipient 'SP1Q3E6DKFQ0A8K5RW7Y4D9V3Z2H6G7N5M8X0W9C1)

;; Get proposal details
(contract-call? .DisasterRelief get-proposal u1)

;; Get total number of proposals
(contract-call? .DisasterRelief get-proposal-count)

;; Get contract balance
(contract-call? .DisasterRelief get-contract-balance)

;; Get total donations by a donor
(contract-call? .DisasterRelief get-donor-total 'SP3X6QWWETNBZWGBK6DRGTR1KX50S74D3433WDGJY)

;; Get contract owner
(contract-call? .DisasterRelief get-contract-owner)
```

## Contract Functions Documentation

### Public Functions

#### register-agency
```clarity
(define-public (register-agency (agency principal))
```
Registers a new aid agency. Only callable by contract owner.
- **Parameters**: `agency` - Principal address of the agency
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### register-recipient
```clarity
(define-public (register-recipient (recipient principal))
```
Registers a new recipient. Only callable by contract owner.
- **Parameters**: `recipient` - Principal address of the recipient
- **Returns**: `(response bool uint)`
- **Access**: Contract owner only

#### donate
```clarity
(define-public (donate (amount uint))
```
Allows anyone to donate STX to the contract.
- **Parameters**: `amount` - Amount in microSTX (1 STX = 1,000,000 microSTX)
- **Returns**: `(response uint uint)`
- **Access**: Public

#### create-proposal
```clarity
(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
```
Creates a new relief proposal. Automatically approved by the creating agency.
- **Parameters**:
  - `recipient` - Registered recipient principal
  - `amount` - Amount in microSTX
  - `description` - ASCII string description (max 256 chars)
- **Returns**: `(response uint uint)` - Proposal ID
- **Access**: Registered agencies only

#### approve-proposal
```clarity
(define-public (approve-proposal (proposal-id uint))
```
Allows recipient to approve a proposal.
- **Parameters**: `proposal-id` - ID of the proposal to approve
- **Returns**: `(response bool uint)`
- **Access**: Designated recipient only

#### disburse-funds
```clarity
(define-public (disburse-funds (proposal-id uint))
```
Disburses funds for a fully approved proposal.
- **Parameters**: `proposal-id` - ID of the proposal to disburse
- **Returns**: `(response uint uint)` - Amount disbursed
- **Access**: Agency, recipient, or contract owner

#### revoke-agency-approval
```clarity
(define-public (revoke-agency-approval (proposal-id uint))
```
Allows agency to revoke their approval before recipient approval.
- **Parameters**: `proposal-id` - ID of the proposal
- **Returns**: `(response bool uint)`
- **Access**: Proposal agency only

### Read-Only Functions

#### is-agency
```clarity
(define-read-only (is-agency (address principal))
```
Checks if an address is a registered agency.
- **Returns**: `bool`

#### is-recipient
```clarity
(define-read-only (is-recipient (address principal))
```
Checks if an address is a registered recipient.
- **Returns**: `bool`

#### get-proposal
```clarity
(define-read-only (get-proposal (proposal-id uint))
```
Returns proposal details.
- **Returns**: `(optional proposal-data)`

#### get-proposal-count
```clarity
(define-read-only (get-proposal-count)
```
Returns total number of proposals created.
- **Returns**: `(response uint)`

#### get-contract-balance
```clarity
(define-read-only (get-contract-balance)
```
Returns current contract balance in microSTX.
- **Returns**: `(response uint)`

#### get-donor-total
```clarity
(define-read-only (get-donor-total (donor principal))
```
Returns total donations made by a specific donor.
- **Returns**: `(response uint)`

#### get-contract-owner
```clarity
(define-read-only (get-contract-owner)
```
Returns the contract owner address.
- **Returns**: `(response principal)`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
::deploy_contract DisasterRelief contracts/DisasterRelief.clar
```

### Testnet Deployment

1. Configure your testnet account in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure your mainnet account in `settings/Mainnet.toml`

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

**Warning**: Ensure thorough testing and security audits before mainnet deployment.

## Workflow

1. **Setup Phase**:
   - Contract owner deploys the contract
   - Contract owner registers authorized aid agencies
   - Contract owner registers verified recipients

2. **Funding Phase**:
   - Donors contribute STX to the contract
   - Donations are tracked transparently on-chain

3. **Proposal Phase**:
   - Registered agency creates a proposal for a registered recipient
   - Proposal is automatically approved by the agency
   - Recipient reviews and approves the proposal

4. **Disbursement Phase**:
   - Once both parties approve, any authorized party triggers disbursement
   - Funds are transferred directly to the recipient
   - Proposal is marked as disbursed

## Security Notes

### Access Control
- Only the contract owner can register agencies and recipients
- Only registered agencies can create proposals
- Only designated recipients can approve proposals assigned to them
- Agencies can only revoke proposals before recipient approval

### Fund Safety
- Funds are held in the contract until both parties approve
- Proposals cannot exceed available contract balance
- Double-disbursement is prevented through state checks
- All transfers are atomic and revert on failure

### Validation Checks
- Amount validation ensures positive values
- Authorization checks prevent unauthorized access
- State validation prevents duplicate approvals
- Balance verification prevents overspending

### Best Practices
1. **Test Thoroughly**: Always test on devnet/testnet before mainnet deployment
2. **Audit Regularly**: Conduct security audits before handling significant funds
3. **Monitor Activity**: Track all proposals and disbursements
4. **Verify Recipients**: Ensure recipient addresses are correct before registration
5. **Document Changes**: Maintain clear records of all administrative actions

### Known Limitations
- Proposals cannot be deleted, only revoked before recipient approval
- No built-in dispute resolution mechanism
- Contract owner has significant control over agency/recipient registration
- No time-based expiration for proposals

## Development

### Project Structure
```
DisasterRelief/
├── README.md
└── DisasterRelief_contract/
    ├── Clarinet.toml
    ├── package.json
    ├── contracts/
    │   └── DisasterRelief.clar
    └── settings/
        ├── Devnet.toml
        ├── Testnet.toml
        └── Mainnet.toml
```

### Running Tests

Create test files in the `tests/` directory and run:
```bash
clarinet test
```

### Code Analysis

Run static analysis:
```bash
clarinet check
```

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the maintainers.

## Acknowledgments

Built with Clarity on the Stacks blockchain for transparent and accountable disaster relief fund management.
