# Maritime Insurance and Compliance Management System Contract

## Overview

This Clarity smart contract implements a comprehensive blockchain-based platform for managing maritime vessel operations, including vessel registration, risk assessment, insurance policy management, claims processing, and regulatory compliance tracking.

## Features

### Core Functionality

**Vessel Registration**
- Register vessels with detailed information including IMO number, flag state, tonnage, and build year
- Track vessel ownership and operational status
- Maintain comprehensive vessel records on-chain

**Risk Assessment**
- Multi-factor risk scoring system evaluating six key areas:
  - Age factor (15% weight)
  - Maintenance factor (25% weight)
  - Route factor (20% weight)
  - Crew factor (15% weight)
  - Weather factor (15% weight)
  - Cargo factor (10% weight)
- Dynamic risk classification (LOW, MEDIUM, HIGH)
- Time-stamped assessment records with validity periods

**Insurance Management**
- Premium calculation based on risk scores and insured values
- Policy purchase with flexible duration (30-365 days)
- Automated policy expiration tracking
- Risk-adjusted pricing mechanism

**Claims Processing**
- Claims filing with incident details and documentation
- Administrative review and approval workflow
- Claim status tracking (pending, approved, rejected)
- Maximum claim limit enforcement

**Compliance Inspection**
- Comprehensive vessel inspections with scoring
- Deficiency and corrective action tracking
- Certificate issuance for compliant vessels
- Scheduled re-inspection requirements

**Access Control**
- Role-based permissions system
- Three role levels: Administrator, Inspector, Vessel Owner
- Contract owner capabilities for system management

## Contract Constants

### Risk Configuration
- Maximum risk score: 100
- Minimum risk score: 1
- High risk threshold: 70
- Medium risk threshold: 40

### Insurance Configuration
- Base premium rate: 1000
- Risk multiplier: 10
- Maximum claim amount: 10,000,000,000

### Role Definitions
- Role Administrator: 1
- Role Inspector: 2
- Role Vessel Owner: 3

## Error Codes

- ERR-UNAUTHORIZED-ACCESS (100): User lacks required permissions
- ERR-VESSEL-NOT-FOUND (101): Vessel ID does not exist
- ERR-VESSEL-EXISTS (102): Vessel already registered
- ERR-INVALID-RISK-SCORE (103): Risk factor outside valid range
- ERR-CLAIM-NOT-FOUND (104): Claim ID does not exist
- ERR-CLAIM-FINALIZED (105): Claim already processed
- ERR-INSUFFICIENT-PAYMENT (106): Payment below required amount
- ERR-POLICY-EXPIRED (107): Insurance policy has expired
- ERR-INVALID-DATE (108): Date parameter is invalid
- ERR-CERTIFICATE-EXPIRED (109): Compliance certificate expired
- ERR-INVALID-CLASSIFICATION (110): Invalid risk classification
- ERR-INVALID-ROLE (111): Role identifier is invalid
- ERR-CONTRACT-DISABLED (112): Contract has been disabled
- ERR-SYSTEM-PAUSED (113): System is paused
- ERR-INVALID-BUILD-YEAR (114): Build year before 1900
- ERR-INVALID-TONNAGE (115): Tonnage must be greater than zero
- ERR-INVALID-VALUE (116): Insured value must be positive
- ERR-INVALID-DURATION (117): Policy duration outside allowed range
- ERR-CLAIM-EXCEEDS-LIMIT (118): Claim amount exceeds maximum
- ERR-FUTURE-DATE (119): Date cannot be in the future
- ERR-INVALID-COMPLIANCE-SCORE (120): Compliance score invalid
- ERR-INVALID-PARAMETER (121): General parameter validation failure
- ERR-EMPTY-STRING (122): Required string is empty
- ERR-STRING-TOO-LONG (123): String exceeds length limit

## Public Functions

### Administrative Functions

**grant-role**
```clarity
(grant-role (user principal) (role-id uint))
```
Grants a specific role to a user. Only callable by contract owner.

**revoke-role**
```clarity
(revoke-role (user principal))
```
Revokes all roles from a user. Only callable by contract owner.

**set-system-pause**
```clarity
(set-system-pause (paused bool))
```
Toggles system pause state. Only callable by contract owner.

**disable-contract**
```clarity
(disable-contract)
```
Permanently disables the contract. Only callable by contract owner.

### Vessel Management

**register-vessel**
```clarity
(register-vessel (vessel-id (string-ascii 20)) (vessel-name (string-ascii 50)) 
                 (type (string-ascii 20)) (imo (string-ascii 15)) 
                 (flag (string-ascii 3)) (tonnage uint) (year uint))
```
Registers a new vessel in the system.

**set-vessel-status**
```clarity
(set-vessel-status (vessel-id (string-ascii 20)) (active bool))
```
Updates vessel active status. Callable by vessel owner or administrators.

### Risk Assessment

