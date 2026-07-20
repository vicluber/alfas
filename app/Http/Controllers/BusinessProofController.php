<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Mail;
use App\Models\File;
use App\Models\User;
use App\Mail\BusinessProofSubmissionMail;
use App\Services\PlanService;

class BusinessProofController extends Controller
{
    protected PlanService $planService;

    public function __construct(PlanService $planService)
    {
        $this->planService = $planService;
    }
    public function submit(Request $request)
    {
        // Validate the request - all fields are mandatory except neighborhood
        $validated = $request->validate([
            'client_email' => 'required|email|max:255',
            'file' => 'required|array',
            'file.stored_file_name' => 'required|string',
            'file.original_file_name' => 'required|string',
            'file.mime_type' => 'required|string',
            'state_id' => 'required|exists:states,id',
            'city_id' => 'required|exists:cities,id',
            'neighborhood_id' => 'nullable|exists:neighborhoods,id',
            'destination_city_id' => 'required|exists:cities,id',
            'destination_neighborhood_id' => 'nullable|exists:neighborhoods,id',
        ], [
            'client_email.required' => 'El email del cliente es obligatorio.',
            'client_email.email' => 'El email del cliente debe ser válido.',
            'file.required' => 'El documento comprobante es obligatorio.',
            'state_id.required' => 'La provincia es obligatoria.',
            'state_id.exists' => 'La provincia seleccionada no es válida.',
            'city_id.required' => 'La ciudad es obligatoria.',
            'city_id.exists' => 'La ciudad seleccionada no es válida.',
            'neighborhood_id.exists' => 'El barrio seleccionado no es válido.',
            'destination_city_id.required' => 'El destino del plan es obligatorio.',
            'destination_city_id.exists' => 'El destino seleccionado no es válido.',
        ]);

        // Get the authenticated external user
        $externalUser = Auth::user();
        
        // Ensure user is external_user role
        if ($externalUser->role !== 'external_user') {
            return response()->json([
                'message' => 'Access denied. Only external users can submit business proofs.'
            ], 403);
        }

        try {
            // Create file record in database
            $fileRecord = File::create([
                'file_path' => $validated['file']['stored_file_name'],
                'file_name' => $validated['file']['original_file_name'],
                'mime_type' => $validated['file']['mime_type'],
            ]);

            // Send email notification to admin
            $emailData = [
                'external_user' => $externalUser,
                'client_email' => $validated['client_email'],
                'file' => $fileRecord,
                'download_url' => \URL::signedRoute('download-business-proof', ['file' => $fileRecord->id]),
                'invite_client_url' => \URL::signedRoute('invite-client-from-email', [
                    'client_email' => $validated['client_email'],
                    'external_user_id' => $externalUser->id,
                    'alfa_module_id' => $externalUser->alfa_module_id ?? 1,
                    'file_id' => $fileRecord->id,
                    'state_id' => $validated['state_id'],
                    'city_id' => $validated['city_id'],
                    'neighborhood_id' => $validated['neighborhood_id'] ?? null,
                    'destination_city_id' => $validated['destination_city_id'],
                    'destination_neighborhood_id' => $validated['destination_neighborhood_id'] ?? null
                ]),
            ];

            Mail::to(config('mail.admin_address'))->send(new BusinessProofSubmissionMail($emailData));

            return response()->json([
                'message' => 'Business proof submitted successfully',
                'file_id' => $fileRecord->id,
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Error submitting business proof: ' . $e->getMessage()
            ], 500);
        }
    }

    public function download($fileId)
    {
        // Public download with signed URL (from email links)
        try {
            $file = File::findOrFail($fileId);
            
            // Check if file exists (files are stored in public disk)
            if (!\Storage::disk('public')->exists($file->file_path)) {
                return response()->json(['message' => 'File not found'], 404);
            }

            // Return file download response
            return \Storage::disk('public')->download($file->file_path, $file->file_name);

        } catch (\Exception $e) {
            return response()->json(['message' => 'Error downloading file'], 500);
        }
    }

    public function adminDownload($fileId)
    {
        // Admin-only download (for dashboard access)
        $user = Auth::user();
        if ($user->role !== 'admin') {
            return response()->json(['message' => 'Access denied'], 403);
        }

        try {
            $file = File::findOrFail($fileId);
            
            // Check if file exists (files are stored in public disk)
            if (!\Storage::disk('public')->exists($file->file_path)) {
                return response()->json(['message' => 'File not found'], 404);
            }

            // Return file download response
            return \Storage::disk('public')->download($file->file_path, $file->file_name);

        } catch (\Exception $e) {
            return response()->json(['message' => 'Error downloading file'], 500);
        }
    }

    public function inviteClientFromEmail(Request $request)
    {
        // Validate the signed URL parameters
        $validated = $request->validate([
            'client_email' => 'required|email',
            'external_user_id' => 'required|exists:users,id',
            'alfa_module_id' => 'required|exists:alfa_modules,id',
            'file_id' => 'required|exists:files,id',
            'state_id' => 'required|exists:states,id',
            'city_id' => 'required|exists:cities,id',
            'neighborhood_id' => 'nullable|exists:neighborhoods,id',
            'destination_city_id' => 'required|exists:cities,id',
            'destination_neighborhood_id' => 'nullable|exists:neighborhoods,id',
        ]);

        try {
            // Get the external user for context
            $externalUser = User::findOrFail($validated['external_user_id']);
            
            // Create plan invitation data
            $invitationData = [
                'user_email' => $validated['client_email'],
                'alfa_module_id' => $validated['alfa_module_id'],
                'invitation_source' => 'external_user_recommendation',
                'external_user_id' => $validated['external_user_id'],
                // Link the business proof document that led to this invitation
                'file_id' => $validated['file_id'],
                // Use client's geographic info for revenue distribution
                'temp_state_id' => $validated['state_id'],
                'temp_city_id' => $validated['city_id'],
                'temp_neighborhood_id' => $validated['neighborhood_id'] ?? null,
                // Destination where the plan will be used
                'destination_city_id' => $validated['destination_city_id'],
                'destination_neighborhood_id' => $validated['destination_neighborhood_id'] ?? null,
            ];

            // Use PlanService to create the invitation
            $result = $this->planService->createPlanInvitation($invitationData);

            // Return a success page/response
            return response()->view('emails.invitation_sent_confirmation', [
                'client_email' => $validated['client_email'],
                'external_user_name' => $externalUser->person->first_name . ' ' . $externalUser->person->last_name,
                'alfa_module_name' => $externalUser->alfaModule->name ?? 'No especificado',
                'message' => 'Plan invitation sent successfully!'
            ]);

        } catch (\Exception $e) {
            return response()->view('emails.invitation_error', [
                'error_message' => 'Error sending invitation: ' . $e->getMessage()
            ], 500);
        }
    }
}