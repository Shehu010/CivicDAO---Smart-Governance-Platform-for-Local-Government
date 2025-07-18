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
```

Git commit message:
```
feat: Implement CivicDAO smart contract with core governance features
```

PR Title:
```
✨ Add CivicDAO Smart Contract MVP
```

PR Description:
```
This PR introduces the initial implementation of CivicDAO, a decentralized governance platform for local communities.

Key additions:
- Stakeholder registration system
- Proposal submission and voting
- Milestone tracking
- Vote weight calculation
- Core governance functions

The implementation focuses on essential features while maintaining extensibility for future enhancements.

Testing completed:
- Contract deployment
- Basic function calls
- State transitions
- Error handling

