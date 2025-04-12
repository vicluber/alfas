<?php

namespace App\Http\Controllers;

use App\Models\Purchase;
use App\Http\Requests\StorePurchaseRequest;
use App\Http\Requests\UpdatePurchaseRequest;
use App\Http\Resources\PurchaseResource;

class PurchaseController extends Controller
{
    public function index()
    {
        return PurchaseResource::collection(
            Purchase::with(['user', 'product'])->get()
        );
    }

    public function store(StorePurchaseRequest $request)
    {
        $purchase = Purchase::create($request->validated());
        return new PurchaseResource($purchase->load(['user', 'product']));
    }

    public function show(Purchase $purchase)
    {
        return new PurchaseResource($purchase->load(['user', 'product']));
    }

    public function update(UpdatePurchaseRequest $request, Purchase $purchase)
    {
        $purchase->update($request->validated());
        return new PurchaseResource($purchase->load(['user', 'product']));
    }

    public function destroy(Purchase $purchase)
    {
        $purchase->delete();
        return response()->noContent();
    }
}
