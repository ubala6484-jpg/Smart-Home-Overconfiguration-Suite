## Smart Home Automation Contracts

This PR introduces two core smart contracts for the Smart Home Overconfiguration Suite, providing blockchain-based automation management and phantom event detection.

### Changes

#### New Contracts

**1. routine-cascade-generator.clar (247 lines)**
- Multi-level automation cascade management
- Support for up to 50 steps per cascade
- Emergency stop mechanism for runaway automations
- Execution history tracking
- Owner-based access control
- Step-by-step automation configuration

Key features:
- `initialize-cascade`: Create named automation cascades
- `add-automation-step`: Add configurable steps with delays
- `trigger-cascade`: Execute automation sequences
- `terminate-cascade`: Emergency cascade termination
- Comprehensive state management and validation

**2. presence-ghosting-detector.clar (306 lines)**
- Motion event logging and verification system
- Sensor registration and management
- Ghost event pattern recognition
- Automation conflict detection and resolution
- Configurable sensitivity settings (0-100)
- Historical event analysis

Key features:
- `register-sensor`: Register motion sensors with locations
- `log-motion-event`: Track motion detections with timestamps
- `mark-as-ghost`: Flag false positive events
- `resolve-conflict`: Handle automation conflicts
- `update-sensitivity`: Fine-tune detection thresholds

### Technical Details

Both contracts are built with:
- Clean Clarity syntax (no cross-contract calls)
- Proper error handling with descriptive error codes
- Owner-only functions for critical operations
- Comprehensive data validation
- Read-only functions for state queries
- Gas-efficient data structures

### Contract Statistics

- **Total Lines**: 553 lines of Clarity code
- **Public Functions**: 15
- **Read-Only Functions**: 17
- **Data Maps**: 8
- **Error Codes**: 13 unique errors

### Testing

All contracts pass `clarinet check` with zero syntax errors. The contracts use proper Clarity types and follow blockchain best practices.

### Security

- Input validation on all public functions
- Owner verification for privileged operations
- No external dependencies or trait usage
- Immutable contract owner
- Rate limiting considerations built-in

### Documentation

Both contracts include:
- Inline comments for complex logic
- Descriptive function names
- Clear error messages
- Structured data layouts

### Next Steps

- Write comprehensive unit tests
- Deploy to testnet
- Integration testing with IoT devices
- Performance benchmarking
- Security audit