**assess-risk**
```clarity
(assess-risk (vessel-id (string-ascii 20)) (age-risk uint) 
             (maintenance-risk uint) (route-risk uint) (crew-risk uint) 
             (weather-risk uint) (cargo-risk uint) (notes (string-ascii 200)))
```
Performs a comprehensive risk assessment. Requires inspector role.

### Insurance Operations

**purchase-policy**
```clarity
(purchase-policy (vessel-id (string-ascii 20)) (insured-value uint) 
                 (duration-days uint))
```
Purchases an insurance policy for a vessel. Callable by vessel owner.

**file-claim**
```clarity
(file-claim (vessel-id (string-ascii 20)) (amount uint) 
            (incident-type (string-ascii 30)) (incident-date uint) 
            (description (string-ascii 300)))
```
Files an insurance claim. Callable by vessel owner.

**process-claim**
```clarity
(process-claim (claim-id uint) (approve bool) (approved-amount uint))
```
Processes a pending claim. Requires administrator role.

### Compliance Inspection

**inspect-vessel**
```clarity
(inspect-vessel (vessel-id (string-ascii 20)) (type (string-ascii 30)) 
                (compliance-score uint) (deficiencies (list 10 (string-ascii 100))) 
                (actions (list 10 (string-ascii 100))))
```
Conducts a compliance inspection. Requires inspector role.

## Read-Only Functions

**get-vessel**
```clarity
(get-vessel (vessel-id (string-ascii 20)))
```
Retrieves vessel details.

**get-assessment**
```clarity
(get-assessment (vessel-id (string-ascii 20)) (assessment-id uint))
```
Retrieves a specific risk assessment.

**get-claim**
```clarity
(get-claim (claim-id uint))
```
Retrieves claim details.

**get-inspection**
```clarity
(get-inspection (vessel-id (string-ascii 20)) (inspection-id uint))
```
Retrieves inspection record.

**get-user-role**
```clarity
(get-user-role (user principal))
```
Retrieves user role information.

**get-risk-class**
```clarity
(get-risk-class (vessel-id (string-ascii 20)))
```
Returns risk classification: LOW-RISK, MEDIUM-RISK, or HIGH-RISK.

**is-fully-compliant**
```clarity
(is-fully-compliant (vessel-id (string-ascii 20)))
```
Checks if vessel is compliant and has active insurance.

## Data Structures

### Vessel Record
- owner: Principal address of vessel owner
- name: Vessel name
- vessel-type: Type of vessel
- imo-number: International Maritime Organization number
- flag-state: Country of registration
- gross-tonnage: Vessel tonnage
- build-year: Year of construction
- risk-score: Current risk score (0-100)
- annual-premium: Insurance premium amount
- policy-expires-at: Policy expiration block height
- last-inspection-at: Last inspection timestamp
- is-compliant: Compliance status
- is-active: Operational status
- registered-at: Registration timestamp

### Risk Assessment Record
- assessor: Principal who conducted assessment
- factors: Six risk factor scores
- total-score: Calculated weighted risk score
- assessed-at: Assessment timestamp
- valid-until: Assessment expiration
- notes: Additional comments

### Claim Record
- vessel-id: Associated vessel
- claimant: Principal filing claim
- amount-requested: Claimed amount
- incident-type: Category of incident
- incident-date: When incident occurred
- filed-at: Filing timestamp
- description: Incident details
- status: pending/approved/rejected
- amount-approved: Approved payout amount
- processor: Administrator who processed claim
- processed-at: Processing timestamp

### Inspection Record
- inspector: Principal who conducted inspection
- inspection-type: Type of inspection
- conducted-at: Inspection timestamp
- score: Compliance score (0-100)
- deficiencies: List of identified issues
- actions-required: Required corrective actions
- next-due: Next inspection due date
- certificate-issued: Whether certificate was issued

## Usage Example

### Registering a Vessel
```clarity
(contract-call? .maritime-insurance register-vessel 
  "VESSEL001" 
  "Ocean Spirit" 
  "Container Ship" 
  "IMO1234567" 
  "USA" 
  u50000 
  u2015)
```

### Conducting Risk Assessment
```clarity
(contract-call? .maritime-insurance assess-risk 
  "VESSEL001" 
  u30  ; age-risk
  u20  ; maintenance-risk
  u40  ; route-risk
  u25  ; crew-risk
  u35  ; weather-risk
  u30  ; cargo-risk
  "Standard assessment - moderate conditions")
```

### Purchasing Insurance
```clarity
(contract-call? .maritime-insurance purchase-policy 
  "VESSEL001" 
  u100000000  ; insured value
  u365)       ; duration in days
```

### Filing a Claim
```clarity
(contract-call? .maritime-insurance file-claim 
  "VESSEL001" 
  u5000000 
  "Hull Damage" 
  u144000 
  "Collision with debris during storm conditions")
```

## Security Considerations

- All administrative functions are restricted to contract owner
- Role-based access control for sensitive operations
- Validation of all input parameters
- Prevention of duplicate vessel registrations
- Claim amount limits to prevent excessive payouts
- Policy expiration checks before claim filing
- Immutable audit trail of all transactions