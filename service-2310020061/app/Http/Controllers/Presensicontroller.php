<?php

namespace App\Http\Controllers;

use App\Models\Presensi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class PresensiController extends Controller
{
    public function index()
    {
        return Presensi::with('karyawan')->get();
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'karyawan_id' => 'required|exists:karyawan,id',
            'tanggal' => 'required|date',
            'waktu_masuk' => 'required|date_format:H:i',
            'waktu_keluar' => 'nullable|date_format:H:i|after:waktu_masuk',
        ]);

        // Cek apakah sudah ada presensi pada tanggal yang sama
        $existing = Presensi::where('karyawan_id', $request->karyawan_id)
            ->where('tanggal', $request->tanggal)
            ->first();

        if ($existing) {
            return response()->json([
                'message' => 'Presensi sudah ada untuk tanggal ini'
            ], 422);
        }

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        return Presensi::create($request->all());
    }

    public function show($id)
    {
        return Presensi::with('karyawan')->findOrFail($id);
    }

    public function update(Request $request, $id)
    {
        $presensi = Presensi::findOrFail($id);

        $validator = Validator::make($request->all(), [
            'waktu_masuk' => 'sometimes|required|date_format:H:i',
            'waktu_keluar' => 'nullable|date_format:H:i|after:waktu_masuk',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $presensi->update($request->all());
        return $presensi;
    }

    public function destroy($id)
    {
        $presensi = Presensi::findOrFail($id);
        $presensi->delete();

        return response()->noContent();
    }

    // API untuk check-in (absensi masuk)
    public function checkIn(Request $request)
    {
        $request->validate([
            'karyawan_id' => 'required|exists:karyawan,id',
            'tanggal' => 'required|date',
            'waktu_masuk' => 'required|date_format:H:i',
        ]);

        $existing = Presensi::where('karyawan_id', $request->karyawan_id)
            ->where('tanggal', $request->tanggal)
            ->first();

        if ($existing) {
            return response()->json([
                'message' => 'Sudah check-in hari ini'
            ], 422);
        }

        return Presensi::create([
            'karyawan_id' => $request->karyawan_id,
            'tanggal' => $request->tanggal,
            'waktu_masuk' => $request->waktu_masuk,
            'waktu_keluar' => null,
        ]);
    }

    // API untuk check-out (absensi keluar)
    public function checkOut(Request $request, $karyawan_id)
    {
        $request->validate([
            'waktu_keluar' => 'required|date_format:H:i',
        ]);

        $today = now()->format('Y-m-d');

        $presensi = Presensi::where('karyawan_id', $karyawan_id)
            ->where('tanggal', $today)
            ->first();

        if (!$presensi) {
            return response()->json([
                'message' => 'Belum check-in hari ini'
            ], 422);
        }

        if ($presensi->waktu_keluar) {
            return response()->json([
                'message' => 'Sudah check-out hari ini'
            ], 422);
        }

        $presensi->update([
            'waktu_keluar' => $request->waktu_keluar
        ]);

        return $presensi;
    }

    // API untuk mendapatkan presensi berdasarkan tanggal
    public function getByDate($date)
    {
        return Presensi::with('karyawan')
            ->where('tanggal', $date)
            ->get();
    }

    // API untuk mendapatkan presensi karyawan berdasarkan periode
    public function getByEmployeePeriod($karyawan_id, $start_date, $end_date)
    {
        return Presensi::with('karyawan')
            ->where('karyawan_id', $karyawan_id)
            ->whereBetween('tanggal', [$start_date, $end_date])
            ->get();
    }
}
