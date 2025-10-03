# Alfas Project - Cleanup TODO

This file documents features and code that may be obsolete or unused and could be candidates for removal in future cleanup efforts.

## 🧹 Features Potentially Ready for Removal

### 1. Module-Assignments System

**Status**: 🔴 **Likely Obsolete - High Priority for Removal**

**What it was intended for**:
- Assign Alfa Modules (Tourism vs Cosmetics) to specific geographic locations (states, cities, neighborhoods)
- Control which geographic areas have access to which business modules
- Example: Assign Tourism module to Bariloche, Cosmetics module to CABA

**Current Reality**:
- ❌ **Unused**: `modulables` table is empty (0 records)
- ❌ **Redundant**: Current system directly assigns modules to users and businesses
- ❌ **Not Integrated**: Not used by the destination filtering system we implemented
- ❌ **Over-Engineered**: Geographic assignments add unnecessary complexity

**Current Working System**:
- ✅ Users have `alfa_module_id` (Tourism=1, Cosmetics=2)
- ✅ Businesses have `alfa_module_id` 
- ✅ Destination filtering matches user module to business module directly
- ✅ Simple, functional, and actively used

**Files/Components to Remove**:
```
Backend:
- app/Http/Controllers/ModuleAssignmentController.php
- routes/api.php (module assignment routes)
- database/migrations/*_create_modulables_table.php
- app/Models/AlfaModule.php (geographic relationship methods)

Frontend:
- resources/js/components/dashboards/administrator-components/ModuleAssignments.vue
- resources/js/components/dashboards/administrator-components/AdminSideBarMenu.vue (menu item)
- resources/js/services/api.js (module assignment methods)

Database:
- modulables table
```

**Estimated Cleanup Effort**: Medium (2-3 hours)
**Risk Level**: Low (unused feature)
**Recommendation**: Remove in next cleanup sprint

---

## 📋 Guidelines for Adding New Cleanup Items

When adding new items to this list, include:

1. **Status**: 🔴 High Priority / 🟡 Medium Priority / 🟢 Low Priority
2. **What it was intended for**: Original purpose
3. **Current Reality**: Why it might be obsolete
4. **Files/Components involved**: What would need to be removed
5. **Estimated Cleanup Effort**: Time/complexity estimate
6. **Risk Level**: Impact of removal
7. **Recommendation**: When/if to remove

---

## 🔍 How to Identify Cleanup Candidates

Look for:
- **Unused Database Tables**: Tables with 0 records that aren't actively used
- **Dead Routes**: API endpoints not called by frontend
- **Orphaned Components**: Vue components not imported/used anywhere
- **Legacy Features**: Features superseded by newer implementations
- **Commented Code**: Large blocks of commented-out code
- **Duplicate Logic**: Multiple implementations of the same functionality

---

## ✅ Completed Cleanups

*(Document successful cleanups here for reference)*

---

**Last Updated**: October 2024  
**Next Review**: When adding new major features or during quarterly cleanup sprints