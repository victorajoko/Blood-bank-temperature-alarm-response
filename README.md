# Blood Bank Temperature Alarm Response

A blockchain-based blood storage safety platform for responding to temperature excursions, assessing product viability, and preventing transfusion of damaged units.

## Overview

This smart contract system provides a critical safety framework for blood bank operations, enabling rapid response to temperature alarms, systematic assessment of blood product viability, and prevention of potentially dangerous transfusions. The platform ensures patient safety through transparent tracking of temperature excursions and coordinated corrective actions.

## Key Features

### Temperature Alarm Management
- **Immediate Response**: Real-time documentation of temperature excursion events
- **Alarm Tracking**: Record temperature deviations, duration, and affected units
- **Severity Classification**: Categorize alarms by criticality and impact
- **Response Coordination**: Structured protocols for alarm investigation

### Product Viability Assessment
- **Unit Evaluation**: Systematic review of blood products exposed to temperature excursions
- **Viability Determination**: Documented decisions on unit fitness for transfusion
- **Risk Assessment**: Evidence-based evaluation of product safety
- **Quarantine Management**: Isolation of questionable units pending review

### Transfusion Safety
- **Unit Status Tracking**: Clear marking of compromised blood products
- **Preventive Controls**: Block usage of units failing viability assessment
- **Audit Trail**: Complete history of excursion events and responses
- **Compliance Documentation**: Meet regulatory requirements for blood safety

### Corrective Action Coordination
- **Root Cause Analysis**: Document alarm causes and contributing factors
- **Equipment Assessment**: Track storage device performance issues
- **Process Improvements**: Implement preventive measures
- **Staff Training**: Coordinate education on proper response protocols

## Technical Architecture

### Smart Contract: `blood-bank-alarm-responder`

The core contract manages temperature alarms and product safety assessments:

#### Data Structures
- **Alarm Events**: Records temperature excursions with timestamps and severity
- **Affected Units**: Tracks blood products exposed to excursions
- **Viability Assessments**: Documents safety evaluations and decisions
- **Corrective Actions**: Plans and implements safety improvements

#### Core Functions
- `create-alarm-event`: Log temperature excursion with details
- `add-affected-units`: Associate blood products with alarm event
- `assess-unit-viability`: Evaluate and document product safety
- `quarantine-unit`: Isolate compromised products
- `approve-for-use`: Clear units determined safe
- `document-corrective-action`: Record safety improvements
- `get-unit-status`: Check blood product usability

#### Access Control
- Blood bank staff can create alarms and assess units
- Medical directors approve critical viability decisions
- Laboratory technicians quarantine and release units
- Regulatory auditors have read access to all records

## Use Cases

1. **Emergency Response**: Refrigerator failure triggers immediate alarm documentation
2. **Unit Assessment**: Lab technician evaluates each affected blood product
3. **Viability Decision**: Medical director reviews evidence and determines safety
4. **Quarantine Management**: Questionable units isolated from usable inventory
5. **Corrective Action**: Equipment maintenance scheduled to prevent recurrence
6. **Audit Compliance**: Regulatory inspector reviews complete excursion history

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain development environment
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/victorajoko/Blood-bank-temperature-alarm-response.git

# Navigate to project directory
cd Blood-bank-temperature-alarm-response

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development

```bash
# Run contract checks
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Contract Deployment

The contract can be deployed to Stacks blockchain networks:

- **Devnet**: Local development and testing
- **Testnet**: Public testing environment
- **Mainnet**: Production deployment

Configuration files for each network are located in the `settings/` directory.

## Testing

Comprehensive test suite covering:
- Temperature alarm event creation
- Unit viability assessment workflows
- Quarantine and release processes
- Access control enforcement
- Safety decision validation
- Audit trail integrity

Run tests with:
```bash
npm test
```

## Security Considerations

- **Patient Safety First**: All decisions prioritize transfusion safety
- **Immutable Records**: Temperature excursions permanently documented
- **Role-Based Access**: Critical decisions require appropriate authority
- **Audit Compliance**: Complete history for regulatory review
- **Data Integrity**: Blockchain ensures record accuracy

## Regulatory Compliance

This system supports compliance with:
- FDA blood bank regulations (21 CFR Part 606)
- AABB Standards for Blood Banks
- State health department requirements
- Hospital accreditation standards

## Contributing

Contributions are welcome! Please ensure:
1. All contracts pass `clarinet check`
2. Tests are included for new features
3. Code follows Clarity best practices
4. Documentation is updated accordingly

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or feature requests, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and Stacks blockchain technology to enhance blood bank safety and protect patients from transfusion of temperature-compromised blood products.
