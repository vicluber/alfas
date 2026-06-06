# Plan Start Date Unification

## Objective

Unify the `starting_at` date behavior across all plan creation flows. Users with scheduled plans should:
- Be able to login and access the client dashboard
- See all businesses they will have access to (same UI as active plan)
- NOT be able to click/purchase from businesses until the start date arrives
- See business cards as disabled/greyed out with clear visual indication

---

## Current State

| Flow | Has Start Date Input | Start Date Behavior |
|------|---------------------|---------------------|
| Host Invitation | Yes | Controls access to businesses/products |
| Agency Sale | No | Starts immediately on acceptance |
| Client Direct Purchase | No | Starts immediately on payment |

**Problem:** Only host invitations support scheduled start dates. Agency sales and direct purchases activate immediately.

---

## Target Behavior

### All Plan Creation Flows
1. **Add `starting_at` date input** to all forms (optional, defaults to now)
2. **Calculate `ending_at`** from `starting_at + plan_duration`
3. **Plan activates on acceptance/payment** (`active = true`)
4. **Access controlled by date range** (`starting_at <= now <= ending_at`)

### Client Dashboard (Scheduled Plan)
1. User can login and see dashboard
2. Businesses grid is visible (same layout as active plan)
3. Each business card is **visually disabled**:
   - Greyed out or reduced opacity
   - Cursor shows "not-allowed"
   - Click does nothing (no navigation)
4. Status message shows: "Tu plan comienza el {date}"
5. When start date arrives, businesses become clickable automatically

---

## Implementation Plan

### Phase 1: Backend Changes

#### 1.1 PlanService - Unify Date Handling

**File:** `app/Services/PlanService.php`

The `calculatePlanDates()` method already supports optional start date. Ensure all plan creation methods use it:

- [ ] `createClientPlanPreference()` - Add `starting_at` parameter
- [ ] `processClientPayment()` - Pass `starting_at` from preference metadata
- [ ] `createAgentPlanPreference()` - Add `starting_at` parameter
- [ ] `processAgentPayment()` - Pass `starting_at` from preference metadata
- [ ] `createPlanFromStore()` - Already has date support, verify usage

#### 1.2 Controllers - Accept Start Date

**File:** `app/Http/Controllers/PlanController.php`

- [ ] `startMercadoPagoPlanPurchase()` - Add `starting_at` validation (optional date, defaults to now)
- [ ] Store `starting_at` in MercadoPago preference metadata

**File:** `app/Http/Controllers/AgencyController.php`

- [ ] `createSale()` - Add `starting_at` validation (optional date, defaults to now)
- [ ] Pass to `PlanService` methods

#### 1.3 New Endpoint - Businesses for Scheduled Plan

**File:** `app/Http/Controllers/BusinessController.php`

Current `businessesForClient()` returns 404 if plan not currently active. Need new behavior:

- [ ] Modify to return businesses even if `starting_at > now`
- [ ] Add `plan_scheduled` flag to response
- [ ] Add `plan_starts_at` to response

```php
// Proposed logic change in businessesForClient()
$plan = Plan::where('user_email', $user->email)
    ->where('active', true)
    ->where('ending_at', '>=', now())  // Not expired
    ->first();

if (!$plan) {
    return response()->json(['message' => 'Plan activo no encontrado.'], 404);
}

$isScheduled = $plan->starting_at > now();

// Return businesses with scheduling info
return response()->json([
    'businesses' => $businesses,
    'plan_scheduled' => $isScheduled,
    'plan_starts_at' => $isScheduled ? $plan->starting_at : null,
]);
```

#### 1.4 Product Access - Block Purchases for Scheduled Plans

**File:** `app/Http/Controllers/ProductController.php`

- [ ] `productsForClientBusiness()` - Keep current behavior (404 if not in date range)
- [ ] This prevents navigation to product pages before start date

**File:** `app/Http/Controllers/PurchaseController.php`

- [ ] `startMercadoPago()` - Verify it blocks purchases for scheduled plans
- [ ] Add explicit check: if `plan.starting_at > now`, return 403

