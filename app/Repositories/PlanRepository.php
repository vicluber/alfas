<?php

namespace App\Repositories;

use App\Models\Plan;

class PlanRepository
{
    /**
     * Create a new plan record.
     *
     * @param array $data
     * @return Plan
     */
    public function create(array $data): Plan
    {
        return Plan::create($data);
    }

    /**
     * Find a plan by ID.
     *
     * @param int $id
     * @return Plan|null
     */
    public function find(int $id): ?Plan
    {
        return Plan::find($id);
    }

    /**
     * Update a plan record.
     *
     * @param Plan $plan
     * @param array $data
     * @return Plan
     */
    public function update(Plan $plan, array $data): Plan
    {
        $plan->update($data);
        return $plan;
    }

    /**
     * Delete a plan record.
     *
     * @param Plan $plan
     * @return bool
     */
    public function delete(Plan $plan): bool
    {
        return $plan->delete();
    }
}