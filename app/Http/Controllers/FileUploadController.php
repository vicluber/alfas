<?php
namespace App\Http\Controllers;

use Illuminate\Http\Request;

class FileUploadController extends Controller
{
    public function upload(Request $request)
    {
        // Validate the uploaded file before storing
        $validated = $request->validate([
            'file' => 'required|file|mimes:pdf,jpg,png|max:2048',
        ]);

        if ($request->hasFile('file')) {
            $file = $validated['file'];
            $storedFileName = $file->store('invoices', 'public'); // Save the file and get the path
            $originalFileName = $file->getClientOriginalName(); // Get the original file name

            return response()->json([
                'message' => 'File uploaded successfully',
                'stored_file_name' => $storedFileName, // Path with the hashed name
                'original_file_name' => $originalFileName, // Original file name
                'mime_type' => $file->getMimeType(),
            ], 200);
        }

        return response()->json(['message' => 'No file uploaded'], 400);
    }
}