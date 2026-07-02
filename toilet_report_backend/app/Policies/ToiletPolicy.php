<?php

namespace App\Policies;

use App\Models\Toilet;
use App\Models\User;

class ToiletPolicy
{
    /**
     * Determine whether the user can view any models.
     */
    public function viewAny(User $user): bool
    {
        return true;
    }

    /**
     * Determine whether the user can view the model.
     */
    public function view(User $user, Toilet $toilet): bool
    {
        return true;
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return $user->role === 'admin';
    }

    /**
     * Determine whether the user can update the model.
     */
    public function update(User $user, Toilet $toilet): bool
    {
        return $user->role === 'admin';
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, Toilet $toilet): bool
    {
        return $user->role === 'admin';
    }

    /**
     * Determine whether the user can update the toilet's condition.
     */
    public function updateCondition(User $user, Toilet $toilet): bool
    {
        return in_array($user->role, ['admin', 'petugas']);
    }
}
