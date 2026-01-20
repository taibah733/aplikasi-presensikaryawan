import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/karyawan.dart';

class KaryawanController extends GetxController {
  var karyawanList = <Karyawan>[].obs;
  var isLoading = false.obs;

  final String apiUrl = 'http://127.0.0.1:8000/api/karyawan';

  @override
  void onInit() {
    super.onInit();
    fetchKaryawan();
  }

  Future<void> fetchKaryawan() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        karyawanList.value =
            data.map((item) => Karyawan.fromJson(item)).toList();
      } else {
        throw Exception('Gagal mengambil data karyawan');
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

  Future<bool> addKaryawan(Karyawan karyawan) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(karyawan.toJson()),
      );

      if (response.statusCode == 201) {
        final newKaryawan = Karyawan.fromJson(json.decode(response.body));
        karyawanList.add(newKaryawan);
        Get.snackbar(
          'Sukses',
          'Data karyawan berhasil ditambahkan',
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

  Future<bool> updateKaryawan(int id, Karyawan karyawan) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(karyawan.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedKaryawan = Karyawan.fromJson(json.decode(response.body));
        final index = karyawanList.indexWhere((k) => k.id == id);
        if (index != -1) {
          karyawanList[index] = updatedKaryawan;
        }
        Get.snackbar(
          'Sukses',
          'Data karyawan berhasil diperbarui',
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

  Future<bool> deleteKaryawan(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));

      if (response.statusCode == 204) {
        karyawanList.removeWhere((k) => k.id == id);
        Get.snackbar(
          'Sukses',
          'Data karyawan berhasil dihapus',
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

  void refreshData() {
    fetchKaryawan();
  }
}
