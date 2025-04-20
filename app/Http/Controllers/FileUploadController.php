<?php
namespace App\Http\Controllers;

use Illuminate\Http\Request;

class FileUploadController extends Controller
{
    public function upload(Request $request)
    {
        if ($request->hasFile('file')) {
            $file = $request->file('file');
            $path = $file->store('uploads', 'public');
            return response()->json(['message' => 'File uploaded successfully', 'path' => $path], 200);
        }

        return response()->json(['message' => 'No file uploaded'], 400);
    }
}