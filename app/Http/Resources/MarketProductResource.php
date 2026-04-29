<?php
namespace App\Http\Resources;
use Illuminate\Http\Resources\Json\JsonResource;

class MarketProductResource extends JsonResource
{
    public function toArray($request)
    {
        return [
            'id' => $this->id,
            'marketplace_price' => $this->getMarketplacePrice(),
            'status' => $this->status,
            'available_count' => $this->available_count ?? 1,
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
