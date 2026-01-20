<?php

namespace App\Http\Controllers;

use App\Models\Karyawan;
use Illuminate\Http\Request;

class KaryawanController extends Controller
{
    public function index()
    {
        return Karyawan::with('presensi')->get();
    }

    public function store(Request $request)
    {
        $request->validate([
            'nik' => 'required|string|unique:karyawan',
            'nama' => 'required|string',
            'jenis_kelamin' => 'required|in:L,P',
        ]);

        return Karyawan::create($request->all());
    }

    public function show($id)
    {
        return Karyawan::with('presensi')->findOrFail($id);
    }

    public function update(Request $request, $id)
    {
        $karyawan = Karyawan::findOrFail($id);

        $request->validate([
            'nik' => 'sometimes|required|string|unique:karyawan,nik,' . $karyawan->id,
            'nama' => 'sometimes|required|string',
            'jenis_kelamin' => 'sometimes|required|in:L,P',
        ]);

        $karyawan->update($request->all());
        return $karyawan;
    }

    public function destroy($id)
    {
        $karyawan = Karyawan::findOrFail($id);
        $karyawan->delete();

        return response()->noContent();
    }
}
