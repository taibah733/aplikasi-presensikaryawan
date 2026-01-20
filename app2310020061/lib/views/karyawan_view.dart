import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/karyawan_controller.dart';
import '../models/karyawan.dart';
import 'karyawan_form_view.dart';

class KaryawanView extends StatelessWidget {
  KaryawanView({Key? key}) : super(key: key);

  final KaryawanController controller = Get.put(KaryawanController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshData,
          ),
        ],
      ),
      body: Obx(() => _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Get.to(() => KaryawanFormView(karyawan: null, isEdit: false)),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value && controller.karyawanList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.karyawanList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.group, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Tidak ada data karyawan',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: controller.refreshData,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: controller.karyawanList.length,
      itemBuilder: (context, index) {
        final karyawan = controller.karyawanList[index];
        return Card(
          margin: const EdgeInsets.all(8),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: karyawan.jenisKelamin == 'L'
                  ? Colors.blue.shade100
                  : Colors.pink.shade100,
              child: Text(
                karyawan.nama.substring(0, 1),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            title: Text(
              karyawan.nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('NIK: ${karyawan.nik}'),
                const SizedBox(height: 2),
                Text('Jenis Kelamin: ${karyawan.jenisKelaminLabel}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => Get.to(
                      () => KaryawanFormView(karyawan: karyawan, isEdit: true)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(karyawan),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(Karyawan karyawan) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Yakin ingin menghapus karyawan ${karyawan.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              if (karyawan.id != null) {
                controller.deleteKaryawan(karyawan.id!);
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
