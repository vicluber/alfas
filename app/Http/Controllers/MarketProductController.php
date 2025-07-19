<?php
namespace App\Http\Controllers;
use App\Models\MarketProduct;
use App\Http\Resources\MarketProductResource;
use Illuminate\Http\Request;
use App\Models\Product;

class MarketProductController extends Controller
{
    public function index()
    {
        return MarketProductResource::collection(
            MarketProduct::with(['product.file'])->where('status', 'available')->get()
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'product_id' => 'required|exists:products,id',
        ]);
        $product = Product::findOrFail($request->product_id);
        $marketProduct = MarketProduct::create([
            'product_id' => $product->id,
            'user_id' => auth()->id(),
            'price' => $product->price,
            'status' => 'available',
        ]);
        return new MarketProductResource($marketProduct->load(['product.file', 'user']));
    }
}
