# SupplyGuard 🛡️

A decentralized supply chain tracking platform built on Stacks, providing end-to-end visibility and authenticity verification backed by Bitcoin's immutable security.

## Overview

SupplyGuard enables businesses and consumers to track packages throughout their entire supply chain lifecycle. Every event is permanently recorded on-chain and anchored to Bitcoin, creating a tamper-proof trail of custody and authenticity.

## Features

- **Package Creation**: Originators can create packages with complete origin and destination tracking
- **Live Status Monitoring**: Update package status and location at every step
- **Ownership Transfers**: Securely transfer packages between supply chain entities
- **Immutable Event Trail**: Complete audit history of every package movement
- **Agent Authorization**: Originators can authorize trusted agents to manage packages
- **Bitcoin-Anchored Security**: All events finalized on Bitcoin through Stacks

## Smart Contract Functions

### Public Functions

#### `create-package`
Create a new package in the tracking system.
```clarity
(create-package "Package Name" "Origin Point" "Destination Point")
```

#### `update-package-status`
Update package status and record a new event.
```clarity
(update-package-status package-id new-status "Location" "Description")
```

Status codes:
- `0` - Originated
- `1` - In-Transit
- `2` - Arrived
- `3` - Confirmed

#### `transfer-ownership`
Transfer package ownership to another party.
```clarity
(transfer-ownership package-id new-owner-principal "Location" "Transfer description")
```

#### `authorize-agent`
Grant authorization to trusted agents.
```clarity
(authorize-agent agent-principal)
```

#### `deauthorize-agent`
Revoke agent authorization.
```clarity
(deauthorize-agent agent-principal)
```

### Read-Only Functions

#### `get-package`
Retrieve package information.
```clarity
(get-package package-id)
```

#### `get-event`
Get specific event details.
```clarity
(get-event package-id event-number)
```

#### `get-event-count`
Get total number of events for a package.
```clarity
(get-event-count package-id)
```

#### `is-agent-authorized`
Check if an address is an authorized agent.
```clarity
(is-agent-authorized agent-principal originator-principal)
```

## Use Cases

- **E-commerce Logistics**: Track online orders from warehouse to doorstep
- **Cold Chain Management**: Monitor temperature-sensitive pharmaceuticals and food
- **Luxury Shipping**: Verify authenticity and prevent theft of high-value items
- **International Trade**: Track cross-border shipments with customs clearance
- **Last-Mile Delivery**: Provide real-time updates to end customers

## Architecture

```
Originator → Carrier → Hub → Local Depot → Customer
      ↓         ↓       ↓         ↓           ↓
  [Create]  [Transfer] [Update] [Transfer] [Confirm]
      ↓         ↓       ↓         ↓           ↓
          ← Stacks Blockchain (Clarity) ←
                      ↓
            Bitcoin (Anchor Layer)
```

## Getting Started

### Prerequisites
- Stacks Wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for transaction fees
- Clarinet for local development (optional)

### Example Usage

```clarity
;; 1. Originator creates a package
(contract-call? .supplyguard create-package 
    "Electronics Shipment - Order #12345" 
    "Warehouse - Shanghai, China" 
    "Distribution Center - Los Angeles, USA")
;; Returns: (ok u0) - package ID

;; 2. Update status when shipped
(contract-call? .supplyguard update-package-status 
    u0 
    u1 
    "Port of Shanghai" 
    "Package loaded onto cargo vessel")

;; 3. Transfer to logistics partner
(contract-call? .supplyguard transfer-ownership 
    u0 
    'ST1CARRIER... 
    "Port of Los Angeles" 
    "Cleared customs, transferred to carrier")

;; 4. Check package details
(contract-call? .supplyguard get-package u0)
```

## Roadmap

- [x] **Phase 1**: Core smart contract implementation
- [ ] **Phase 2**: Web tracking dashboard
- [ ] **Phase 3**: Mobile app with barcode scanning
- [ ] **Phase 4**: Real-time GPS integration
- [ ] **Phase 5**: Smart contract notifications and alerts
- [ ] **Phase 6**: Analytics and reporting tools

## Contributing

Contributions are welcome! 

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/awesome-feature`)
3. Commit your changes (`git commit -m 'Add awesome feature'`)
4. Push to the branch (`git push origin feature/awesome-feature`)
5. Open a Pull Request
