# RideShare - Decentralized Ride-Sharing Platform

A blockchain-based peer-to-peer ride-sharing platform built on the Stacks blockchain, enabling direct driver-rider matching, transparent fare calculation, mutual reputation systems, and automated earnings distribution without centralized intermediaries.

## Overview

RideShare revolutionizes the ride-sharing economy by eliminating platform monopolies and excessive fees. The smart contract creates a trustless marketplace where drivers and riders connect directly, with blockchain-enforced fare calculations, transparent platform fees (15%), and reputation-based quality control through mutual rating systems.

## Key Features

### For Riders
- **Simple Registration**: Create rider profile with single transaction
- **Ride Requests**: Request rides with pickup/dropoff locations
- **Fare Transparency**: See exact fare before ride confirmation
- **Reputation System**: Build trust through ratings (500 starting score)
- **Ride History**: Track all completed rides and spending
- **Driver Ratings**: Rate drivers after ride completion
- **Ride Cancellation**: Cancel before ride starts

### For Drivers
- **Driver Registration**: Register with vehicle details
- **Verification System**: Platform verification for safety
- **Ride Acceptance**: Choose which rides to accept
- **Earnings Tracking**: Monitor total earnings and rides
- **Rating System**: Build reputation through quality service
- **Flexible Schedule**: Accept rides when active
- **Fair Compensation**: 85% of fare (15% platform fee)

### Platform Features
- **Transparent Pricing**: Distance-based fare calculation
- **Mutual Ratings**: Both parties rate each other
- **Verification Process**: Owner-approved driver verification
- **Status Tracking**: Real-time ride status (requested → completed)
- **Platform Analytics**: Total rides and earnings tracking
- **Fair Fee Structure**: Fixed 15% platform fee
- **Reputation-Based**: Minimum rating requirements

## Ride Lifecycle

```
1. Rider Registration
   ↓
2. Driver Registration & Verification
   ↓
3. Ride Request (pickup, dropoff, distance)
   ↓
4. Driver Accepts Ride
   ↓
5. Driver Starts Ride
   ↓
6. Ride In Progress
   ↓
7. Driver Completes Ride
   ↓
8. Both Parties Rate Each Other
```

## Economic Model

### Fare Calculation
```
Base Fare: 1,000 base units
Distance Rate: 50 base units per unit distance
Total Fare = 1,000 + (Distance × 50)

Example:
Distance: 20 units
Fare: 1,000 + (20 × 50) = 2,000 base units
```

### Fee Distribution
```
Platform Fee: 15% of total fare
Driver Earnings: 85% of total fare

Example:
Total Fare: 2,000 units
Platform Fee: 300 units (15%)
Driver Gets: 1,700 units (85%)
```

### Rating System
```
Starting Rating: 500 (for both drivers and riders)
Rating Range: 0-500
Minimum Driver Rating: 350 (to remain active)
```

## Smart Contract Functions

### Public Functions

#### Registration

**register-driver**
```clarity
(register-driver (name (string-ascii 64)) 
                 (vehicle-type (string-ascii 32)) 
                 (license-plate (string-ascii 16)))
```
Registers a new driver on the platform.
- Name: Driver's name
- Vehicle Type: Car model/type
- License Plate: Vehicle registration
- Initial Rating: 500
- Initial Status: Active but unverified
- Returns: Unique driver ID
- Restriction: One registration per wallet

**register-rider**
```clarity
(register-rider (name (string-ascii 64)))
```
Creates a rider profile.
- Name: Rider's name
- Initial Rating: 500
- Returns: Success confirmation
- Restriction: One profile per wallet

#### Ride Management

**request-ride**
```clarity
(request-ride (pickup (string-ascii 128)) 
              (dropoff (string-ascii 128)) 
              (distance uint))
```
Creates a new ride request.
- Pickup: Pickup location description
- Dropoff: Destination description
- Distance: Trip distance in units
- Fare: Automatically calculated
- Returns: Unique ride ID
- Requirement: Must be registered rider

