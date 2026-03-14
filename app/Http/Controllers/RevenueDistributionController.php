<?php

namespace App\Http\Controllers;

use App\Http\Resources\RevenueDistributionResource;
use App\Models\RevenueDistribution;
use Illuminate\Http\Request;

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
            ->get();

        return RevenueDistributionResource::collection($distributions);
    }

    /**
     * Display revenue distributions for the authenticated agency user.
     */
    public function indexForAgency(Request $request)
    {
        $person = $request->user()->person;
        if (!$person) {
            throw new \Exception('No person record found for authenticated user');
        }

        $distributions = RevenueDistribution::with(['invoice', 'rule.alfaModule'])
            ->forReceiver($person->id)
            ->orderByDesc('created_at')
            ->get();

        return RevenueDistributionResource::collection($distributions);
    }

    /**
     * Display revenue distributions for the authenticated host user.
     */
    public function indexForHost(Request $request)
    {
        $person = $request->user()->person;
        if (!$person) {
            throw new \Exception('No person record found for authenticated user');
        }

        $distributions = RevenueDistribution::with(['invoice', 'rule.alfaModule'])
            ->forReceiver($person->id)
            ->orderByDesc('created_at')
            ->get();

        return RevenueDistributionResource::collection($distributions);
    }
}
