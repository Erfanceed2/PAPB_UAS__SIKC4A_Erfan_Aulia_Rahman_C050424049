<?php

namespace App\Policies;

use App\Models\Report;
use App\Models\User;

class ReportPolicy
{
    /**
     * Determine whether the user can view any models.
     */
    public function viewAny(User $user): bool
    {
        return in_array($user->role, ['admin', 'petugas']);
    }

    /**
     * Determine whether the user can view the model.
     */
    public function view(User $user, Report $report): bool
    {
        if (in_array($user->role, ['admin', 'petugas'])) {
            return true;
        }

        return $report->user_id === $user->id;
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return in_array($user->role, ['mahasiswa', 'dosen']);
    }

    /**
     * Determine whether the user can update the model.
     */
    public function update(User $user, Report $report): bool
    {
        if ($user->role === 'admin') {
            return true;
        }

        if ($user->role === 'petugas' && $report->handled_by === $user->id) {
            return true;
        }

        return $report->user_id === $user->id && $report->status === 'pending';
    }

    /**
     * Determine whether the user can update status.
     */
    public function updateStatus(User $user, Report $report): bool
    {
        return in_array($user->role, ['admin', 'petugas']);
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, Report $report): bool
    {
        return $user->role === 'admin';
    }
}
