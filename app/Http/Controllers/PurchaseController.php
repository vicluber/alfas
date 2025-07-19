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
        $data = $request->validated();
        if (empty($data['user_id'])) {
            $data['user_id'] = auth()->id();
        }
        $purchase = Purchase::create($data);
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