**accept-ride**
```clarity
(accept-ride (ride-id uint))
```
Driver accepts a ride request.
- Authorization: Verified, active drivers only
- Requirements: Ride must be in "requested" status
- Effect: Changes status to "accepted", assigns driver
- Returns: Success confirmation

**start-ride**
```clarity
(start-ride (ride-id uint))
```
Driver starts the ride.
- Authorization: Assigned driver only
- Requirements: Ride must be "accepted"
- Effect: Changes status to "in-progress", records start time
- Returns: Success confirmation

**complete-ride**
```clarity
(complete-ride (ride-id uint))
```
Driver completes the ride.
- Authorization: Assigned driver only
- Requirements: Ride must be "in-progress"
- Earnings: 85% of fare to driver, 15% platform fee
- Updates: Driver earnings, rider spending, ride counts
- Effect: Changes status to "completed", enables ratings
- Returns: Success confirmation

**rate-ride**
```clarity
(rate-ride (ride-id uint) (rating uint) (comment (string-ascii 256)))
```
Allows riders and drivers to rate each other.
- Rating: 0-500 scale
- Comment: Optional feedback (max 256 chars)
- Authorization: Rider or driver of completed ride
- Effect: Stores rating and comment
- Dual System: Rider rates driver, driver rates rider

**cancel-ride**
```clarity
(cancel-ride (ride-id uint))
```
Rider cancels a ride request.
- Authorization: Ride requester only
- Timing: Before ride starts (requested or accepted status)
- Effect: Changes status to "cancelled"
- Returns: Success confirmation

#### Admin Functions

**verify-driver**
```clarity
(verify-driver (driver-id uint))
```
Verifies a driver for platform access (owner only).
- Authorization: Contract owner only
- Effect: Marks driver as verified
- Requirement: For driver to accept rides
- Purpose: Safety and quality control

### Read-Only Functions

**get-ride**
```clarity
(get-ride (ride-id uint))
```
Retrieves complete ride information including status and fare.

**get-driver**
```clarity
(get-driver (driver-id uint))
```
Returns driver profile including ratings and earnings.

**get-rider-profile**
```clarity
(get-rider-profile (rider principal))
```
Returns rider statistics: rides, spending, rating.

**get-ride-rating**
```clarity
(get-ride-rating (ride-id uint))
```
Returns mutual ratings and comments for a ride.

**get-platform-stats**
```clarity
(get-platform-stats)
```
Returns platform-wide statistics: total rides, total earnings.

## Data Structures

### Ride
```clarity
{
  rider: principal,
  driver: (optional principal),
  pickup-location: (string-ascii 128),
  dropoff-location: (string-ascii 128),
  fare: uint,
  distance: uint,
  status: (string-ascii 16),
  requested-at: uint,
  started-at: (optional uint),
  completed-at: (optional uint)
}
```

**Status Values**: "requested", "accepted", "in-progress", "completed", "cancelled"

### Driver
```clarity
{
  wallet: principal,
  name: (string-ascii 64),
  vehicle-type: (string-ascii 32),
  license-plate: (string-ascii 16),
  rating: uint,
  total-rides: uint,
  total-earned: uint,
  active: bool,
  verified: bool,
  joined-at: uint
}
```

**Default Values**: Rating: 500, Active: true, Verified: false

### Rider Profile
```clarity
{
  name: (string-ascii 64),
  rating: uint,
  total-rides: uint,
  total-spent: uint,
  joined-at: uint
}
```

**Default Values**: Rating: 500

### Ride Rating
```clarity
{
  ride-id: uint,
  rider-rating: (optional uint),
  driver-rating: (optional uint),
  rider-comment: (optional (string-ascii 256)),
  driver-comment: (optional (string-ascii 256))
}
```

### Surge Pricing
```clarity
{
  multiplier: uint,
  active: bool,
  updated-at: uint
}
```
Keyed by: Area/zone identifier

