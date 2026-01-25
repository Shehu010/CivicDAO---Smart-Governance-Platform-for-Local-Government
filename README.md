# 🏛 CivicDAO - Smart Governance Platform

A decentralized civic governance platform enabling transparent budget allocation and community participation.

## 🎯 Features

- 📊 Budget proposal submission and voting
- 🔐 Stakeholder verification system
- 📈 Milestone-based fund release
- 🗳 Weighted voting mechanism
- 📱 Public dashboard for tracking spending

## 🚀 Getting Started

### Prerequisites

- Clarinet
- Stacks wallet

### Contract Deployment

1. Clone the repository
2. Install dependencies with `clarinet requirements`
3. Deploy using `clarinet deploy`

## 📝 Usage

### Register as Stakeholder
```clarity
(contract-call? .civic-dao register-stakeholder u100)
```

### Submit Proposal
```clarity
(contract-call? .civic-dao submit-proposal "Road Repair" "Fix potholes on Main St" u1000 u3)
```

### Vote on Proposal
```clarity
(contract-call? .civic-dao vote u1 true)
```

### Complete Milestone
```clarity
(contract-call? .civic-dao complete-milestone u1 u1)
```

## 🔍 Contract Functions

- `register-stakeholder`: Register new community stakeholder
- `submit-proposal`: Submit new budget proposal
- `vote`: Cast vote on active proposal
- `complete-milestone`: Mark project milestone as complete
- `revise-proposal`: Allow proposers to update proposal details before voting starts
- `submit-emergency-proposal`: Submit urgent proposal requiring expedited voting
- `vote-emergency`: Cast vote on emergency proposal
- `finalize-emergency-proposal`: Finalize emergency proposal after voting period
- `get-emergency-proposal`: Retrieve emergency proposal details

## 🤝 Contributing

Pull requests welcome! Please read CONTRIBUTING.md first.

## 📜 License

MIT

## 💬 Proposal Comments System

The platform now includes a proposal comments feature that allows stakeholders to engage in discussions around budget proposals. This enhances transparency and community involvement by enabling:

- **Stakeholder Discussions**: Verified stakeholders can leave comments on any active proposal
- **Timestamped Records**: All comments are recorded with block timestamps for auditability
- **Comment Retrieval**: Easy access to comment history via read-only functions

### Usage

#### Submit a Comment
```clarity
(contract-call? .civic-dao submit-comment u1 "This proposal needs more details on implementation timeline")
```

#### Retrieve a Comment
```clarity
(contract-call? .civic-dao get-comment u1)
```

This feature promotes informed decision-making and fosters a more engaged community governance process.

## 🚨 Emergency Proposal System

The platform now supports emergency proposals for urgent civic matters requiring expedited decision-making. This feature enables rapid response to critical situations while maintaining democratic principles.

- **Accelerated Voting**: Emergency proposals have a shortened 24-block voting period compared to standard proposals
- **Higher Quorum Requirements**: Emergency proposals require 75% quorum threshold for approval
- **Reputation Threshold**: Proposers must have a minimum reputation score of 200 to submit emergency proposals
- **Emergency Justification**: All emergency proposals must include a detailed reason explaining the urgency
- **Separate Tracking**: Emergency proposals are stored in a dedicated map for clear distinction and management

### Usage

#### Submit an Emergency Proposal
```clarity
(contract-call? .civic-dao submit-emergency-proposal "Emergency Road Repair" "Bridge collapse blocking main route" u5000 "Immediate safety hazard requiring urgent intervention")
```

#### Vote on Emergency Proposal
```clarity
(contract-call? .civic-dao vote-emergency u1 true)
```

#### Finalize Emergency Proposal
```clarity
(contract-call? .civic-dao finalize-emergency-proposal u1)
```

#### Retrieve Emergency Proposal
```clarity
(contract-call? .civic-dao get-emergency-proposal u1)
```

This enhancement ensures the DAO can respond swiftly to time-sensitive issues without compromising governance integrity.

## 🔄 Proposal Revision Mechanism

The platform now supports proposal revisions, allowing proposers to update proposal details before voting begins. This feature improves proposal quality and reduces the need for resubmissions.

- **Pre-Voting Modifications**: Proposers can edit title, description, and amount while the proposal is active and no votes have been cast
- **Security Measures**: Only the original proposer can make revisions, and changes are blocked once voting starts
- **Seamless Integration**: Revisions maintain proposal integrity and do not affect existing functionality

### Usage

#### Revise a Proposal
```clarity
(contract-call? .civic-dao revise-proposal u1 "Updated Road Repair" "Fix potholes and improve drainage on Main St" u1200)
```

This feature enhances the flexibility of the governance process, enabling more accurate and responsive proposal management.
