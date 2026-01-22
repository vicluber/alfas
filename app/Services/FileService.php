<?php

namespace App\Services;

use App\Models\File;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class FileService
{
    /**
     * Get the storage disk to use.
     * Uses FTP if configured, otherwise falls back to 'public'.
     */
    private function getStorageDisk(): string
    {
        if (config('filesystems.disks.ftp.host')) {
            return 'ftp';
        }

        return 'public';
    }

    /**
     * Delete a file from storage and database.
     */
    public function delete(int $fileId): bool
    {
        $file = File::find($fileId);

        if (!$file) {
            return false;
        }

        $disk = $this->getStorageDisk();

        // Delete file from storage (FTP or local)
        if ($file->file_path && Storage::disk($disk)->exists($file->file_path)) {
            Storage::disk($disk)->delete($file->file_path);
        }

        // Delete database record
        $file->delete();

        return true;
    }

    public function createFromFileData(array $fileData): File
    {
        $rules = [
            'original_file_name' => 'required|string|max:255',
            'mime_type' => 'required|string|max:255',
            'stored_file_name' => 'required|string|max:255',
        ];

        $validator = Validator::make($fileData, $rules);

        if ($validator->fails()) {
            throw new ValidationException($validator);
        }

        $file = File::create([
            'file_name' => $fileData['original_file_name'],
            'mime_type' => $fileData['mime_type'],
            'file_path' => $fileData['stored_file_name'],
        ]);
        return $file;      
    }
}