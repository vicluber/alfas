<?php

namespace App\Services;

use App\Models\RevenueDistribution;
use Illuminate\Support\Facades\DB;
use Exception;

class CreditService
{
    const MINIMUM_CASH_OUT = 50.00;

    /**
     * Get available credit balance for a person (processed revenue - withdrawn)
     *
     * @param int $personId
     * @return float
     */
    public function getAvailableCredit(int $personId): float
    {
        $result = DB::table('revenue_distributions')
            ->where('receiver_person_id', $personId)
            ->where('status', 'processed')
            ->whereNull('withdrawn_at')
            ->sum('amount');

        return (float) $result;
    }

    /**
     * Get pending credit (distributions that haven't been processed yet)
     *
     * @param int $personId
     * @return float
     */
    public function getPendingCredit(int $personId): float
    {
        $result = DB::table('revenue_distributions')
            ->where('receiver_person_id', $personId)
            ->where('status', 'pending')
            ->sum('amount');

        return (float) $result;
    }

    /**
     * Get lifetime earnings (all processed distributions, including withdrawn)
     *
     * @param int $personId
     * @return float
     */
    public function getLifetimeEarnings(int $personId): float
    {
        $result = DB::table('revenue_distributions')
            ->where('receiver_person_id', $personId)
            ->where('status', 'processed')
            ->sum('amount');

        return (float) $result;
    }

    /**
     * Get total withdrawn amount
     *
     * @param int $personId
     * @return float
     */
    public function getTotalWithdrawn(int $personId): float
    {
        $result = DB::table('revenue_distributions')
            ->where('receiver_person_id', $personId)
            ->where('status', 'processed')
            ->whereNotNull('withdrawn_at')
            ->sum('amount');

        return (float) $result;
    }

    /**
     * Get withdrawal history for a person
     *
     * @param int $personId
     * @return \Illuminate\Support\Collection
     */
    public function getWithdrawalHistory(int $personId)
    {
        return DB::table('revenue_distributions')
            ->select(
                'withdrawn_at',
                DB::raw('SUM(amount) as total_amount'),
                DB::raw('COUNT(*) as distribution_count')
            )
            ->where('receiver_person_id', $personId)
            ->where('status', 'processed')
            ->whereNotNull('withdrawn_at')
            ->groupBy('withdrawn_at')
            ->orderBy('withdrawn_at', 'desc')
            ->get();
    }

    /**
     * Get detailed credit information for a person
     *
     * @param int $personId
     * @return array
     */
    public function getCreditSummary(int $personId): array
    {
        return [
            'available_credit' => $this->getAvailableCredit($personId),
            'pending_credit' => $this->getPendingCredit($personId),
            'lifetime_earnings' => $this->getLifetimeEarnings($personId),
            'total_withdrawn' => $this->getTotalWithdrawn($personId),
            'minimum_cash_out' => self::MINIMUM_CASH_OUT,
            'can_cash_out' => $this->canCashOut($personId),
        ];
    }

    /**
     * Check if a person can cash out (meets minimum amount)
     *
     * @param int $personId
     * @return bool
     */
    public function canCashOut(int $personId): bool
    {
        return $this->getAvailableCredit($personId) >= self::MINIMUM_CASH_OUT;
    }

