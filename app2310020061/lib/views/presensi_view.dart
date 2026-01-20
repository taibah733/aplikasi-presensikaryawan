import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/presensi_controller.dart';
import '../models/presensi.dart' hide Colors;
import 'presensi_form_view.dart';

class PresensiView extends StatelessWidget {
  PresensiView({Key? key}) : super(key: key);

  final PresensiController controller = Get.put(PresensiController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Presensi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _showDateFilterDialog(),
          ),
        ],
      ),
      body: Obx(() => _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => PresensiFormView(
              presensi: null,
              isEdit: false,
            )),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value && controller.presensiList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.presensiList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_month, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Tidak ada data presensi',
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
      itemCount: controller.presensiList.length,
      itemBuilder: (context, index) {
        final presensi = controller.presensiList[index];
        return Card(
          margin: const EdgeInsets.all(8),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: presensi.statusColor?.withOpacity(0.2),
              child: Icon(
                _getStatusIcon(presensi.status),
                color: presensi.statusColor,
              ),
            ),
            title: Text(
              presensi.namaKaryawan,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('NIK: ${presensi.nikKaryawan}'),
                const SizedBox(height: 2),
                Text('Tanggal: ${presensi.tanggal}'),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.login, size: 14, color: Colors.green),
                    const SizedBox(width: 4),
                    Text('Masuk: ${presensi.waktuMasukFormatted}'),
                    const SizedBox(width: 16),
                    Icon(Icons.logout, size: 14, color: Colors.red),
                    const SizedBox(width: 4),
                    Text('Keluar: ${presensi.waktuKeluarFormatted}'),
                  ],
                ),
                const SizedBox(height: 2),
                Chip(
                  label: Text(
                    presensi.statusLabel,
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: presensi.statusColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => Get.to(() => PresensiFormView(
                        presensi: presensi,
                        isEdit: true,
                      )),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(presensi),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'hadir':
        return Icons.check_circle;
      case 'izin':
        return Icons.warning;
      case 'sakit':
        return Icons.medical_services;
      case 'alpha':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  void _showDeleteDialog(Presensi presensi) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content:
            Text('Yakin ingin menghapus presensi ${presensi.namaKaryawan}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              if (presensi.id != null) {
                controller.deletePresensi(presensi.id!);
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

  void _showDateFilterDialog() {
    // Implement date filter dialog
    Get.defaultDialog(
      title: 'Filter Tanggal',
      content: const Text('Fitur filter tanggal akan segera tersedia'),
    );
  }
}
