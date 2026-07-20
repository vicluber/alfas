<?php

namespace App\Http\Controllers;

use App\Services\CreditService;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Mail;
use App\Mail\CreditWithdrawalRequestMail;
use App\Mail\CreditWithdrawalConfirmationMail;
use App\Mail\CreditTransferCompletedMail;
use Exception;

class CreditController extends Controller
{
    protected $creditService;

    public function __construct(CreditService $creditService)
    {
        $this->creditService = $creditService;
    }

    /**
     * Get credit summary for the authenticated user
     *
     * @return JsonResponse
     */
    public function index(): JsonResponse
    {
        try {
            $user = Auth::user();
            $personId = $user->person->id;

            $creditSummary = $this->creditService->getCreditSummary($personId);

            // Add requested amount (pending withdrawal requests)
            $requestedAmount = \App\Models\RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'withdrawal_requested')
                ->whereNull('withdrawn_at')
                ->sum('amount');

            $creditSummary['requested_amount'] = (float) $requestedAmount;

            return response()->json([
                'success' => true,
                'data' => $creditSummary
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error retrieving credit information: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get withdrawal history for the authenticated user
     *
     * @return JsonResponse
     */
    public function withdrawalHistory(): JsonResponse
    {
        try {
            $user = Auth::user();
            $personId = $user->person->id;
            
            $history = $this->creditService->getWithdrawalHistory($personId);
            
            return response()->json([
                'success' => true,
                'data' => $history
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error retrieving withdrawal history: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Process a cash out request
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function cashOut(Request $request): JsonResponse
    {
        $request->validate([
            'amount' => 'required|numeric|min:' . CreditService::MINIMUM_CASH_OUT,
        ]);

        try {
            $user = Auth::user();
            $personId = $user->person->id;
            $amount = (float) $request->amount;
            
            // Process the cash out
            $result = $this->creditService->processCashOut($personId, $amount);
            
            // TODO: Integrate with MercadoPago Money Transfer API
            // This requires implementing:
            // 1. MercadoPago Money Transfer or Account Money withdrawal
            // 2. User bank account verification and storage
            // 3. Transfer status tracking and error handling
            // 4. Rollback mechanism if transfer fails
            // For now, we just mark the distributions as withdrawn with the assumption
            // that the actual money transfer will be handled separately
            
            return response()->json([
                'success' => true,
                'message' => 'Cash out processed successfully',
                'data' => $result
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 400);
        }
    }

    /**
     * Preview distributions that would be affected by a cash out
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function previewCashOut(Request $request): JsonResponse
    {
        $request->validate([
            'amount' => 'required|numeric|min:0.01',
        ]);

        try {
            $user = Auth::user();
            $personId = $user->person->id;
            $amount = (float) $request->amount;
            
            $distributions = $this->creditService->getEligibleDistributionsForCashOut($personId, $amount);
            
            return response()->json([
                'success' => true,
                'data' => [
                    'amount' => $amount,
                    'distributions_count' => $distributions->count(),
                    'distributions' => $distributions->map(function ($dist) {
                        return [
                            'id' => $dist->id,
                            'amount' => $dist->amount,
                            'processed_at' => $dist->processed_at,
                            'invoice_id' => $dist->invoice_id,
                        ];
                    })
                ]
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error previewing cash out: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Check if user can cash out
     *
     * @return JsonResponse
     */
    public function canCashOut(): JsonResponse
    {
        try {
            $user = Auth::user();
            $personId = $user->person->id;
            
            $canCashOut = $this->creditService->canCashOut($personId);
            $availableCredit = $this->creditService->getAvailableCredit($personId);
            
            return response()->json([
                'success' => true,
                'data' => [
                    'can_cash_out' => $canCashOut,
                    'available_credit' => $availableCredit,
                    'minimum_amount' => CreditService::MINIMUM_CASH_OUT,
                ]
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error checking cash out status: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get credit summary for any person (admin only)
     *
     * @param int $personId
     * @return JsonResponse
     */
    public function getPersonCredits(int $personId): JsonResponse
    {
        try {
            $creditSummary = $this->creditService->getCreditSummary($personId);

            return response()->json([
                'success' => true,
                'data' => $creditSummary
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error retrieving credit information: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Admin-initiated transfer of all unwithdrawn revenue to user's MercadoPago account
     *
     * @param int $personId
     * @param Request $request
     * @return JsonResponse
     */
    public function adminTransferRevenue(int $personId, Request $request): JsonResponse
    {
        $request->validate([
            'mp_alias' => 'required|string|min:6|max:20',
        ]);

        try {
            $result = $this->creditService->adminTransferRevenue(
                $personId,
                $request->mp_alias
            );

            return response()->json([
                'success' => true,
                'message' => $result['message'],
                'data' => $result
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 400);
        }
    }

    /**
     * Request credit withdrawal - sends email notification to admin
     *
     * @return JsonResponse
     */
    public function requestWithdrawal(): JsonResponse
    {
        try {
            $user = Auth::user();
            $personId = $user->person->id;

            // Get credit information BEFORE updating status
            $availableCredit = $this->creditService->getAvailableCredit($personId);

            // Check if user has available credit
            if ($availableCredit <= 0) {
                return response()->json([
                    'success' => false,
                    'message' => 'No tienes crédito disponible para retirar.'
                ], 400);
            }

            // Check if user already has a pending withdrawal request
            $existingRequestAmount = \App\Models\RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'withdrawal_requested')
                ->whereNull('withdrawn_at')
                ->sum('amount');

            if ($existingRequestAmount > 0) {
                return response()->json([
                    'success' => false,
                    'message' => 'Ya tienes una solicitud de retiro pendiente por $' . number_format($existingRequestAmount, 2) . '. Debes esperar a que tu solicitud sea aprobada antes de realizar una nueva solicitud.'
                ], 400);
            }

            // Update all pending distributions to withdrawal_requested
            $updatedCount = \App\Models\RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'pending')
                ->whereNull('withdrawn_at')
                ->update(['status' => 'withdrawal_requested']);

            // Load person with location relations for email
            $person = $user->person->load('city', 'state', 'neighborhood');

            // Prepare email data
            $emailData = [
                'user_id' => $user->id,
                'user_name' => $person->first_name . ' ' . $person->last_name,
                'user_email' => $user->email,
                'user_role' => $user->role,
                'available_credit' => $availableCredit,
                'request_date' => now()->format('d/m/Y H:i'),
                'tax_id' => $person->tax_id,
                'cbu_cvu' => $person->cbu_cvu,
                'mp_alias' => $person->mp_alias,
                'city' => $person->city?->name,
                'state' => $person->state?->name,
                'neighborhood' => $person->neighborhood?->name,
            ];

            // Send email to platform admin
            Mail::to(config('mail.admin_address'))->send(new CreditWithdrawalRequestMail($emailData));

            // Send confirmation email to the user
            Mail::to($user->email)->send(new CreditWithdrawalConfirmationMail($emailData));

            return response()->json([
                'success' => true,
                'message' => 'Solicitud de retiro enviada exitosamente. Tu solicitud está pendiente de aprobación.',
                'data' => [
                    'distributions_updated' => $updatedCount,
                    'amount_requested' => $availableCredit
                ]
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al enviar la solicitud: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get withdrawal request details for review (admin only)
     *
     * @param int $personId
     * @return JsonResponse
     */
    public function getWithdrawalRequestDetails(int $personId): JsonResponse
    {
        try {
            // Get person info
            $person = \App\Models\Person::with(['user', 'business', 'agency'])->findOrFail($personId);

            // Get all distributions pending approval
            $distributions = \App\Models\RevenueDistribution::with(['invoice', 'rule'])
                ->where('receiver_person_id', $personId)
                ->where('status', 'withdrawal_requested')
                ->whereNull('withdrawn_at')
                ->orderBy('created_at', 'desc')
                ->get()
                ->map(function ($dist) {
                    return [
                        'id' => $dist->id,
                        'invoice_id' => $dist->invoice_id,
                        'invoice_number' => $dist->invoice->invoice_id ?? 'N/A',
                        'amount' => (float) $dist->amount,
                        'percentage' => (float) $dist->percentage,
                        'receiver_role' => $dist->receiver_role,
                        'status' => $dist->status,
                        'created_at' => $dist->created_at->format('d/m/Y H:i'),
                        'processed_at' => $dist->processed_at ? $dist->processed_at->format('d/m/Y H:i') : null,
                    ];
                });

            $totalAmount = $distributions->sum('amount');

            return response()->json([
                'success' => true,
                'data' => [
                    'person' => [
                        'id' => $person->id,
                        'name' => $person->first_name . ' ' . $person->last_name,
                        'email' => $person->user->email ?? 'N/A',
                        'role' => $person->user->role ?? 'N/A',
                        'business_name' => $person->business->name ?? null,
                        'agency_name' => $person->agency->name ?? null,
                        'mp_alias' => $person->mp_alias ?? null,
                    ],
                    'distributions' => $distributions,
                    'total_amount' => $totalAmount,
                    'distribution_count' => $distributions->count(),
                ]
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener detalles: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Mark withdrawal request as transferred (admin only)
     * Updates all withdrawal_requested distributions to processed status
     *
     * @param int $personId
     * @return JsonResponse
     */
    public function markWithdrawalAsTransferred(int $personId, Request $request): JsonResponse
    {
        $request->validate([
            'transfer_reference' => 'required|string|max:255',
        ]);

        try {
            $person = \App\Models\Person::with('user')->findOrFail($personId);
            $transferReference = $request->transfer_reference;
            $totalAmount = \App\Models\RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'withdrawal_requested')
                ->whereNull('withdrawn_at')
                ->sum('amount');

            $updatedCount = \App\Models\RevenueDistribution::where('receiver_person_id', $personId)
                ->where('status', 'withdrawal_requested')
                ->whereNull('withdrawn_at')
                ->update([
                    'status' => 'processed',
                    'withdrawn_at' => now(),
                    'transfer_reference' => $transferReference,
                ]);

            if ($updatedCount === 0) {
                return response()->json([
                    'success' => false,
                    'message' => 'No se encontraron distribuciones pendientes para este usuario'
                ], 404);
            }

            // Notify the user
            if ($person->user) {
                Mail::to($person->user->email)->send(new CreditTransferCompletedMail([
                    'user_name' => $person->first_name . ' ' . $person->last_name,
                    'amount' => $totalAmount,
                    'transfer_reference' => $transferReference,
                    'transfer_date' => now()->format('d/m/Y H:i'),
                ]));
            }

            return response()->json([
                'success' => true,
                'message' => "Se marcaron {$updatedCount} distribución(es) como transferidas",
                'data' => [
                    'distributions_updated' => $updatedCount
                ]
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al marcar como transferido: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get all people with their credit information (admin only)
     *
     * @return JsonResponse
     */
    public function getAllPeopleCredits(): JsonResponse
    {
        try {
            $people = \App\Models\Person::with(['user', 'business', 'agency'])
                ->get()
                ->map(function ($person) {
                    $availableCredit = $this->creditService->getAvailableCredit($person->id);
                    $totalWithdrawn = $this->creditService->getTotalWithdrawn($person->id);

                    // Check if person has pending withdrawal request
                    $hasWithdrawalRequest = \App\Models\RevenueDistribution::where('receiver_person_id', $person->id)
                        ->where('status', 'withdrawal_requested')
                        ->whereNull('withdrawn_at')
                        ->exists();

                    // Get amount requested for withdrawal
                    $requestedAmount = \App\Models\RevenueDistribution::where('receiver_person_id', $person->id)
                        ->where('status', 'withdrawal_requested')
                        ->whereNull('withdrawn_at')
                        ->sum('amount');

                    return [
                        'id' => $person->id,
                        'first_name' => $person->first_name,
                        'last_name' => $person->last_name,
                        'email' => $person->user->email ?? null,
                        'role' => $person->user->role ?? null,
                        'business_name' => $person->business->name ?? null,
                        'agency_name' => $person->agency->name ?? null,
                        'available_credit' => $availableCredit,
                        'total_withdrawn' => $totalWithdrawn,
                        'total_credit' => $availableCredit + $totalWithdrawn,
                        'has_withdrawal_request' => $hasWithdrawalRequest,
                        'requested_amount' => (float) $requestedAmount,
                    ];
                })
                ->filter(function ($person) {
                    // Include people who have credit OR have a pending withdrawal request
                    return $person['total_credit'] > 0 || $person['has_withdrawal_request'];
                })
                ->sortByDesc('has_withdrawal_request')
                ->values();

            return response()->json([
                'success' => true,
                'data' => $people
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener créditos: ' . $e->getMessage()
            ], 500);
        }
    }
}