    /**
     * Process cash out using FIFO (First In, First Out) method
     *
     * @param int $personId
     * @param float $amount
     * @return array
     * @throws Exception
     */
    public function processCashOut(int $personId, float $amount): array
    {
        // Validate minimum amount
        if ($amount < self::MINIMUM_CASH_OUT) {
            throw new Exception("Minimum cash out amount is $" . self::MINIMUM_CASH_OUT);
        }

        // Check available credit
        $availableCredit = $this->getAvailableCredit($personId);
        if ($amount > $availableCredit) {
            throw new Exception("Insufficient credit. Available: $" . number_format($availableCredit, 2));
        }

        DB::beginTransaction();

        try {
            // Get processed distributions that haven't been withdrawn (FIFO order)
            $distributions = RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'processed')
                ->whereNull('withdrawn_at')
                ->orderBy('processed_at', 'asc') // FIFO: oldest first
                ->orderBy('id', 'asc') // Secondary sort for consistency
                ->get();

            $remainingAmount = $amount;
            $withdrawnDistributions = [];
            $currentTime = now();

            foreach ($distributions as $distribution) {
                if ($remainingAmount <= 0) {
                    break;
                }

                // Mark this distribution as withdrawn
                $distribution->update(['withdrawn_at' => $currentTime]);
                $withdrawnDistributions[] = [
                    'id' => $distribution->id,
                    'amount' => $distribution->amount,
                    'invoice_id' => $distribution->invoice_id,
                ];

                $remainingAmount -= $distribution->amount;
            }

            DB::commit();

            return [
                'success' => true,
                'withdrawn_amount' => $amount,
                'withdrawn_at' => $currentTime,
                'distributions_count' => count($withdrawnDistributions),
                'distributions' => $withdrawnDistributions,
                'remaining_credit' => $this->getAvailableCredit($personId),
            ];

        } catch (Exception $e) {
            DB::rollBack();
            throw new Exception("Cash out processing failed: " . $e->getMessage());
        }
    }

    /**
     * Get distributions eligible for cash out (for preview/debugging)
     *
     * @param int $personId
     * @param float $amount
     * @return \Illuminate\Support\Collection
     */
    public function getEligibleDistributionsForCashOut(int $personId, float $amount)
    {
        $distributions = RevenueDistribution::where('receiver_person_id', $personId)
            ->where('status', 'processed')
            ->whereNull('withdrawn_at')
            ->orderBy('processed_at', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        $selectedDistributions = collect();
        $remainingAmount = $amount;

        foreach ($distributions as $distribution) {
            if ($remainingAmount <= 0) {
                break;
            }

            $selectedDistributions->push($distribution);
            $remainingAmount -= $distribution->amount;
        }

        return $selectedDistributions;
    }

    /**
     * Get total unwithdrawn revenue for a person (includes pending and processed but not withdrawn)
     *
     * @param int $personId
     * @return float
     */
    public function getUnwithdrawnRevenue(int $personId): float
    {
        $result = DB::table('revenue_distributions')
            ->where('receiver_person_id', $personId)
            ->whereNull('withdrawn_at')
            ->sum('amount');

        return (float) $result;
    }

    /**
     * Admin-initiated transfer of all unwithdrawn revenue to user's MercadoPago account
     *
     * @param int $personId
     * @param string $mpAlias
     * @return array
     * @throws Exception
     */
    public function adminTransferRevenue(int $personId, string $mpAlias): array
    {
        $totalAmount = $this->getUnwithdrawnRevenue($personId);

        if ($totalAmount <= 0) {
            throw new Exception("No unwithdrawn revenue available for this user.");
        }

        DB::beginTransaction();

        try {
            // Get all unwithdrawn distributions (both pending and processed)
            $distributions = RevenueDistribution::where('receiver_person_id', $personId)
                ->whereNull('withdrawn_at')
                ->orderBy('created_at', 'asc')
                ->get();

            // TODO: Integrate with MercadoPago Money Transfer API
            // This requires implementing:
            // 1. MercadoPago Money Transfer or Account Money withdrawal
            // 2. Transfer to user's mp_alias
            // 3. Transfer status tracking and error handling
            // 4. Rollback mechanism if transfer fails
            // For now, we just mark the distributions as withdrawn

            $currentTime = now();

            foreach ($distributions as $distribution) {
                // Mark as processed if it was pending, and set withdrawn_at
                $distribution->update([
                    'status' => 'processed',
                    'processed_at' => $distribution->processed_at ?? $currentTime,
                    'withdrawn_at' => $currentTime,
                ]);
            }

            DB::commit();

            return [
                'success' => true,
                'message' => 'Revenue transferred successfully',
                'amount' => $totalAmount,
                'distributions_count' => $distributions->count(),
                'transferred_at' => $currentTime,
                'mp_alias' => $mpAlias,
            ];

        } catch (Exception $e) {
            DB::rollBack();
            throw new Exception("Revenue transfer failed: " . $e->getMessage());
        }
    }
}