---

### Phase 2: Frontend Changes

#### 2.1 Plan Creation Forms - Add Start Date

**File:** `resources/js/components/common/AlfasPlanCard.vue` (Client Purchase)

- [ ] Add optional DateField for "Fecha de inicio del plan"
- [ ] Default to today if not specified
- [ ] Pass `starting_at` to `api.createMercadoPagoPlanPayment()`

**File:** `resources/js/components/dashboards/agency-components/CreateSale.vue`

- [ ] Add DateField for "Fecha de inicio del plan"
- [ ] Default to today if not specified
- [ ] Pass `starting_at` to `api.createAgencySale()`

**File:** `resources/js/components/dashboards/host-components/CreatePlanInvitation.vue`

- [ ] Already has start date input (verify it works correctly)

#### 2.2 Client Dashboard - Scheduled Plan UI

**File:** `resources/js/components/dashboards/Client.vue`

Current business card rendering (lines 53-83):
```vue
<router-link
  v-for="business in businesses"
  :key="business.id"
  :to="`/client/business/${business.id}/products`"
  class="business-link"
>
  <div class="business-card">...</div>
</router-link>
```

**Changes needed:**

- [ ] Update `businessStore.loadBusinessesForCity()` to handle new response format
- [ ] Add `planScheduled` and `planStartsAt` to store/component state
- [ ] Conditionally disable business cards when scheduled

```vue
<template>
  <!-- Scheduled plan banner -->
  <div v-if="planScheduled" class="scheduled-plan-banner">
    Tu plan comienza el {{ formatDate(planStartsAt) }}
  </div>

  <!-- Business grid -->
  <component
    v-for="business in businesses"
    :key="business.id"
    :is="planScheduled ? 'div' : 'router-link'"
    :to="planScheduled ? undefined : `/client/business/${business.id}/products`"
    :class="['business-link', { 'business-disabled': planScheduled }]"
  >
    <div class="business-card" :class="{ 'disabled': planScheduled }">
      ...
    </div>
  </component>
</template>
```

#### 2.3 Styling for Disabled State

**File:** `resources/css/app.scss` or `resources/js/components/dashboards/Client.vue` (scoped)

```scss
.business-card.disabled {
  opacity: 0.5;
  filter: grayscale(50%);
  cursor: not-allowed;
  pointer-events: none;

  &::after {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(255, 255, 255, 0.3);
  }
}

.business-link.business-disabled {
  pointer-events: none;
  cursor: not-allowed;
}

.scheduled-plan-banner {
  background: linear-gradient(135deg, #3291a1 0%, #2a7a87 100%);
  color: white;
  padding: 1rem;
  border-radius: 8px;
  text-align: center;
  margin-bottom: 1.5rem;
  font-weight: 500;
}
```

#### 2.4 Business Store Updates

**File:** `resources/js/stores/business.js`

- [ ] Update `loadBusinessesForCity()` to extract scheduling info from response
- [ ] Add `planScheduled` and `planStartsAt` state

```javascript
const planScheduled = ref(false)
const planStartsAt = ref(null)

const loadBusinessesForCity = async () => {
  // ... existing loading logic ...
  const response = await api.getClientBusinesses()

  businesses.value = response.data.businesses
  planScheduled.value = response.data.plan_scheduled || false
  planStartsAt.value = response.data.plan_starts_at || null

  // ... rest of method ...
}

return {
  businesses,
  planScheduled,
  planStartsAt,
  // ... other exports ...
}
```

---

### Phase 3: API Updates

#### 3.1 API Service

**File:** `resources/js/services/api.js`

- [ ] `createMercadoPagoPlanPayment()` - Add `starting_at` parameter
- [ ] `createAgencySale()` - Add `starting_at` parameter

---

## Validation Rules

### Start Date Validation
- Must be today or future date
- Cannot be more than 1 year in the future
- Required format: ISO date string or Carbon-parseable date

