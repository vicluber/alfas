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

        // Folder where the file should be stored. Defaults to 'invoices'
        $folder = $request->input('folder', 'invoices');

        if ($request->hasFile('file')) {
            $file = $validated['file'];
            // Save the file in the specified folder inside the public disk
            $storedFileName = $file->store($folder, 'public');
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