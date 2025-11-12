# Furniture Assembly Instruction Rage Meter

A Clarity smart contract system that quantifies the emotional journey from "easy assembly" to existential crisis when assembling furniture.

## Overview

This project implements a blockchain-based rage measurement system for furniture assembly experiences. It tracks two critical metrics that define the modern furniture assembly experience:

1. **Leftover Screw Anxiety Index** - Measures the worry and concern about mystery parts discovered after completion
2. **Diagram Comprehension Failure Rate** - Tracks moments when instruction pictograms transform into abstract art

## Features

### Leftover Screw Anxiety Index Contract
- Records anxiety levels associated with leftover parts
- Tracks assembly sessions and their mystery component counts
- Calculates aggregate anxiety metrics across multiple assembly attempts
- Stores user-specific anxiety profiles
- Provides historical anxiety trend analysis

### Diagram Comprehension Failure Rate Contract
- Monitors diagram interpretation difficulties
- Records when instructions become incomprehensible
- Tracks failure rates per instruction step
- Maintains user comprehension history
- Generates comprehension difficulty scores

## Architecture

The system consists of two independent smart contracts:
- `leftover-screw-anxiety-index.clar` - Handles anxiety measurement and tracking
- `diagram-comprehension-failure-rate.clar` - Manages comprehension failure metrics

Both contracts operate independently without cross-contract calls, ensuring maximum reliability and simplicity.

## Data Structures

### Anxiety Index
- Session ID tracking
- Leftover part counts
- Anxiety severity levels
- Timestamp recording
- User identification

### Comprehension Failure
- Instruction step numbers
- Failure timestamps
- Confusion ratings
- Recovery time tracking
- Pattern recognition

## Use Cases

1. **Personal Tracking**: Monitor your furniture assembly stress levels over time
2. **Manufacturer Feedback**: Provide data-driven feedback to furniture companies
3. **Social Comparison**: Compare your assembly struggles with others
4. **Instruction Quality**: Identify particularly problematic instruction sets
5. **Therapy Documentation**: Keep records for your therapist

## Technology Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development**: Clarinet
- **Testing**: Clarinet Test Framework

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/audubaba1545-dotcom/Furniture-Assembly-Instruction-Rage-Meter.git

# Navigate to project directory
cd Furniture-Assembly-Instruction-Rage-Meter

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Leftover Screw Anxiety Index

**Public Functions:**
- `record-anxiety` - Record a new anxiety event
- `update-anxiety-level` - Modify existing anxiety records
- `get-session-anxiety` - Retrieve anxiety data for specific session
- `calculate-total-anxiety` - Compute cumulative anxiety score

**Read-Only Functions:**
- `get-user-anxiety-history` - Fetch user's anxiety timeline
- `get-average-anxiety` - Calculate average anxiety levels
- `get-session-count` - Retrieve total session count

### Diagram Comprehension Failure Rate

**Public Functions:**
- `record-failure` - Log a comprehension failure
- `record-success` - Log successful understanding
- `update-failure-severity` - Adjust failure severity
- `get-step-failures` - Retrieve failures for specific step

**Read-Only Functions:**
- `calculate-failure-rate` - Compute failure percentage
- `get-user-comprehension-score` - User's overall score
- `get-most-difficult-steps` - Identify problematic instructions

## Security Considerations

- All user data is publicly visible on blockchain
- No sensitive personal information should be stored
- Contract owner has no special privileges
- All functions are permissionless

## Future Enhancements

- Integration with furniture manufacturer databases
- AI-powered instruction quality prediction
- Community-driven difficulty ratings
- NFT rewards for particularly traumatic assemblies
- Support group finder based on shared struggles

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is released into the public domain. Use it to document your furniture-related trauma freely.

## Support

If you're experiencing a furniture assembly crisis, please remember:
- The leftover screw might not be important
- Abstract diagrams are a feature, not a bug
- "Easy assembly" is a philosophical concept, not a promise
- You are not alone in your confusion

## Acknowledgments

Dedicated to everyone who has ever said "this should only take 30 minutes" and emerged 4 hours later, questioning their life choices.

---

**Disclaimer**: This contract cannot actually reduce your furniture assembly anxiety. But at least now it's on the blockchain.
