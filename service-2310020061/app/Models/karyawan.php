<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Karyawan extends Model
{
    use HasFactory;

    protected $table = 'karyawan';
    protected $fillable = ['nik', 'nama', 'jenis_kelamin'];


    public function presensi(): HasMany
    {
        return $this->hasMany(Presensi::class);
    }
}
