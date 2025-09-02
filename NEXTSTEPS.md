# Next Steps - Tourist Role Analysis & Refactoring

## Current System Analysis

The system currently has both `tourist` and `external_user` roles with overlapping functionality:

### Tourist Role Current Usage:
1. **API Access**: `/tourist` routes handle purchases, product access, and business listings
2. **UI Experience**: Tourist dashboard shows local businesses + marketplace tabs  
3. **Data Hydration**: `hydrateStores.js` loads business listings for their city
4. **Registration Flow**: Plan invitations from agencies create users as tourists (PlanController.php:98)
5. **Security**: Role-based middleware protects endpoints (`role:tourist,external_user` in api.php:91)

### External User Current Usage:
1. **Direct Plan Purchase**: Can buy plans without agency invitation
2. **Conditional Dashboard**: Shows different UI based on active plan status
3. **Shared API Access**: Uses same `/tourist` endpoints as tourists
4. **Global Marketplace**: Access to marketplace without local business focus

## Proposed Changes

### Consider Removing Tourist Role

**Why it might not make sense anymore:**
- Both roles access the same API endpoints (`/tourist` routes)
- Both can purchase products and access marketplace
- The distinction is mainly in registration flow (agency invitation vs direct purchase)
- Plan status checking now provides better access control than role-based checks

### Potential Refactoring Approach:

1. **Merge into single `external_user` role**
   - All users start as `external_user`
   - Access determined by active plan status rather than role
   - Simplifies authentication and routing logic

2. **Update API Routes**
   - Rename `/tourist` prefix to `/user` or `/customer`
   - Update middleware to only check `external_user` role
   - Remove tourist role from all validations

3. **Simplify Registration Flows**
   - Agency invitations create `external_user` instead of `tourist`
   - Remove role upgrade logic completely
   - Focus on plan status for feature access

4. **Update Components**
   - Merge Tourist.vue functionality into External.vue conditional rendering
   - Base UI on plan status and user preferences rather than role
   - Maintain local business access through city-based filtering

### Files That Would Need Updates:

- `routes/api.php` - Update middleware and route prefixes
- `PlanController.php` - Remove tourist role creation
- `router/index.js` - Merge tourist and external routes
- `Index.vue` - Remove tourist role routing
- Database migrations - Update role enum
- All request validation files - Remove tourist from allowed roles
- `hydrateStores.js` - Merge tourist and external_user data loading

### Benefits of This Change:

1. **Simplified Architecture** - One user type with plan-based access
2. **Better UX** - Access based on what user has purchased, not arbitrary role
3. **Easier Maintenance** - Less role-specific logic to maintain
4. **More Flexible** - Users can access features based on current plan status
5. **Cleaner Code** - Remove duplicate logic between roles

## Recommendation

**Proceed with tourist role removal** - the plan status checking provides better access control and the role distinction adds unnecessary complexity without clear benefits.