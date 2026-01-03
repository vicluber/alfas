# Plan Timestamp Migration Notes

## Summary

Plan expiration now relies only on `starting_at`/`ending_at` timestamps for accurate 24-hour windows. Legacy `starting_date`/`ending_date` have been removed.

## Files Changed

- `database/migrations/2026_01_02_235900_add_plan_timestamps_to_plans_table.php`
  - Adds `starting_at` and `ending_at` timestamps and backfills existing plans.
- `database/migrations/2026_01_03_000100_drop_plan_date_columns.php`
  - Drops legacy `starting_date` and `ending_date` columns.
- `app/Models/Plan.php`
  - Adds `starting_at`/`ending_at` to `$fillable` and `$casts`.
- `app/Services/PlanService.php`
  - `calculatePlanDates()` now returns only timestamps.
  - Plan creation paths now write `starting_at`/`ending_at` only.
  - `checkPlanStatus()` uses timestamps only.
- `app/Services/SaleService.php`
  - Uses timestamps for agency plan creation and preferences.
- `app/Console/Commands/ExpirePlans.php`
  - Expires using `ending_at <= now()` with date fallback.
- `app/Console/Kernel.php`
  - Scheduler runs `plans:expire` every 10 minutes.
- `app/Models/User.php`
  - Active plan queries use timestamps only.
- `app/Http/Controllers/BusinessController.php`
  - Plan validation uses timestamps only.
- `app/Http/Controllers/ProductController.php`
  - Plan validation uses timestamps only.
- `app/Http/Resources/PlanResource.php`
  - Exposes `starting_at`/`ending_at` in API responses (no legacy dates).

## Suggested Safety Checks

- Run a one-off query to confirm no null timestamps:
  ```sql
  SELECT COUNT(*) AS missing_timestamps
  FROM plans
  WHERE starting_at IS NULL OR ending_at IS NULL;
  ```
- Verify `plans:expire` is running every 10 minutes in production.
