import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/karyawan_controller.dart';
import '../models/karyawan.dart';

class KaryawanFormView extends StatefulWidget {
  final Karyawan? karyawan;
  final bool isEdit;

  const KaryawanFormView({
    Key? key,
    this.karyawan,
    required this.isEdit,
  }) : super(key: key);

  @override
  State<KaryawanFormView> createState() => _KaryawanFormViewState();
}

class _KaryawanFormViewState extends State<KaryawanFormView> {
  final _formKey = GlobalKey<FormState>();
  final KaryawanController controller = Get.find<KaryawanController>();

  late TextEditingController _nikController;
  late TextEditingController _namaController;
  late String _jenisKelamin;

  @override
  void initState() {
    super.initState();
    _nikController = TextEditingController(text: widget.karyawan?.nik ?? '');
    _namaController = TextEditingController(text: widget.karyawan?.nama ?? '');
    _jenisKelamin = widget.karyawan?.jenisKelamin ?? 'L';
  }


  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final karyawan = Karyawan(
        id: widget.karyawan?.id,
        nik: _nikController.text,
        nama: _namaController.text,
        jenisKelamin: _jenisKelamin,
      );

      bool success;
      if (widget.isEdit) {
        success =
            await controller.updateKaryawan(widget.karyawan!.id!, karyawan);
      } else {
        success = await controller.addKaryawan(karyawan);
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
        title: Text(widget.isEdit ? 'Edit Karyawan' : 'Tambah Karyawan'),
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
              TextFormField(
                controller: _nikController,
                decoration: const InputDecoration(
                  labelText: 'NIK',
                  hintText: 'Masukkan NIK',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'NIK tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  hintText: 'Masukkan nama lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Jenis Kelamin',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Laki-laki'),
                      value: 'L',
                      groupValue: _jenisKelamin,
                      onChanged: (value) {
                        setState(() {
                          _jenisKelamin = value!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Perempuan'),
                      value: 'P',
                      groupValue: _jenisKelamin,
                      onChanged: (value) {
                        setState(() {
                          _jenisKelamin = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Obx(() {
                if (controller.isLoading.value) {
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
  
  textEditingController({required Object text}) {}
}
