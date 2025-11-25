# Fundgate

**Smart financial gateway protocol on Stacks blockchain**

Fundgate is a decentralized infrastructure that enables automated fund allocation and payment management using Bitcoin-backed smart contracts. Open payment tickets, resolve transactions, and manage financial gateways—all with the security and transparency of the Stacks blockchain.

## 🚀 Features

- **Open Tickets**: Create payment tickets with fund amounts, metadata, and closing dates
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security foundation
- **Instant Resolution**: Fast transaction processing with smart contract automation
- **Payer Assignment**: Optional payer specification for directed payments
- **Ticket Tracking**: Monitor active, resolved, and cancelled tickets in real-time
- **Closing Management**: Automatic enforcement with extension capabilities
- **Cancel Support**: Payees can cancel outstanding tickets as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain operations

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/JaneIFE/fundgate.git
cd fundgate

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `open-ticket`
Open a new payment ticket with specified parameters.

```clarity
(contract-call? .fundgate open-ticket 
  u12000000  ;; funds in microSTX (12 STX = 12,000,000 microSTX)
  "Grant disbursement - Q1 2025"  ;; metadata
  u5000  ;; closes (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional payer
```

#### `resolve-ticket`
Resolve an active ticket by transferring STX to the payee.

```clarity
(contract-call? .fundgate resolve-ticket u1)  ;; ticket-id
```

#### `cancel-ticket`
Cancel an active ticket (payee only).

```clarity
(contract-call? .fundgate cancel-ticket u1)  ;; ticket-id
```

#### `extend-closing`
Extend the closing date of an active ticket (payee only).

```clarity
(contract-call? .fundgate extend-closing u1 u5500)  ;; ticket-id, new-closes
```

### Read-Only Functions

#### `get-ticket`
Retrieve complete ticket information by ID.

```clarity
(contract-call? .fundgate get-ticket u1)
```

#### `is-resolved`
Check resolution status of a ticket.

```clarity
(contract-call? .fundgate is-resolved u1)
```

#### `is-expired`
Verify if a ticket has passed its closing date.

```clarity
(contract-call? .fundgate is-expired u1)
```

## 🏗️ Architecture

Fundgate is structured around three core layers:

1. **Smart Contract Core** (`fundgate.clar`) - On-chain gateway logic and state management
2. **Web Interface** (Coming Soon) - User-friendly dashboard for ticket management
3. **Backend Services** (Coming Soon) - Notification system and analytics platform

### Data Model

Each payment ticket contains:
- Payee address (principal)
- Optional payer address (principal)
- Funds in microSTX (uint)
- Ticket metadata (string)
- State (active/resolved/cancelled)
- Opening timestamp
- Closing date
- Resolution details (timestamp, resolver)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Grant Management**: Automate grant allocation and disbursement
- **Treasury Operations**: Manage organizational fund distribution
- **Funding Rounds**: Handle investment ticket processing
- **Bounty Programs**: Distribute bounty rewards systematically
- **Escrow Services**: Facilitate secure escrow transactions
- **Payroll Distribution**: Automate employee payment tickets
- **Dividend Distribution**: Manage shareholder dividend payments
- **Crowdfunding**: Process crowdfunding contribution tickets

## 🔐 Security

- Smart contract automation eliminates fund intermediaries
- Atomic STX transfers ensure secure fund movement
- Authorization controls restrict ticket modifications
- Closing enforcement prevents processing of expired tickets
- Immutable blockchain audit trail for all transactions
- Non-custodial architecture—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] Modern web dashboard for ticket management
- [ ] Real-time notifications for ticket events
- [ ] Multi-payee ticket splitting
- [ ] Multi-currency display and conversion
- [ ] sBTC integration for native Bitcoin payments
- [ ] Mobile applications (iOS and Android)
- [ ] API for financial system integrations
- [ ] Automated allocation rules
- [ ] Advanced analytics and reporting dashboard
- [ ] Batch ticket processing
- [ ] Milestone-based releases
- [ ] Multi-signature ticket approval
- [ ] Conditional fund allocation

## 🤝 Contributing

We welcome community contributions! To get started:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/awesome-feature`)
3. Commit your changes (`git commit -m 'Add awesome feature'`)
4. Push to the branch (`git push origin feature/awesome-feature`)
5. Open a Pull Request

Please ensure code follows Clarity best practices and includes comprehensive tests.
