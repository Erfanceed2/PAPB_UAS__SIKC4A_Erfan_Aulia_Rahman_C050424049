<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

trait BaseResponse
{
    /**
     * Send a success response.
     */
    protected function successResponse(mixed $data = null, string $message = 'Data berhasil diambil', int $statusCode = 200, ?array $meta = null): JsonResponse
    {
        $response = [
            'success' => true,
            'message' => $message,
        ];

        if ($data !== null) {
            $response['data'] = $data;
        }

        if ($meta !== null) {
            $response['meta'] = $meta;
        }

        return response()->json($response, $statusCode);
    }

    /**
     * Send an error response.
     */
    protected function errorResponse(string $message = 'Pesan error', int $statusCode = 400, ?array $errors = null): JsonResponse
    {
        $response = [
            'success' => false,
            'message' => $message,
        ];

        if ($errors !== null) {
            $response['errors'] = $errors;
        }

        return response()->json($response, $statusCode);
    }
}
