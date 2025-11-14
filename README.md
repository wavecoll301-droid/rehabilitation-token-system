
A blockchain-based incentive platform designed to reward incarcerated individuals for completing educational programs, vocational training, and skill development courses. This system provides transparent tracking of achievements and earned tokens that can be redeemed for privileges or benefits.

## Overview

The Rehabilitation Token System establishes a decentralized framework for correctional facilities to manage and distribute reward tokens to inmates who participate in rehabilitation activities. The smart contract maintains a secure ledger of participant records, program completions, and token balances.

## Core Features

### Participant Management
- Register inmates with unique identifiers
- Track individual participation status
- Monitor total tokens earned per participant
- Maintain completion records for all programs

### Program Administration
- Define educational and vocational programs
- Set token reward values for each program
- Track program completion statistics
- Control program availability status

### Token Distribution
- Award tokens upon verified program completion
- Prevent duplicate rewards for same program
- Maintain transparent transaction history
- Support token redemption for privileges

### Administrative Controls
- Facility administrator management
- Program creation and modification
- Participant enrollment oversight
- System-wide configuration

## Technical Architecture

Built entirely in Clarity for the Stacks blockchain, this contract provides:
- Immutable record-keeping of achievements
- Transparent token distribution
- Role-based access control
- Efficient data storage using maps

## Usage Scenarios

**Facility Administrators:**
- Add new rehabilitation programs
- Register incoming inmates
- Verify and record program completions
- Process token redemptions

**Participants:**
- View available programs
- Track personal progress
- Check token balance
- Review completion history

**Oversight Bodies:**
- Audit program participation rates
- Verify token distribution accuracy
- Monitor system integrity
- Review rehabilitation outcomes

## Data Privacy

The system uses anonymized participant identifiers to protect individual privacy while maintaining program integrity and accountability.

## Smart Contract Functions

The contract exposes functions for participant registration, program management, completion recording, token awarding, and balance queries.

## Development

This project is built using Clarinet for local development and testing of Clarity smart contracts.

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity language
- Familiarity with blockchain concepts

### Getting Started
```bash
clarinet check
clarinet test
```

## Security Considerations

- Only authorized administrators can register participants
- Program completions require admin verification
- Token awards are immutable once recorded
- Participant balances are protected from unauthorized modification