**Note**: Surge pricing data structure exists but not fully implemented in current version.

## Constants

| Constant | Value | Description |
|----------|-------|-------------|
| min-driver-rating | 350 | Minimum rating for active drivers |
| platform-fee-percent | 15 | Platform fee percentage |

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Ride, driver, or rider not found |
| u102 | err-unauthorized | Caller not authorized for this action |
| u103 | err-ride-active | Ride in wrong status for operation |
| u104 | err-invalid-status | Invalid status or already registered |
| u105 | err-insufficient-rating | Rating exceeds maximum (500) |

## Usage Examples

### Complete Ride Flow

**1. Rider Registration**
```clarity
(contract-call? .ride-share register-rider "Alice Johnson")
;; Returns: (ok true)
```

**2. Driver Registration**
```clarity
(contract-call? .ride-share register-driver 
  "Bob Smith" 
  "Toyota Camry 2020" 
  "ABC123")
;; Returns: (ok u1)
;; Status: Active but unverified
```

**3. Owner Verifies Driver**
```clarity
(contract-call? .ride-share verify-driver u1)
;; Returns: (ok true)
;; Driver now verified and can accept rides
```

**4. Rider Requests Ride**
```clarity
(contract-call? .ride-share request-ride 
  "123 Main Street, Downtown" 
  "456 Oak Avenue, Uptown" 
  u25) ;; 25 distance units
;; Returns: (ok u1)
;; Fare: 1,000 + (25 × 50) = 2,250 units
```

**5. Driver Accepts Ride**
```clarity
(contract-call? .ride-share accept-ride u1)
;; Returns: (ok true)
;; Status: requested → accepted
```

**6. Driver Starts Ride**
```clarity
(contract-call? .ride-share start-ride u1)
;; Returns: (ok true)
;; Status: accepted → in-progress
;; Start time recorded
```

**7. Driver Completes Ride**
```clarity
(contract-call? .ride-share complete-ride u1)
;; Returns: (ok true)
;; Status: in-progress → completed
;; Driver earnings: 2,250 × 0.85 = 1,912.5 units
;; Platform fee: 2,250 × 0.15 = 337.5 units
```

**8. Mutual Rating**
```clarity
;; Rider rates driver
(contract-call? .ride-share rate-ride 
  u1 
  u475 
  "Great driver! Safe and professional.")
;; Returns: (ok true)

;; Driver rates rider
(contract-call? .ride-share rate-ride 
  u1 
  u490 
  "Punctual and courteous rider.")
;; Returns: (ok true)
```

### Cancellation Scenario

**Rider Cancels Before Start**
```clarity
;; After requesting but before driver starts
(contract-call? .ride-share cancel-ride u1)
;; Returns: (ok true)
;; Status: → cancelled
```

### Query Examples

**View Ride Details**
```clarity
(contract-call? .ride-share get-ride u1)
;; Returns complete ride information
```

**Check Driver Profile**
```clarity
(contract-call? .ride-share get-driver u1)
;; Returns: {
;;   wallet: 'SP2DRIVER...,
;;   name: "Bob Smith",
;;   vehicle-type: "Toyota Camry 2020",
;;   license-plate: "ABC123",
;;   rating: u500,
;;   total-rides: u15,
;;   total-earned: u28000,
;;   active: true,
;;   verified: true,
;;   joined-at: u1000
;; }
```

**View Rider Statistics**
```clarity
(contract-call? .ride-share get-rider-profile 'SP2RIDER...)
;; Returns: {
;;   name: "Alice Johnson",
;;   rating: u485,
;;   total-rides: u23,
;;   total-spent: u52000,
;;   joined-at: u1000
;; }
```

**Check Ratings**
```clarity
(contract-call? .ride-share get-ride-rating u1)
;; Returns: {
;;   ride-id: u1,
;;   rider-rating: (some u490),
;;   driver-rating: (some u475),
;;   rider-comment: (some "Punctual and courteous rider."),
;;   driver-comment: (some "Great driver! Safe and professional.")
;; }
```

