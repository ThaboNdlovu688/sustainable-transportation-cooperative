## Overview

This PR introduces two comprehensive smart contracts for managing a sustainable transportation cooperative on the Stacks blockchain. The system enables community-owned shared mobility with environmental impact tracking and transparent governance.

## Contracts Implemented

### 1. Fleet Management and Maintenance System (`fleet-management-and-maintenance-system.clar`)

A complete vehicle fleet management solution handling the entire lifecycle of shared transportation assets.

**Key Features:**
- **Vehicle Registration**: Register electric vehicles, e-bikes, e-scooters, and electric vans with detailed specifications
- **Reservation System**: Members can create, start, and complete trip reservations with time validation
- **Real-time Status Tracking**: Monitor vehicle availability, usage, charging status, and maintenance needs
- **Maintenance Management**: Schedule and track maintenance with cost tracking and parts replacement records
- **Battery Management**: Update and monitor battery levels for electric vehicles
- **Insurance Tracking**: Manage insurance policies, coverage amounts, and expiry dates per vehicle
- **Member Statistics**: Track individual member usage, reliability scores, and total distances traveled
- **Fleet Analytics**: Monitor total fleet count, reservation metrics, and vehicle utilization

**Core Functions:**
- `register-vehicle`: Add new vehicles to the fleet (admin only)
- `create-reservation`: Reserve vehicles for specific time periods
- `start-trip` / `end-trip`: Manage active trips with distance tracking
- `schedule-maintenance`: Record maintenance activities and costs
- `update-vehicle-battery`: Track charging and battery levels
- `add-vehicle-insurance`: Register insurance policies
- `retire-vehicle`: Remove vehicles from active service

**Data Structures:**
- 6 comprehensive data maps covering vehicles, reservations, maintenance, member stats, insurance, and admins
- 6 data variables for ID generation and fleet metrics
- Multiple status constants for vehicle states (available, reserved, in-use, maintenance, charging, retired)

### 2. Sustainable Mobility Impact Tracker (`sustainable-mobility-impact-tracker.clar`)

Environmental impact monitoring system calculating carbon savings and energy consumption metrics.

**Key Features:**
- **Carbon Emission Tracking**: Calculate CO2 savings compared to traditional vehicles
- **Energy Consumption Analytics**: Monitor electricity usage across different vehicle types
- **Member Impact Reports**: Individual environmental contribution tracking with impact scores
- **Environmental Goals**: Set and track collective sustainability targets
- **Carbon Offset Integration**: Connect with carbon offset programs and partner organizations
- **Energy Source Management**: Track renewable vs traditional energy sources
- **Monthly Statistics**: Aggregate monthly performance metrics
- **Vehicle Displacement Metrics**: Track how many traditional vehicles are replaced

**Core Functions:**
- `record-trip-impact`: Log environmental impact data for each trip
- `create-environmental-goal`: Set sustainability targets with deadlines
- `update-goal-progress`: Track progress toward environmental goals
- `register-carbon-offset-program`: Connect with carbon offset initiatives
- `add-energy-source`: Register renewable and traditional energy sources
- `update-renewable-percentage`: Track renewable energy adoption
- `record-monthly-statistics`: Aggregate monthly performance data
- `generate-member-report`: Create individual impact reports

**Emission Factors:**
- Traditional car: 180g CO2/km
- Electric car: 50g CO2/km
- E-bike: 5g CO2/km
- E-scooter: 8g CO2/km

**Data Structures:**
- 6 data maps for impact records, member stats, goals, carbon programs, energy sources, and monthly stats
- 5 data variables tracking global metrics (total carbon saved, distance traveled, energy consumed)
- Built-in calculation functions for carbon savings and energy consumption

## Technical Implementation

**Contract Architecture:**
- **Line Count**: 430 lines (Fleet Management) + 478 lines (Impact Tracker) = 908 total lines
- **Admin System**: Role-based access control with contract owner and authorized admins
- **Error Handling**: Comprehensive error codes for validation and authorization
- **Data Validation**: Input validation for time ranges, battery levels, percentages, and more
- **Read-Only Functions**: Extensive getter functions for data retrieval without gas costs

**Clarity Best Practices:**
- Uses `stacks-block-height` for timestamp tracking
- Proper use of `unwrap!`, `asserts!`, and `default-to` for safe data handling
- Response types with `(ok ...)` and `(err ...)` patterns
- Map-based storage for efficient data organization
- No cross-contract calls or trait dependencies (self-contained contracts)

## Testing & Validation

✅ Both contracts pass `clarinet check` successfully  
✅ Clean Clarity syntax with proper data types  
✅ Comprehensive error handling and validation  
✅ Warning-free compilation (only informational warnings about unchecked data)

## Use Cases

**For Members:**
- Reserve shared electric vehicles and bikes
- Track personal environmental impact and carbon savings
- View trip history and usage statistics
- Participate in collective sustainability goals

**For Administrators:**
- Manage fleet registration and maintenance schedules
- Monitor vehicle health and charging status
- Track insurance and safety compliance
- Generate environmental impact reports
- Set and monitor sustainability targets

**For the Cooperative:**
- Reduce individual vehicle ownership costs
- Promote sustainable transportation adoption
- Track collective environmental contributions
- Connect with carbon offset programs
- Demonstrate impact to stakeholders and funding sources

## Benefits

1. **Environmental Impact**: Quantifiable carbon emission reductions with transparent tracking
2. **Cost Efficiency**: Shared ownership model reduces individual transportation costs
3. **Community Governance**: Democratic admin system for cooperative decision-making
4. **Data-Driven Insights**: Comprehensive analytics for optimization and reporting
5. **Scalability**: Designed to support multiple vehicle types and future expansion
6. **Integration Ready**: Carbon offset and renewable energy program connectivity

## Next Steps

- Deploy contracts to testnet for community testing
- Develop frontend interface for member interactions
- Integrate with IoT devices for automated vehicle status updates
- Connect with renewable energy providers
- Implement mobile app for easier reservation and trip management
- Expand to additional cities and cross-cooperative collaboration

## Contract Addresses

Once deployed, contract addresses will be updated here for testnet and mainnet.
