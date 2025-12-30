<?php
namespace App\Http\Resources;
use Illuminate\Http\Resources\Json\JsonResource;

class MarketProductResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'marketplace_price' => $this->getMarketplacePrice(), // Calculated dynamically
            'status' => $this->status,
            'seller_type' => $this->seller_type,
            'product' => new ProductResource($this->whenLoaded('product')),
            'user' => $this->whenLoaded('user', function() {
                return [
                    'id' => $this->user->id,
                    'username' => $this->user->username,
                ];
            }),
            'created_at' => $this->created_at,
        ];
    }
}
