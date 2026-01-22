# Earnings Calculator for Business Products

## Overview

The product creation and editing forms (`CreateProduct.vue`, `EditProduct.vue`) include a real-time earnings calculator that shows businesses how much they'll receive from sales.

## Location

- `resources/js/components/dashboards/business-components/CreateProduct.vue`
- `resources/js/components/dashboards/business-components/EditProduct.vue`

## What It Shows

The calculator displays three values that update live as the business types:

### 1. Cliente con Plan paga (Plan Owner Pays)
The price after the full discount is applied - what a client with a plan pays.

```
planOwnerPrice = price * (1 - discount / 100)
```

### 2. Vos recibis (venta Plan) - Seller Receives from Plan Sale
What the business receives after MercadoPago's 4% transaction fee.

```
sellerReceivesPlan = planOwnerPrice * (1 - 0.04)
```

### 3. Vos recibis (venta Marketplace) - Seller Receives from Marketplace Sale
What the business receives when the product is sold through the marketplace (El Rincon). This is lower because:
- The platform takes a markup (reduces the discount for marketplace buyers)
- MercadoPago's 4% fee is calculated on the higher marketplace price

```
marketplaceDiscount = discount - (discount * platformMarkup / 100)
marketplacePrice = price * (1 - marketplaceDiscount / 100)
sellerReceivesMarketplace = planOwnerPrice - (marketplacePrice * 0.04)
```

## Example Calculation

**Input:** Price = $1,000, Discount = 40%, Platform Markup = 50%

| Value | Calculation | Result |
|-------|-------------|--------|
| Plan owner pays | 1000 × (1 - 0.40) | $600 |
| Seller receives (plan) | 600 × 0.96 | $576 |
| Marketplace discount | 40 - (40 × 0.50) | 20% |
| Marketplace price | 1000 × (1 - 0.20) | $800 |
| Seller receives (marketplace) | 600 - (800 × 0.04) | $568 |

## Technical Implementation

### Reactive Updates
The calculator uses Vue refs that update via `@value-change` events from the form fields:

```vue
<PriceField @value-change="(val) => currentPrice = val" />
<DiscountPriceField @value-change="(val) => currentDiscount = val" />
```

### Platform Markup Source
The markup comes from the business's Alfa Module:

```javascript
const marketMarkup = computed(() => businessStore.businessAlfaModule?.market_markup || 50);
```

### Form Field Events
The `@value-change` event is emitted by:
- `NumberField.vue` → `PriceField.vue`
- `DecimalInputField.vue` → `DiscountPriceField.vue`

These components emit the event on `@update:modelValue` from PrimeVue's InputNumber.

## Styling

The calculator uses a card-style layout with color-coded items:
- **Gray border**: Plan owner pays (informational)
- **Yellow/Gold border**: Seller receives (highlighted values)

Styles are defined in scoped SCSS within each component.