```php
'starting_at' => 'nullable|date|after_or_equal:today|before_or_equal:' . now()->addYear()->toDateString(),
```

---

## Migration Notes

### Existing Plans
No migration needed - existing plans without explicit `starting_at` already default to creation time.

### Backwards Compatibility
- `starting_at` remains nullable in forms (defaults to now)
- API responses include new fields but don't break existing consumers

---

## Testing Checklist

### Backend
- [ ] Client purchase with future start date creates correct plan
- [ ] Agency sale with future start date creates correct plan
- [ ] Host invitation with future start date works (already implemented)
- [ ] `businessesForClient()` returns businesses for scheduled plans
- [ ] `productsForClientBusiness()` blocks access for scheduled plans
- [ ] Purchase endpoint blocks purchases for scheduled plans

### Frontend
- [ ] Start date field appears in client purchase flow
- [ ] Start date field appears in agency sale flow
- [ ] Client dashboard shows businesses for scheduled plan
- [ ] Business cards are visually disabled for scheduled plan
- [ ] Clicking disabled business card does nothing
- [ ] Scheduled plan banner displays correct date
- [ ] When start date arrives, businesses become clickable (test with short duration)

---

## Files to Modify

### Backend
1. `app/Services/PlanService.php`
2. `app/Http/Controllers/PlanController.php`
3. `app/Http/Controllers/AgencyController.php`
4. `app/Http/Controllers/BusinessController.php`
5. `app/Http/Controllers/ProductController.php`
6. `app/Http/Controllers/PurchaseController.php`

### Frontend
1. `resources/js/components/common/AlfasPlanCard.vue`
2. `resources/js/components/dashboards/agency-components/CreateSale.vue`
3. `resources/js/components/dashboards/Client.vue`
4. `resources/js/stores/business.js`
5. `resources/js/services/api.js`
6. `resources/css/app.scss` (or scoped styles)

---

## Decisions

1. **Countdown timer:** Yes - Show "Tu plan comienza en 3 días, 5 horas" instead of just the date.

2. **Email notification on start date:** Yes - Send email when plan becomes active.

3. **Marketplace accessible during scheduled period:** Yes - Client should always have access to marketplace regardless of plan status.

4. **Admin override:** Future improvement - Not in scope for this implementation.

---

## Additional Implementation Details

### Countdown Timer Component

**File:** `resources/js/components/dashboards/Client.vue` (or new component)

```vue
<template>
  <div v-if="planScheduled" class="scheduled-plan-banner">
    <span class="countdown-icon">⏱️</span>
    Tu plan comienza en {{ countdown }}
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'

const props = defineProps({
  startsAt: { type: String, required: true }
})

const now = ref(new Date())
let interval = null

onMounted(() => {
  interval = setInterval(() => {
    now.value = new Date()
  }, 60000) // Update every minute
})

onUnmounted(() => {
  clearInterval(interval)
})

const countdown = computed(() => {
  const start = new Date(props.startsAt)
  const diff = start - now.value

  if (diff <= 0) return null // Plan has started

  const days = Math.floor(diff / (1000 * 60 * 60 * 24))
  const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))

  if (days > 0) {
    return `${days} día${days > 1 ? 's' : ''}, ${hours} hora${hours > 1 ? 's' : ''}`
  } else if (hours > 0) {
    return `${hours} hora${hours > 1 ? 's' : ''}, ${minutes} minuto${minutes > 1 ? 's' : ''}`
  } else {
    return `${minutes} minuto${minutes > 1 ? 's' : ''}`
  }
})
</script>
```

### Plan Start Notification Email

**New File:** `app/Mail/PlanStartedMail.php`

```php
<?php

namespace App\Mail;

use App\Models\Plan;
use Illuminate\Mail\Mailable;

class PlanStartedMail extends Mailable
{
    public function __construct(public Plan $plan) {}

    public function build()
    {
        return $this->subject('¡Tu plan Alfas ya está activo!')
            ->view('emails.plan-started');
    }
}
```

**New File:** `resources/views/emails/plan-started.blade.php`

