class Karyawan {
  int? id;
  String nik;
  String nama;
  String jenisKelamin;

  Karyawan({
    this.id,
    required this.nik,
    required this.nama,
    required this.jenisKelamin,
  });

  factory Karyawan.fromJson(Map<String, dynamic> json) {
    return Karyawan(
      id: json['id'],
      nik: json['nik'] ?? '',
      nama: json['nama'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? 'L',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nik': nik,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
    };
  }

  String get jenisKelaminLabel {
    return jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan';
  }
}