## Fare Examples

### Short Distance
```
Distance: 10 units
Base: 1,000
Distance: 10 × 50 = 500
Total Fare: 1,500 units
Driver Gets: 1,275 units (85%)
Platform: 225 units (15%)
```

### Medium Distance
```
Distance: 30 units
Base: 1,000
Distance: 30 × 50 = 1,500
Total Fare: 2,500 units
Driver Gets: 2,125 units (85%)
Platform: 375 units (15%)
```

### Long Distance
```
Distance: 100 units
Base: 1,000
Distance: 100 × 50 = 5,000
Total Fare: 6,000 units
Driver Gets: 5,100 units (85%)
Platform: 900 units (15%)
```

## Reputation System

### Rating Scale
```
500: Excellent
450-499: Very Good
400-449: Good
350-399: Acceptable (minimum for drivers)
Below 350: Driver deactivation threshold
```

### Rating Impact

**For Drivers**
- Below 350: Risk of deactivation
- Affects rider willingness to accept
- Displayed prominently to riders
- Based on completed ride ratings

**For Riders**
- No enforcement threshold currently
- Drivers see rating when accepting
- Helps drivers assess ride quality
- Encourages good behavior

### Building Reputation
```
New User: Starts at 500
After 10 rides with 480 avg: Rating adjusts to ~485
After 50 rides with 460 avg: Rating adjusts to ~465
Consistent good service: Maintain 480+
```

## Safety Features

### Driver Verification
- Owner must verify drivers before ride acceptance
- Verification checks driver credentials
- Ensures quality control
- Protects rider safety

### Status Tracking
- Real-time ride status prevents conflicts
- Clear state transitions prevent abuse
- Immutable ride records
- Transparent for dispute resolution

### Cancellation Policy
- Riders can cancel before ride starts
- No penalty currently implemented
- Prevents forced rides
- Driver can decline future requests

## Use Cases

### Urban Commuting
Daily commuters use platform for regular rides with fair pricing and trusted drivers.

### Airport Transfers
Travelers book rides with verified drivers for reliable airport transportation.

### Rideshare Drivers
Drivers earn fair compensation (85% vs industry standard 70-75%) with transparent fees.

### Gig Economy Workers
Flexible drivers accept rides on their schedule without platform exploitation.

### Tourist Transportation
Visitors use platform for safe, transparent transportation in unfamiliar cities.

## Integration Guide

### Frontend Integration

**Register as Driver**
```javascript
import { openContractCall, stringAsciiCV } from '@stacks/connect';

async function registerDriver(name, vehicleType, licensePlate) {
  return await openContractCall({
    contractAddress: 'SP2...',
    contractName: 'ride-share',
    functionName: 'register-driver',
    functionArgs: [
      stringAsciiCV(name),
      stringAsciiCV(vehicleType),
      stringAsciiCV(licensePlate)
    ],
  });
}
```

**Request Ride**
```javascript
async function requestRide(pickup, dropoff, distance) {
  return await openContractCall({
    contractAddress: 'SP2...',
    contractName: 'ride-share',
    functionName: 'request-ride',
    functionArgs: [
      stringAsciiCV(pickup),
      stringAsciiCV(dropoff),
      uintCV(distance)
    ],
  });
}
```

**Query Ride**
```javascript
import { callReadOnlyFunction, uintCV } from '@stacks/transactions';

async function getRide(rideId) {
  return await callReadOnlyFunction({
    contractAddress: 'SP2...',
    contractName: 'ride-share',
    functionName: 'get-ride',
    functionArgs: [uintCV(rideId)],
  });
}
```

### Backend Services

**Ride Matching Service**
- Match nearby drivers to ride requests
- Calculate optimal routes
- Notify drivers of new requests
- Handle real-time updates

**GPS Integration**
- Track ride progress
- Calculate accurate distances
- Verify pickup/dropoff locations
- Provide navigation assistance

