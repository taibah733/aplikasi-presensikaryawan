import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/presensi_controller.dart';
import '../controllers/karyawan_controller.dart';
import '../models/presensi.dart' hide Colors;
import '../models/karyawan.dart';
import 'package:intl/intl.dart';

class PresensiFormView extends StatefulWidget {
  final Presensi? presensi;
  final bool isEdit;

  const PresensiFormView({
    Key? key,
    this.presensi,
    required this.isEdit,
  }) : super(key: key);

  @override
  State<PresensiFormView> createState() => _PresensiFormViewState();
}

class _PresensiFormViewState extends State<PresensiFormView> {
  final _formKey = GlobalKey<FormState>();
  final PresensiController presensiController = Get.find<PresensiController>();
  final KaryawanController karyawanController = Get.find<KaryawanController>();

  late TextEditingController _tanggalController;
  late TextEditingController _waktuMasukController;
  late TextEditingController _waktuKeluarController;
  late TextEditingController _keteranganController;
  late int _selectedKaryawanId;
  late String _selectedStatus;

  List<Karyawan> karyawanList = [];
  final List<String> statusList = ['hadir', 'izin', 'sakit', 'alpha'];

  @override
  void initState() {
    super.initState();
    _loadKaryawan();

    _tanggalController = TextEditingController(
        text: widget.presensi?.tanggal ??
            DateFormat('yyyy-MM-dd').format(DateTime.now()));
    _waktuMasukController =
        TextEditingController(text: widget.presensi?.waktuMasuk ?? '');
    _waktuKeluarController =
        TextEditingController(text: widget.presensi?.waktuKeluar ?? '');
    _keteranganController =
        TextEditingController(text: widget.presensi?.keterangan ?? '');
    _selectedKaryawanId = widget.presensi?.karyawanId ?? 0;
    _selectedStatus = widget.presensi?.status ?? 'hadir';
  }

  Future<void> _loadKaryawan() async {
    if (karyawanController.karyawanList.isEmpty) {
      await karyawanController.fetchKaryawan();
    }
    karyawanList = karyawanController.karyawanList;
    if (karyawanList.isNotEmpty && _selectedKaryawanId == 0) {
      _selectedKaryawanId = karyawanList.first.id ?? 0;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _tanggalController.dispose();
    _waktuMasukController.dispose();
    _waktuKeluarController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final presensi = Presensi(
        id: widget.presensi?.id,
        karyawanId: _selectedKaryawanId,
        tanggal: _tanggalController.text,
        waktuMasuk: _waktuMasukController.text.isNotEmpty
            ? _waktuMasukController.text
            : null,
        waktuKeluar: _waktuKeluarController.text.isNotEmpty
            ? _waktuKeluarController.text
            : null,
        keterangan: _keteranganController.text.isNotEmpty
            ? _keteranganController.text
            : null,
        status: _selectedStatus,
      );

      bool success;
      if (widget.isEdit) {
        success = await presensiController.updatePresensi(
            widget.presensi!.id!, presensi);
      } else {
        success = await presensiController.addPresensi(presensi);
      }

      if (success && mounted) {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Presensi' : 'Tambah Presensi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pilih Karyawan
              const Text(
                'Karyawan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: _selectedKaryawanId,
                items: karyawanList.map((karyawan) {
                  return DropdownMenuItem<int>(
                    value: karyawan.id,
                    child: Text('${karyawan.nik} - ${karyawan.nama}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedKaryawanId = value!;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Pilih Karyawan',
                ),
                validator: (value) {
                  if (value == null || value == 0) {
                    return 'Pilih karyawan';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Tanggal
              TextFormField(
                controller: _tanggalController,
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: _selectDate,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Status
              const Text(
                'Status',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                items: statusList.map((status) {
                  Color color;
                  switch (status) {
                    case 'hadir':
                      color = Colors.green;
                      break;
                    case 'izin':
                      color = Colors.orange;
                      break;
                    case 'sakit':
                      color = Colors.blue;
                      break;
                    case 'alpha':
                      color = Colors.red;
                      break;
                    default:
                      color = Colors.grey;
                  }

                  return DropdownMenuItem<String>(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(_getStatusLabel(status)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // Waktu Masuk
              TextFormField(
                controller: _waktuMasukController,
                decoration: InputDecoration(
                  labelText: 'Waktu Masuk',
                  hintText: 'HH:MM',
                  prefixIcon: const Icon(Icons.login),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: () => _selectTime(_waktuMasukController),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Waktu Keluar
              TextFormField(
                controller: _waktuKeluarController,
                decoration: InputDecoration(
                  labelText: 'Waktu Keluar',
                  hintText: 'HH:MM',
                  prefixIcon: const Icon(Icons.logout),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: () => _selectTime(_waktuKeluarController),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Keterangan
              TextFormField(
                controller: _keteranganController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  hintText: 'Masukkan keterangan (jika izin/sakit)',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              // Submit Button
              Obx(() {
                if (presensiController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.isEdit ? 'Update Data' : 'Simpan Data',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 10),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'hadir':
        return 'Hadir';
      case 'izin':
        return 'Izin';
      case 'sakit':
        return 'Sakit';
      case 'alpha':
        return 'Alpha';
      default:
        return 'Unknown';
    }
  }
}
