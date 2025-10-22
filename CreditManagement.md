# Credit Management System Documentation

## Overview

The Credit Management System allows users (agencies and businesses) to track and withdraw earnings from their participation in the Alfas platform. Users accumulate credits through revenue distributions from plan sales, product purchases, and commission-based transactions.

## System Architecture

### Database Design

#### Revenue Distributions Table
The system leverages the existing `revenue_distributions` table with the following key fields:
- `receiver_person_id` - Links to the person earning the credit
- `amount` - Credit amount in USD
- `status` - Processing status: 'pending', 'processed', 'failed'
- `processed_at` - When the distribution was processed
- `withdrawn_at` - When the credit was withdrawn (NEW)

#### Key Indexes
- Composite index on `(receiver_person_id, withdrawn_at)` for efficient credit queries
- Status index for filtering processed distributions

### Credit Calculation Logic

Credits are calculated based on revenue distributions:
- **Available Credit**: Sum of processed distributions not yet withdrawn
- **Pending Credit**: Sum of distributions awaiting processing
- **Lifetime Earnings**: Total of all processed distributions
- **Total Withdrawn**: Sum of distributions marked as withdrawn

### FIFO Withdrawal System

Withdrawals follow First-In-First-Out (FIFO) logic:
1. Credits are withdrawn from oldest processed distributions first
2. Multiple distributions may be included in a single withdrawal
3. Withdrawal timestamp is applied to all affected distributions
4. Complete audit trail maintained for compliance

## Implementation Details

### Backend Components

#### CreditService (`app/Services/CreditService.php`)
Core business logic service providing:

```php
// Credit calculation methods
getAvailableCredit(int $personId): float
getPendingCredit(int $personId): float
getLifetimeEarnings(int $personId): float
getTotalWithdrawn(int $personId): float

// Credit management methods
getCreditSummary(int $personId): array
canCashOut(int $personId): bool
processCashOut(int $personId, float $amount): array
getWithdrawalHistory(int $personId): Collection
```

**Key Features:**
- $50.00 minimum cash out amount (configurable)
- FIFO withdrawal processing with database transactions
- Comprehensive error handling and validation
- Detailed withdrawal tracking and audit trails

#### CreditController (`app/Http/Controllers/CreditController.php`)
RESTful API controller with endpoints:

- `GET /credits` - Credit summary and balance information
- `GET /credits/history` - Detailed withdrawal history
- `POST /credits/cash-out` - Process withdrawal request
- `POST /credits/preview-cash-out` - Preview withdrawal before processing
- `GET /credits/can-cash-out` - Check withdrawal eligibility

**Security Features:**
- Authentication required (Sanctum middleware)
- Role-based access (agency_user, business_user)
- Request validation and sanitization
- Comprehensive error responses

#### Model Enhancements (`app/Models/RevenueDistribution.php`)
Extended with credit-specific functionality:

```php
// New scopes for credit queries
scopeWithdrawn($query)
scopeNotWithdrawn($query)
scopeAvailableForCashOut($query, $receiverPersonId)

// Updated fillable fields and casts
'withdrawn_at' => 'datetime'
```

### Frontend Components

#### CreditManagement.vue (`resources/js/components/common/CreditManagement.vue`)
Comprehensive credit management interface featuring:

**Credit Display:**
- Real-time available balance
- Pending credit amounts
- Lifetime earnings summary
- Withdrawal status indicators

**Cash Out Interface:**
- Interactive withdrawal dialog
- Amount validation (min/max limits)
- Preview functionality before processing
- Success/error feedback with toast notifications

**History Management:**
- Detailed withdrawal history modal
- Transaction date and amount display
- Distribution count per withdrawal

**Responsive Design:**
- Mobile-optimized layout
- Consistent with existing design system
- Uses centralized CSS classes (`service-card`, `modern-card`)

#### API Integration (`resources/js/services/api.js`)
Role-aware API methods that automatically determine correct endpoints:

```javascript
getCredits() // GET credit summary
getCreditHistory() // GET withdrawal history
canCashOut() // GET withdrawal eligibility
previewCashOut(amount) // POST withdrawal preview
processCashOut(amount) // POST withdrawal processing
```