**Payment Processing**
- Handle on-chain payments
- Distribute earnings to drivers
- Collect platform fees
- Generate receipts

**Rating Aggregator**
- Calculate average ratings
- Update driver/rider scores
- Flag low-rated users
- Generate reputation reports

## Best Practices

### For Riders
1. Provide accurate pickup locations
2. Be ready at pickup time
3. Rate drivers fairly
4. Cancel promptly if needed
5. Maintain good rating
6. Verify driver details before entering

### For Drivers
1. Accept only manageable rides
2. Arrive punctually at pickup
3. Drive safely and professionally
4. Maintain clean vehicle
5. Rate riders honestly
6. Keep high rating (>350)
7. Complete verification process

### For Platform Operators
1. Verify drivers thoroughly
2. Monitor rating trends
3. Respond to disputes quickly
4. Maintain fair fee structure
5. Update surge pricing as needed
6. Foster community trust

## Technical Specifications

- **Name Length**: 64 characters max
- **Vehicle Type**: 32 characters max
- **License Plate**: 16 characters max
- **Location**: 128 characters max
- **Comment**: 256 characters max
- **Rating Range**: 0-500
- **Base Fare**: 1,000 base units
- **Distance Rate**: 50 per unit
- **Platform Fee**: 15%
- **Driver Share**: 85%

## Known Limitations

1. **No Surge Pricing**: Data structure exists but not implemented
2. **Simple Fare Model**: Distance-only pricing (no time factor)
3. **No Payment Escrow**: Assumes separate payment handling
4. **Manual Distance**: Distance must be provided (no GPS integration)
5. **No Driver Zones**: All drivers see all rides
6. **No Cancellation Fees**: No penalty for cancellations
7. **No Refunds**: No refund mechanism for disputes
8. **Basic Rating**: No weighted average or decay

## Security Considerations

### Implemented Security
- Driver verification requirement
- Status-based operation restrictions
- Rider-only cancellation rights
- Driver-only ride operations
- Rating range validation (0-500)
- Duplicate registration prevention

### Recommendations
1. Implement payment escrow system
2. Add driver background check integration
3. Create dispute resolution mechanism
4. Add GPS verification for locations
5. Implement cancellation fees
6. Add time-based fare component
7. Create insurance fund for incidents
8. Add multi-signature for high-value rides

## Development & Testing

### Prerequisites
- Clarinet CLI installed
- Understanding of ride-sharing mechanics
- STX testnet tokens

### Local Testing
```bash
# Validate contract
clarinet check

# Run tests
clarinet test

# Interactive console
clarinet console
```

### Deployment
```bash
# Testnet
clarinet deploy --testnet

# Mainnet
clarinet deploy --mainnet
```

## Roadmap

**Phase 1** (Current)
- Basic ride matching
- Driver registration and verification
- Ride lifecycle management
- Mutual rating system

**Phase 2** (Planned)
- Payment escrow system
- GPS integration
- Surge pricing implementation
- Cancellation fees
- Driver zones/areas

**Phase 3** (Future)
- Scheduled rides
- Ride pooling
- Multi-stop routes
- In-app payments
- DAO governance
- Insurance integration
- Cross-chain compatibility

## Contributing

Contributions welcome! Priority areas:
- Payment escrow implementation
- GPS integration
- Surge pricing logic
- Dispute resolution
- UI/UX improvements

## License

MIT License - Open source and free to use

## Support

- **Documentation**: This README
- **Contract**: View on Stacks Explorer
- **Issues**: GitHub Issues
- **Community**: Discord/Telegram

---

**Disclaimer**: This smart contract provides ride-sharing infrastructure but does not handle actual payments, insurance, or liability. Users should understand the risks of ride-sharing and comply with local transportation regulations. The platform is not responsible for accidents, disputes, or regulatory consequences. Always prioritize safety and follow local laws. Drivers must maintain proper licenses and insurance coverage.
