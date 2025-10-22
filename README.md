# Pool Permit Management System

A blockchain-based swimming pool permit system built on the Stacks blockchain using Clarity smart contracts. This system enables health departments to manage pool construction permits, safety inspections, and operation licensing in a transparent and immutable manner.

## Overview

The Pool Permit Management System provides a decentralized solution for regulating swimming pool construction and operation. By leveraging blockchain technology, this system ensures transparency, immutability, and real-time compliance tracking for both health departments and pool owners.

## Real-World Application

Health departments regulate swimming pool construction and operation - this automates permit processing and inspection scheduling. Pool owners can track permit status in real-time, while health departments maintain an immutable record of all permits, inspections, and licensing activities.

## Features

- **Permit Application**: Apply for pool construction permits with property and design details
- **Permit Processing**: Review and approve/deny permit applications
- **Safety Inspections**: Schedule and conduct pool safety inspections
- **Operation Licensing**: Issue operating licenses for compliant pools
- **Compliance Tracking**: Monitor ongoing compliance with safety standards
- **Immutable Records**: Blockchain-based audit trail for all activities
- **Real-time Status**: Query permit and license status instantly
- **Authorization Controls**: Role-based access for inspectors and administrators

## Smart Contracts

### pool-permit-manager

The main contract managing pool permit operations:

- Permit application and processing
- Inspection scheduling and management
- Safety compliance verification
- License issuance and renewal
- Query functions for permit information

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ for running tests
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/preciousashi/pool-permit-management.git
cd pool-permit-management
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

## Usage

### Applying for a Permit

```clarity
(contract-call? .pool-permit-manager apply-permit
    u"PERMIT12345"
    owner-principal
    u"123 Main St"
    u"residential"
)
```

### Approving a Permit

```clarity
(contract-call? .pool-permit-manager approve-permit
    u"PERMIT12345"
)
```

### Scheduling an Inspection

```clarity
(contract-call? .pool-permit-manager schedule-inspection
    u"PERMIT12345"
    u1234567890
)
```

### Issuing a License

```clarity
(contract-call? .pool-permit-manager issue-license
    u"PERMIT12345"
    u365
)
```

## Contract Functions

### Public Functions

- `apply-permit`: Submit pool construction permit application
- `approve-permit`: Approve permit application
- `deny-permit`: Deny permit application
- `schedule-inspection`: Schedule safety inspection
- `conduct-inspection`: Record inspection results
- `issue-license`: Issue operation license
- `authorize-inspector`: Grant inspector permissions
- `revoke-inspector`: Remove inspector permissions

### Read-Only Functions

- `get-permit-info`: Retrieve permit information
- `get-inspection-details`: Get inspection information
- `get-license-status`: Check license validity
- `is-inspector-authorized`: Check inspector authorization
- `get-total-permits`: Get total permits issued

## Security Considerations

- Only authorized inspectors can process permits
- Contract owner controls inspector authorization
- Licenses require approved permits and passed inspections
- All state changes are recorded on-chain
- Input validation prevents malformed data

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Open an issue on GitHub
- Contact: preciousashi63@gmail.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
