# Decentralized Public Massage Therapy and Bodywork Regulation System

## Overview

This system provides a comprehensive blockchain-based solution for regulating massage therapy and bodywork practices. It consists of five interconnected smart contracts that handle different aspects of professional regulation while maintaining transparency and immutability.

## System Architecture

### Core Contracts

1. **Massage Therapist Licensing Contract** (`massage-therapist-licensing.clar`)
    - Issues and manages professional licenses
    - Tracks continuing education requirements
    - Handles license renewals and suspensions

2. **Massage Establishment Permitting Contract** (`massage-establishment-permitting.clar`)
    - Issues permits for massage therapy businesses and spas
    - Manages establishment compliance and inspections
    - Tracks permit status and renewals

3. **Therapeutic Classification Contract** (`therapeutic-classification.clar`)
    - Distinguishes between medical and relaxation massage services
    - Manages service type classifications
    - Ensures proper categorization for regulatory compliance

4. **Professional Boundary Enforcement Contract** (`professional-boundary-enforcement.clar`)
    - Investigates complaints and violations
    - Enforces professional conduct standards
    - Manages disciplinary actions and sanctions

5. **Insurance and Liability Verification Contract** (`insurance-liability-verification.clar`)
    - Ensures massage therapists maintain proper professional insurance
    - Verifies liability coverage requirements
    - Tracks insurance status and renewals

## Key Features

### Licensing Management
- Digital license issuance with unique identifiers
- Continuing education credit tracking
- Automated renewal notifications
- License status verification

### Establishment Oversight
- Business permit management
- Compliance monitoring
- Inspection scheduling and results
- Multi-location support

### Service Classification
- Clear distinction between therapeutic and non-therapeutic services
- Regulatory compliance based on service type
- Provider qualification verification

### Professional Standards
- Complaint filing and investigation system
- Disciplinary action tracking
- Professional conduct enforcement
- Appeal process management

### Insurance Verification
- Real-time insurance status checking
- Coverage requirement validation
- Automatic renewal tracking
- Compliance reporting

## Data Structures

### License Information
- License ID and type
- Therapist credentials
- Issue and expiration dates
- Continuing education credits
- Status (active, suspended, expired)

### Establishment Data
- Permit number and type
- Business information
- Compliance status
- Inspection records
- Operating locations

### Classification Records
- Service type definitions
- Provider qualifications
- Regulatory requirements
- Compliance standards

### Enforcement Records
- Complaint details
- Investigation status
- Disciplinary actions
- Appeal information

### Insurance Records
- Policy information
- Coverage amounts
- Renewal dates
- Compliance status

## Security Features

- Principal-based access control
- Role-based permissions
- Immutable audit trails
- Transparent regulatory processes
- Decentralized governance

## Compliance Benefits

- Automated regulatory compliance
- Real-time status verification
- Transparent public records
- Reduced administrative overhead
- Enhanced consumer protection

## Getting Started

1. Deploy contracts to Stacks blockchain
2. Initialize system parameters
3. Set up regulatory authorities
4. Begin license and permit issuance
5. Monitor compliance and enforcement

## Testing

The system includes comprehensive tests using Vitest to ensure all functionality works correctly:

\`\`\`bash
npm test
\`\`\`

## Configuration

- **Clarinet.toml**: Project configuration
- **package.json**: Dependencies and scripts
- **contracts/**: Smart contract files
- **tests/**: Test suites

## Regulatory Compliance

This system is designed to meet standard massage therapy regulation requirements while providing the benefits of blockchain technology including transparency, immutability, and decentralized governance.