```blade
<h1>¡Tu plan ya está activo!</h1>
<p>Hola,</p>
<p>Tu plan en {{ $plan->city->name ?? 'tu destino' }} ya está activo.</p>
<p>Tenés acceso hasta el {{ $plan->ending_at->format('d/m/Y') }}.</p>
<a href="{{ config('app.url') }}/client">Explorar negocios</a>
```

### Cron Job for Plan Start Notifications

**File:** `app/Console/Commands/NotifyPlanStarts.php`

```php
<?php

namespace App\Console\Commands;

use App\Mail\PlanStartedMail;
use App\Models\Plan;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

class NotifyPlanStarts extends Command
{
    protected $signature = 'plans:notify-starts';
    protected $description = 'Send email notifications for plans that just started';

    public function handle(): int
    {
        // Find plans that started in the last 10 minutes and haven't been notified
        $plans = Plan::where('active', true)
            ->where('starting_at', '<=', now())
            ->where('starting_at', '>=', now()->subMinutes(10))
            ->whereNull('start_notified_at')
            ->get();

        foreach ($plans as $plan) {
            Mail::to($plan->user_email)->send(new PlanStartedMail($plan));
            $plan->update(['start_notified_at' => now()]);
            $this->line("Notified: {$plan->user_email}");
        }

        $this->info("Sent {$plans->count()} plan start notifications.");
        return Command::SUCCESS;
    }
}
```

**Migration needed:** Add `start_notified_at` column to plans table.

**File:** `app/Console/Kernel.php`

```php
$schedule->command('plans:notify-starts')->everyTenMinutes();
```

### Marketplace Access (No Changes Needed)

Marketplace is already accessible via separate endpoints (`/api/marketplace/*`) that don't check plan status. Clients with scheduled plans can still:
- Browse marketplace products
- Purchase from marketplace

This is the existing behavior and requires no changes.

---

## Updated Files to Modify

### Backend
1. `app/Services/PlanService.php`
2. `app/Http/Controllers/PlanController.php`
3. `app/Http/Controllers/AgencyController.php`
4. `app/Http/Controllers/BusinessController.php`
5. `app/Http/Controllers/ProductController.php`
6. `app/Http/Controllers/PurchaseController.php`
7. `app/Console/Commands/NotifyPlanStarts.php` (NEW)
8. `app/Mail/PlanStartedMail.php` (NEW)
9. `resources/views/emails/plan-started.blade.php` (NEW)
10. `app/Console/Kernel.php`
11. `database/migrations/xxxx_add_start_notified_at_to_plans.php` (NEW)

### Frontend
1. `resources/js/components/common/AlfasPlanCard.vue`
2. `resources/js/components/dashboards/agency-components/CreateSale.vue`
3. `resources/js/components/dashboards/Client.vue`
4. `resources/js/stores/business.js`
5. `resources/js/services/api.js`
6. `resources/css/app.scss` (or scoped styles)

---

## Updated Testing Checklist

### Backend
- [ ] Client purchase with future start date creates correct plan
- [ ] Agency sale with future start date creates correct plan
- [ ] Host invitation with future start date works (already implemented)
- [ ] `businessesForClient()` returns businesses for scheduled plans
- [ ] `productsForClientBusiness()` blocks access for scheduled plans
- [ ] Purchase endpoint blocks purchases for scheduled plans
- [ ] `plans:notify-starts` command sends emails correctly
- [ ] Email not sent twice (start_notified_at check)

### Frontend
- [ ] Start date field appears in client purchase flow
- [ ] Start date field appears in agency sale flow
- [ ] Client dashboard shows businesses for scheduled plan
- [ ] Business cards are visually disabled for scheduled plan
- [ ] Clicking disabled business card does nothing
- [ ] Countdown timer displays correctly ("3 días, 5 horas")
- [ ] Countdown updates in real-time
- [ ] When countdown reaches zero, page auto-refreshes or enables businesses
- [ ] Marketplace remains accessible during scheduled period
