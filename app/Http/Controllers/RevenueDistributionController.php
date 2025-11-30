<?php

namespace App\Http\Controllers;

use App\Http\Resources\RevenueDistributionResource;
use App\Models\RevenueDistribution;

class RevenueDistributionController extends Controller
{
    /**
     * Display a listing of revenue distributions for admin review.
     */
    public function index()
    {
        $distributions = RevenueDistribution::with([
            'invoice.buyer',
            'invoice.seller',
            'rule.alfaModule',
            'receiverPerson',
        ])
            ->orderByDesc('created_at')
            ->limit(500)
            ->get();

        return RevenueDistributionResource::collection($distributions);
    }
}
