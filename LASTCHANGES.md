# Last Changes

## 2025-11-30 - UI Translation to Spanish & Revenue Distribution Rules Cleanup

### Admin UI Translation to Spanish 

**What we did:**
- Translated ALL English labels visible to admin users to Spanish
- **"Platform" ’ "Alfas"** everywhere (labels, dropdowns, tooltips)
- **"Markup" ’ "Sobrecargo"** in all contexts
- User role labels translated:
  - Business ’ Negocios
  - Agent ’ Agente
  - Reseller ’ Revendedor
  - Host ’ Locatario
- Location context labels: Client Location ’ Ubicación del Cliente, etc.
- Geographic scope labels: Neighborhood ’ Barrio, City ’ Ciudad, State ’ Provincia, Country ’ País
- Amount source labels: platform_markup_amount ’ Sobrecargo de Alfas, etc.
- Standardized all N/A and N/D placeholders to S/D (Sin Datos)

**Files modified:**
- Backend dropdown options: `app/Http/Controllers/RevenueDistributionRuleController.php`
- Frontend components:
  - `RevenueDistributionRulesTable.vue`
  - `RevenueDistributionsTable.vue` (with BIG WARNING comment - temporary table translations)
  - `AlfaModulesTable.vue`
  - `ProductsTable.vue`

### Revenue Distribution Rules - Frontend Cleanup   PARTIAL

**What we did:**

1. **Alfa Module dropdown - Made Required**
   - Removed "Global (Sin módulo específico)" null option
   - Made `alfa_module_id` mandatory in frontend validation
   - Users must now select a specific Alfa Module

2. **Amount Source dropdown - Filtered Options**
   - Removed from frontend dropdown:
     - Subtotal
     - Impuestos (tax_amount)
     - Descuento del Negocio (business_discount_amount)
     - Precio Original (original_price)
   - Only showing:
     - Total Pagado (total_paid)
     - Precio Esperado del Negocio (business_expected_price)
     - Sobrecargo de Alfas (platform_markup_amount)

**  IMPORTANT - PENDING BACKEND CLEANUP:**

All changes above are **FRONTEND ONLY**. The backend still has:
- Backend validation allows null `alfa_module_id`
- Backend still returns all 7 amount_source options
- Backend database/migrations may still reference removed options

**TODO - Backend Cleanup Needed:**
- [ ] Update backend validation for `alfa_module_id` (require it or decide on null strategy)
- [ ] Remove or deprecate unused amount_source options from backend
- [ ] Check database for existing rules using removed amount_source values
- [ ] Update backend options endpoint to only return filtered options
- [ ] Decide on migration strategy for existing data using removed options
- [ ] Update any backend logic that references subtotal, tax_amount, business_discount_amount, original_price

**Files modified (frontend only):**
- `resources/js/components/dashboards/administrator-components/RevenueDistributionRulesTable.vue`
