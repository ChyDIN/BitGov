# BitGov - Bitcoin-Native DAO Governance Protocol

BitGov is a decentralized autonomous organization (DAO) governance framework built on Stacks, enabling Bitcoin-backed communities to make collective decisions, manage treasuries, and execute coordinated actions through democratic voting mechanisms secured by Bitcoin's immutability.

## Overview

BitGov leverages Stacks' Bitcoin settlement layer to create trustless, transparent governance infrastructure for community-owned projects. Members lock STX tokens to gain voting rights, propose governance actions, and vote on community initiatives—all secured by Bitcoin's finality and immutability.

## Features

**Stake-Based Voting Rights**: Members lock STX tokens to obtain voting power proportional to their stake. One token equals one vote on proposals.

**Democratic Proposal System**: Community members with sufficient locked stake (1M microSTX minimum) can submit proposals with detailed descriptions and action types including fund distribution, parameter updates, and protocol upgrades.

**Time-Limited Voting**: Each proposal runs for approximately 7 days (~1008 blocks). Members can vote "yes" or "no" using their locked tokens. Winners are determined by simple majority.

**Immutable Governance Records**: All proposals, votes, and outcomes are permanently recorded on the Stacks blockchain, ensuring full transparency and preventing vote manipulation.

**Multi-Signature Treasury**: The governance treasury can hold and distribute community funds based on approved proposals, with all transactions permanently recorded on-chain.

**Flexible Stake Management**: Members can lock and release their tokens with full control over their participation level.

## Contract Functions

### Public Functions

`submit-proposal (prop-title prop-desc prop-action)` - Create a new governance proposal. Requires minimum locked stake.

`lock-stake (amount)` - Lock STX tokens to gain voting rights and DAO participation.

`submit-vote (prop-id vote-type)` - Cast a vote ("yes" or "no") on an active proposal.

`execute-finalization (prop-id)` - Tally votes and finalize proposal results after voting period ends.

`release-stake (amount)` - Unlock and withdraw STX tokens.

### Read-Only Functions

`fetch-proposal (prop-id)` - Retrieve proposal details and vote totals.

`fetch-vote-record (prop-id voter)` - Check how a specific member voted.

`fetch-stakeholder-info (stakeholder)` - View a member's locked stake and participation date.

`get-total-locked` - View total STX locked in the DAO.

`get-proposal-count` - View total number of proposals created.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ChyDIN/bitgov.git
cd bitgov
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Lock Tokens**
```
(contract-call? .bitgov lock-stake u1000000)
```

**Step 2: Submit a Proposal**
```
(contract-call? .bitgov submit-proposal 
  "Community Treasury Allocation" 
  "Allocate 100 STX from treasury to ecosystem development" 
  "distribute")
```

**Step 3: Vote**
```
(contract-call? .bitgov submit-vote u0 "yes")
```

**Step 4: Finalize**
```
(contract-call? .bitgov execute-finalization u0)
```

## Architecture

**Smart Contract Core**: Governance logic written in Clarity, enabling trustless proposal and voting mechanics.

**Bitcoin Settlement**: All governance actions finalized on Stacks with Bitcoin-backed cryptographic security.

**On-Chain Transparency**: Proposals, votes, and stake records permanently stored on-chain for full auditability.

**Modular Design**: Clean separation between voting, treasury, and stake management components.

## Security Considerations

**Stake-Based Anti-Spam**: Voting power tied to token stake prevents Sybil attacks through economic barriers.

**Time-Locked Voting**: Proposals have fixed voting windows preventing manipulation or surprise voting.

**Immutable Audit Trail**: All governance decisions permanently recorded, enabling full transparency and accountability.

**Access Control**: Only staked members can vote or create proposals, preventing unauthorized participation.

**Double-Vote Prevention**: Vote tracking prevents members from voting multiple times on the same proposal.

## Proposal Action Types

**distribute**: Transfer community funds to approved recipients

**parameter-update**: Modify protocol parameters and settings

**protocol-upgrade**: Execute planned protocol improvements and feature additions

## Roadmap

- Vote delegation and proxy voting mechanisms
- Multi-signature execution for high-value treasury operations
- Automated vesting schedules and budget constraints
- Bitcoin DeFi protocol integrations
- Community governance dashboard and UI
- Advanced voting mechanisms (quadratic voting, weighted voting)

## Contributing

Contributions are welcome! Please submit issues and pull requests to improve BitGov.
