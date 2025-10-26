<?php
namespace App\Http\Controllers;
use App\Models\MarketProduct;
use App\Http\Resources\MarketProductResource;
use Illuminate\Http\Request;
use App\Models\Product;
use App\Models\Invoice;
use App\Models\MercadoPagoInvoice;
use App\Models\User;
use App\Models\AlfaModule;
use App\Services\MercadoPagoService;
use App\Services\RevenueDistributionService;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\DB;

class MarketProductController extends Controller
{
    protected MercadoPagoService $mercadoPago;

    public function __construct(MercadoPagoService $mercadoPago)
    {
        $this->mercadoPago = $mercadoPago;
    }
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

    /**
     * Get marketplace price for a specific market product
     * SECURITY: Server-side price calculation
     */
    public function getMarketplacePrice(Request $request)
    {
        $data = $request->validate([
            'market_product_id' => 'required|exists:market_products,id',
            'quantity' => 'integer|min:1'
        ]);

        $marketProduct = MarketProduct::with(['product.business.alfa_module'])
            ->where('id', $data['market_product_id'])
            ->where('status', 'available')
            ->firstOrFail();

        $quantity = $data['quantity'] ?? 1;
        $product = $marketProduct->product;
        
        // SECURITY: Calculate price server-side
        $marketplacePrice = $product->getMarketplacePrice($quantity);

        return response()->json([
            'market_product_id' => $marketProduct->id,
            'quantity' => $quantity,
            'marketplace_price' => $marketplacePrice,
            'original_price' => $product->price,
            'business_discount' => $product->discount,
            'marketplace_discount' => $product->discount - (($product->discount * ($product->business->alfa_module->market_markup ?? 50)) / 100)
        ]);
    }

    /**
     * Start MercadoPago payment for marketplace product purchase
     * This will create single invoice with marketplace split amounts
     */
    public function startMarketplaceMercadoPago(Request $request)
    {
        $data = $request->validate([
            'market_product_id' => 'required|exists:market_products,id',
            'quantity' => 'integer|min:1'
        ]);

        $data['user_id'] = auth()->id();
        $quantity = $data['quantity'] ?? 1;

        // Get marketplace product with all necessary relationships
        $marketProduct = MarketProduct::with(['product.business.alfa_module'])
            ->where('id', $data['market_product_id'])
            ->where('status', 'available')
            ->firstOrFail();

        $product = $marketProduct->product;
        
        // SECURITY: Calculate marketplace price server-side
        $marketplacePrice = $product->getMarketplacePrice($quantity);
        $data['total_price'] = $marketplacePrice;
        $data['product_id'] = $product->id; // For MercadoPago reference
        $data['is_marketplace'] = true; // Flag to identify marketplace purchases

        // Create MercadoPago preference for marketplace purchase
        $preference = $this->mercadoPago->createPreference($data, $product);

        $paymentUrl = $preference?->init_point ?? $preference?->sandbox_init_point;

        if (!$request->expectsJson()) {
            return redirect()->away($paymentUrl);
        }

        return response()->json([
            'payment_url' => $paymentUrl,
        ]);
    }
}
