<?php

namespace App\Http\Controllers;

use App\Models\Item;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ItemController extends Controller
{
    public function index()
    {
        // Mengambil semua item beserta data kategorinya
        $items = Item::with('category')->get();
        return response()->json($items);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'category_id' => 'required|exists:categories,id',
            'name' => 'required|string|max:255',
            'stock' => 'required|integer|min:0'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        $item = Item::create([
            'category_id' => $request->category_id,
            'name' => $request->name,
            'stock' => $request->stock
        ]);

        return response()->json(['message' => 'Barang berhasil ditambahkan', 'data' => $item], 201);
    }

    public function show($id)
    {
        $item = Item::with('category')->find($id);
        if (!$item) return response()->json(['message' => 'Barang tidak ditemukan'], 404);
        return response()->json($item);
    }

    public function update(Request $request, $id)
    {
        $item = Item::find($id);
        if (!$item) return response()->json(['message' => 'Barang tidak ditemukan'], 404);

        $validator = Validator::make($request->all(), [
            'category_id' => 'sometimes|exists:categories,id',
            'name' => 'sometimes|string|max:255',
            'stock' => 'sometimes|integer|min:0'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        $item->update($request->all());

        return response()->json(['message' => 'Barang berhasil diupdate', 'data' => $item]);
    }

    public function destroy($id)
    {
        $item = Item::find($id);
        if (!$item) return response()->json(['message' => 'Barang tidak ditemukan'], 404);

        $item->delete();

        return response()->json(['message' => 'Barang berhasil dihapus']);
    }
}