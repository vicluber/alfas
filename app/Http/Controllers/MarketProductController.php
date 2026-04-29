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
        $rows = MarketProduct::with(['product.file', 'product.categories', 'product.business.city', 'product.business.state'])
            ->where('status', 'available')
            ->whereHas('product.business', function($query) {
                $query->meetingMinimumDiscount()
                      ->meetingProductCount()
                      ->whereNotNull('mp_access_token')
                      ->whereNotNull('mp_user_id')
                      ->where(function($q) {
                          $q->whereNull('mp_token_expires_at')
                            ->orWhere('mp_token_expires_at', '>', now());
                      });
            })
            ->orderBy('expires_at')
            ->get()
            ->groupBy('product_id')
            ->map(function($group) {
                $representative = $group->first();
                $representative->available_count = $group->count();
                return $representative;
            })
            ->values();

        return MarketProductResource::collection($rows);
    }

    public function store(Request $request)
    {
        // FEATURE DISABLED - Manual marketplace selling temporarily disabled
        return response()->json([
            'message' => 'Esta funcionalidad está temporalmente deshabilitada.'
        ], 403);

        // Original code (disabled):
        // $request->validate([
        //     'product_id' => 'required|exists:products,id',
        // ]);
        // $product = Product::findOrFail($request->product_id);
        // $marketProduct = MarketProduct::create([
        //     'product_id' => $product->id,
        //     'user_id' => auth()->id(),
        //     'price' => $product->price,
        //     'status' => 'available',
        // ]);
        // return new MarketProductResource($marketProduct->load(['product.file', 'product.categories', 'user']));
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
}
