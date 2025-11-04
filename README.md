# Smart Home Overconfiguration Suite

> Automates your life until a light switch requires a firmware update.

## Overview

The Smart Home Overconfiguration Suite is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project represents the cutting edge of unnecessary complexity in home automation, where simple tasks are elevated to require distributed consensus and immutable record-keeping.

## Project Description

This suite provides two essential smart contracts that solve problems you didn't know you had:

1. **Routine Cascade Generator** - Ensures that saying "goodnight" triggers 19 unrelated automations
2. **Presence Ghosting Detector** - Resolves phantom motion events caused by your own past automations

## Architecture

### Contracts

#### routine-cascade-generator.clar

This contract manages automation cascades, ensuring that every simple command triggers an avalanche of related (and unrelated) actions. Features include:

- Multi-level automation chains
- Dependency tracking between automations
- Configurable trigger thresholds
- Cascade execution history
- Emergency cascade termination

#### presence-ghosting-detector.clar

This contract tracks and resolves phantom presence events that occur when your automations trigger other automations, creating false motion detection loops. Features include:

- Motion event logging and verification
- Ghost event pattern recognition
- Automation conflict resolution
- Historical event analysis
- Real-time ghost detection alerts

## Technology Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Tool**: Clarinet
- **Testing**: Vitest + Clarinet unit tests

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Smart-Home-Overconfiguration-Suite

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test tests/routine-cascade-generator_test.ts
clarinet test tests/presence-ghosting-detector_test.ts
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
clarinet integrate
```

## Contract Specifications

### Routine Cascade Generator

**Public Functions:**
- `initialize-cascade`: Create a new automation cascade
- `add-automation-step`: Add a step to an existing cascade
- `trigger-cascade`: Execute a cascade by name
- `terminate-cascade`: Emergency stop for a running cascade
- `get-cascade-status`: Check the status of a cascade

**Read-Only Functions:**
- `get-cascade-history`: Retrieve execution history
- `count-active-cascades`: Get number of currently active cascades
- `get-automation-details`: View specific automation configuration

### Presence Ghosting Detector

**Public Functions:**
- `log-motion-event`: Record a motion detection event
- `mark-as-ghost`: Flag an event as a false positive
- `resolve-conflict`: Resolve automation conflicts
- `update-sensitivity`: Adjust ghost detection sensitivity
- `clear-ghost-events`: Remove resolved ghost events

**Read-Only Functions:**
- `get-ghost-events`: Retrieve all identified ghost events
- `get-event-history`: View motion event timeline
- `calculate-ghost-probability`: Analyze probability of ghost event
- `get-conflict-report`: Generate automation conflict report

## Security Considerations

- All contracts implement owner-only functions for critical operations
- Input validation on all public functions
- No cross-contract calls to minimize attack surface
- Events are logged on-chain for transparency
- Rate limiting on cascade triggers to prevent spam

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing Philosophy

Each contract includes comprehensive unit tests covering:
- Happy path scenarios
- Edge cases and boundary conditions
- Error handling
- Authorization checks
- State consistency

## Roadmap

- [ ] Mobile app integration
- [ ] Voice assistant compatibility
- [ ] Machine learning for ghost pattern prediction
- [ ] Multi-signature cascade approval
- [ ] NFT badges for automation achievements

## License

MIT License - feel free to use this for your own over-engineered smart home setup.

## Disclaimer

This project is intended for educational and entertainment purposes. The authors are not responsible for any light bulbs that gain sentience or coffee makers that achieve self-awareness through excessive automation.

## Support

For issues, questions, or suggestions, please open an issue on GitHub.

---

**Note**: Remember, just because you can put it on the blockchain doesn't mean you should. But we did it anyway.
