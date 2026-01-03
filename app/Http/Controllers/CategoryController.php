<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCategoryRequest;
use App\Http\Requests\UpdateCategoryRequest;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $categories = Category::active()->with('products')->get();
        
        return CategoryResource::collection($categories);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreCategoryRequest $request)
    {
        $user = auth()->user();

        // Only admin can create categories
        if (!$user->hasRole('admin')) {
            return response()->json(['message' => 'Solo los administradores pueden crear categorías.'], 403);
        }

        $validatedData = $request->validated();
        $category = Category::create($validatedData);

        return new CategoryResource($category->load('products'));
    }

    /**
     * Display the specified resource.
     */
    public function show(Category $category)
    {
        return new CategoryResource($category->load('products'));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateCategoryRequest $request, Category $category)
    {
        $user = auth()->user();

        // Only admin can update categories
        if (!$user->hasRole('admin')) {
            return response()->json(['message' => 'Solo los administradores pueden actualizar categorías.'], 403);
        }

        $validatedData = $request->validated();
        $category->update($validatedData);

        return new CategoryResource($category->load('products'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Category $category)
    {
        $user = auth()->user();

        // Only admin can delete categories
        if (!$user->hasRole('admin')) {
            return response()->json(['message' => 'Solo los administradores pueden eliminar categorías.'], 403);
        }

        $category->delete();

        return response()->json(['message' => 'Categoría eliminada exitosamente.']);
    }

    /**
     * Get all active categories for frontend dropdowns
     */
    public function active()
    {
        $categories = Category::active()
            ->with('alfaModule:id,name')
            ->get(['id', 'name', 'slug', 'color', 'icon', 'is_active', 'alfa_module_id', 'created_at', 'updated_at']);

        return CategoryResource::collection($categories);
    }

    /**
     * Get active categories filtered by alfa module
     */
    public function byModule($alfaModuleId)
    {
        $categories = Category::active()
            ->forModule($alfaModuleId)
            ->get(['id', 'name', 'slug', 'color', 'icon', 'is_active', 'alfa_module_id', 'created_at', 'updated_at']);

        return CategoryResource::collection($categories);
    }
}
