<?php

namespace App\Services;

use App\Models\File;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class FileService
{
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