<?php
namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class FileUploadController extends Controller
{
    /**
     * Get the storage disk to use for uploads.
     * Uses FTP if configured, otherwise falls back to 'public'.
     */
    private function getStorageDisk(): string
    {
        // Use FTP if host is configured
        if (config('filesystems.disks.ftp.host')) {
            return 'ftp';
        }

        return 'public';
    }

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
            $disk = $this->getStorageDisk();

            // Save the file in the specified folder
            $storedFileName = $file->store($folder, $disk);
            $originalFileName = $file->getClientOriginalName();

            // Build the full URL for the uploaded file
            $externalUrl = config('filesystems.external_storage_url');
            $fullUrl = $externalUrl
                ? rtrim($externalUrl, '/') . '/' . $storedFileName
                : '/storage/' . $storedFileName;

            return response()->json([
                'message' => 'File uploaded successfully',
                'stored_file_name' => $storedFileName,
                'original_file_name' => $originalFileName,
                'mime_type' => $file->getMimeType(),
                'full_url' => $fullUrl,
            ], 200);
        }

        return response()->json(['message' => 'No file uploaded'], 400);
    }
}