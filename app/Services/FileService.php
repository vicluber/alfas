<?php

namespace App\Services;

use App\Models\File;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class FileService
{
    /**
     * Create a file record from pre-uploaded file data.
     *
     * @param array $fileData
     * @return File
     * @throws \Illuminate\Validation\ValidationException
     */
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

        return File::create([
            'file_name' => $fileData['original_file_name'],
            'mime_type' => $fileData['mime_type'],
            'file_path' => $fileData['stored_file_name'],
        ]);
    }
}