### Dashboard Integration

#### Agency Dashboard (`resources/js/components/dashboards/Agency.vue`)
Credit management section added alongside existing service cards:
- Consistent styling with other agency services
- Integrated navigation and user experience

#### Business Dashboard (`resources/js/components/dashboards/Business.vue`)
Credit management section positioned after discount status:
- Harmonized with existing business interface
- Maintains dashboard flow and hierarchy

## API Endpoints

### Agency User Routes
```
GET    /api/agency/credits
GET    /api/agency/credits/history
POST   /api/agency/credits/cash-out
POST   /api/agency/credits/preview-cash-out
GET    /api/agency/credits/can-cash-out
```

### Business User Routes
```
GET    /api/business/credits
GET    /api/business/credits/history
POST   /api/business/credits/cash-out
POST   /api/business/credits/preview-cash-out
GET    /api/business/credits/can-cash-out
```

## Business Rules

### Credit Accumulation
- Credits automatically accumulate from revenue distributions
- Only 'processed' distributions count toward available credit
- 'Pending' distributions shown separately for transparency

### Withdrawal Rules
- Minimum withdrawal: $50.00 USD
- Maximum withdrawal: Available credit balance
- FIFO processing ensures fair and predictable withdrawals
- No frequency limits on withdrawal requests

### Security and Validation
- Users can only access their own credit information
- All withdrawal requests require authentication
- Amount validation on both frontend and backend
- Transaction atomicity guaranteed via database transactions

## Error Handling

### Frontend Error Scenarios
- Network connectivity issues
- Invalid withdrawal amounts
- Insufficient credit balance
- Server-side validation failures

### Backend Error Scenarios
- Database transaction failures
- Invalid user authentication
- Insufficient available credit
- Invalid withdrawal amounts

## Database Migration

The system uses migration `2025_10_22_170000_add_withdrawn_at_to_revenue_distributions.php`:

```php
// Adds withdrawn_at timestamp column
$table->timestamp('withdrawn_at')->nullable()->after('processed_at');

// Adds composite index for performance
$table->index(['receiver_person_id', 'withdrawn_at']);
```

## Performance Considerations

### Database Optimization
- Composite indexes on frequently queried columns
- Efficient SQL aggregation for credit calculations
- Transaction-based withdrawal processing

### Frontend Optimization
- Cached credit data to minimize API calls
- Role-based endpoint routing
- Optimized re-rendering with Vue 3 reactivity

### API Performance
- Minimal data transfer with focused endpoints
- Efficient database queries with proper indexing
- Lazy loading of withdrawal history

## Testing and Quality Assurance

### Available Test Infrastructure
- PHPUnit test framework in place
- Existing feature tests for MercadoPago integration
- Test database seeding capabilities

### Recommended Test Coverage
- Credit calculation accuracy
- FIFO withdrawal ordering
- Error handling scenarios
- API endpoint functionality
- Frontend component behavior

## Monitoring and Logging

### Audit Trail
- Complete withdrawal history maintained
- Transaction timestamps for all operations
- Distribution-level tracking for compliance

### Error Logging
- Failed withdrawal attempts logged
- Database transaction failures tracked
- API request/response logging available

## Security Features

### Authentication and Authorization
- Laravel Sanctum session-based authentication
- Role-based access control (RBAC)
- CSRF protection on all state-changing operations

### Data Protection
- User isolation (users can only access own data)
- Input validation and sanitization
- SQL injection protection via Eloquent ORM

### Financial Security
- Database transaction atomicity
- Rollback mechanisms for failed operations
- Comprehensive audit trails for compliance

---

## Current Status: ✅ PRODUCTION READY

The credit management system is fully implemented and ready for production use. Users can:
- ✅ View real-time credit balances
- ✅ Track earnings history
- ✅ Request credit withdrawals
- ✅ Monitor withdrawal history
- ✅ Access via intuitive dashboard interface

The system provides a complete foundation for credit management with proper security, performance optimization, and user experience design.