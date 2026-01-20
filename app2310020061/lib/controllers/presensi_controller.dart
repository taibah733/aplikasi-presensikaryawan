import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/presensi.dart';

class PresensiController extends GetxController {
  var presensiList = <Presensi>[].obs;
  var isLoading = false.obs;

  final String apiUrl = 'http://127.0.0.1:8000/api/presensi';

  @override
  void onInit() {
    super.onInit();
    fetchPresensi();
  }

  Future<void> fetchPresensi() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        presensiList.value =
            data.map((item) => Presensi.fromJson(item)).toList();
      } else {
        throw Exception('Gagal mengambil data presensi');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addPresensi(Presensi presensi) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(presensi.toJson()),
      );

      if (response.statusCode == 201) {
        final newPresensi = Presensi.fromJson(json.decode(response.body));
        presensiList.add(newPresensi);
        Get.snackbar(
          'Sukses',
          'Presensi berhasil ditambahkan',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal menambah data');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambah data: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePresensi(int id, Presensi presensi) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(presensi.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedPresensi = Presensi.fromJson(json.decode(response.body));
        final index = presensiList.indexWhere((p) => p.id == id);
        if (index != -1) {
          presensiList[index] = updatedPresensi;
        }
        Get.snackbar(
          'Sukses',
          'Presensi berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        throw Exception('Gagal mengupdate data');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengupdate data: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deletePresensi(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));

      if (response.statusCode == 204) {
        presensiList.removeWhere((p) => p.id == id);
        Get.snackbar(
          'Sukses',
          'Presensi berhasil dihapus',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        throw Exception('Gagal menghapus data');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus data: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Check-in
  Future<bool> checkIn(int karyawanId) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse('$apiUrl/checkin'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'karyawan_id': karyawanId}),
      );

      if (response.statusCode == 201) {
        fetchPresensi();
        Get.snackbar(
          'Sukses',
          'Check-in berhasil',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal check-in');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal check-in: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Check-out
  Future<bool> checkOut(int karyawanId) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/checkout/$karyawanId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        fetchPresensi();
        Get.snackbar(
          'Sukses',
          'Check-out berhasil',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal check-out');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal check-out: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Get by date
  Future<List<Presensi>> getByDate(String date) async {
    try {
      final response = await http.get(Uri.parse('$apiUrl/date/$date'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => Presensi.fromJson(item)).toList();
      } else {
        throw Exception('Gagal mengambil data');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e');
      return [];
    }
  }

  // Submit izin/sakit
  Future<bool> submitIzin(
      int karyawanId, String tanggal, String status, String keterangan) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse('$apiUrl/izin'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'karyawan_id': karyawanId,
          'tanggal': tanggal,
          'status': status,
          'keterangan': keterangan,
        }),
      );

      if (response.statusCode == 201) {
        fetchPresensi();
        Get.snackbar(
          'Sukses',
          'Izin berhasil diajukan',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal mengajukan izin');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengajukan izin: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void refreshData() {
    fetchPresensi();
  }
}
