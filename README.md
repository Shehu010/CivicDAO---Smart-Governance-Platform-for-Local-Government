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
