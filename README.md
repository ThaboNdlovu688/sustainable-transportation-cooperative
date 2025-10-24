# Sustainable Transportation Cooperative

A blockchain-based platform for managing shared electric vehicles, bikes, and other sustainable transportation options through community ownership with fair access policies and environmental impact tracking.

## Overview

This smart contract system enables communities to collectively manage and share sustainable transportation resources. The platform provides a decentralized solution for vehicle reservation systems, maintenance coordination, charging infrastructure management, and carbon footprint reduction measurement. By reducing individual vehicle ownership and promoting clean transportation options, the cooperative aims to make sustainable mobility accessible and affordable for all members.

## Key Features

### Fleet Management
- **Vehicle Registration & Tracking**: Maintain a comprehensive inventory of shared electric vehicles, e-bikes, and other sustainable transportation options
- **Reservation System**: Members can reserve vehicles based on availability and their membership status
- **Maintenance Scheduling**: Track vehicle condition, schedule regular maintenance, and coordinate repairs
- **Charging Infrastructure**: Monitor charging station usage, energy consumption, and optimize charging schedules
- **Usage Optimization**: Analyze usage patterns to ensure fair access and efficient fleet utilization

### Environmental Impact Tracking
- **Carbon Emission Reduction**: Calculate and track CO2 emissions saved compared to traditional vehicle usage
- **Energy Consumption Monitoring**: Track electricity usage and integration with renewable energy sources
- **Vehicle Displacement Metrics**: Measure how many traditional vehicles are replaced by shared sustainable options
- **Member Impact Reporting**: Provide individual members with their environmental contribution statistics
- **Sustainability Goal Tracking**: Set and monitor progress toward collective environmental targets

### Membership & Governance
- **Community Ownership Model**: Democratic governance structure for cooperative decision-making
- **Fair Access Policies**: Ensure equitable access to transportation resources across all members
- **Insurance Management**: Handle collective insurance policies and risk distribution
- **Safety Inspections**: Track vehicle safety compliance and inspection schedules
- **Fleet Expansion Planning**: Data-driven decisions for expanding the fleet based on member demand

## Smart Contracts

### 1. Fleet Management and Maintenance System
Manages the entire lifecycle of the shared vehicle fleet including:
- Vehicle registration with detailed specifications
- Real-time availability tracking
- Reservation and booking system
- Maintenance scheduling and history
- Charging coordination and energy management
- Usage optimization algorithms
- Insurance and safety inspection tracking

### 2. Sustainable Mobility Impact Tracker
Tracks and reports on the environmental benefits of the cooperative:
- Carbon emission calculations and reductions
- Energy consumption analytics from renewable and traditional sources
- Traditional vehicle displacement statistics
- Individual member impact contributions
- Environmental benefit reporting
- Integration with carbon offset programs
- Local environmental initiative coordination

## Technology Stack

- **Blockchain**: Stacks blockchain using Clarity smart contracts
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet's built-in testing framework

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for running tests)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/ThaboNdlovu688/sustainable-transportation-cooperative.git

# Navigate to project directory
cd sustainable-transportation-cooperative

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check all contracts
clarinet check

# Run the test suite
clarinet test

# Open Clarinet console for interactive testing
clarinet console
```

## Usage Examples

### Registering a Vehicle
Members with administrative privileges can register new vehicles in the fleet with details such as type, capacity, charging requirements, and initial condition.

### Making a Reservation
Cooperative members can browse available vehicles and make reservations for specific time periods, ensuring fair access through the built-in scheduling system.

### Tracking Environmental Impact
The system automatically calculates carbon savings and energy metrics based on actual vehicle usage, providing transparent reporting to all members.

## Benefits

### For Members
- **Cost Savings**: Significant reduction in transportation costs compared to individual ownership
- **Environmental Impact**: Direct contribution to carbon emission reduction
- **Convenience**: Easy access to well-maintained vehicles when needed
- **Community**: Participation in a cooperative ownership model

### For Communities
- **Reduced Congestion**: Fewer vehicles on the road
- **Lower Emissions**: Shift to electric and sustainable transportation
- **Shared Resources**: More efficient use of transportation infrastructure
- **Local Control**: Community-governed transportation solutions

## Roadmap

- **Phase 1**: Core fleet management and reservation system
- **Phase 2**: Environmental impact tracking and reporting
- **Phase 3**: Integration with renewable energy sources
- **Phase 4**: Mobile app development for easier access
- **Phase 5**: Expansion to multiple cities and cross-cooperative collaboration

## Contributing

We welcome contributions from the community! Please feel free to submit pull requests, create issues, or suggest new features.

## License

This project is open source and available under the MIT License.

## Contact

For questions, suggestions, or partnership opportunities, please open an issue on GitHub or reach out to the cooperative governance committee.

## Acknowledgments

Built on the Stacks blockchain, leveraging Clarity smart contracts for transparent, secure, and decentralized cooperative management. Special thanks to the sustainable transportation community and all contributors to this project.
