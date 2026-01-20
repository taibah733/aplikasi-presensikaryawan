import 'dart:ui';

class Presensi {
  int? id;
  int karyawanId;
  String tanggal;
  String? waktuMasuk;
  String? waktuKeluar;
  String? keterangan;
  String status;

  // Relational data
  String? karyawanNama;
  String? karyawanNik;

  Presensi({
    this.id,
    required this.karyawanId,
    required this.tanggal,
    this.waktuMasuk,
    this.waktuKeluar,
    this.keterangan,
    required this.status,
    this.karyawanNama,
    this.karyawanNik,
  });

  factory Presensi.fromJson(Map<String, dynamic> json) {
    return Presensi(
      id: json['id'],
      karyawanId: json['karyawan_id'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      waktuMasuk: json['waktu_masuk'],
      waktuKeluar: json['waktu_keluar'],
      keterangan: json['keterangan'],
      status: json['status'] ?? 'hadir',
      karyawanNama: json['karyawan'] != null ? json['karyawan']['nama'] : null,
      karyawanNik: json['karyawan'] != null ? json['karyawan']['nik'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'karyawan_id': karyawanId,
      'tanggal': tanggal,
      'waktu_masuk': waktuMasuk,
      'waktu_keluar': waktuKeluar,
      'keterangan': keterangan,
      'status': status,
    };
  }

  String get statusLabel {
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

  Color? get statusColor {
    switch (status) {
      case 'hadir':
        return Colors.green;
      case 'izin':
        return Colors.orange;
      case 'sakit':
        return Colors.blue;
      case 'alpha':
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  String get waktuMasukFormatted {
    return waktuMasuk ?? '-';
  }

  String get waktuKeluarFormatted {
    return waktuKeluar ?? '-';
  }

  String get namaKaryawan {
    return karyawanNama ?? 'Unknown';
  }

  String get nikKaryawan {
    return karyawanNik ?? '-';
  }

  bool get isHadir {
    return status == 'hadir';
  }

  bool get isIzin {
    return status == 'izin';
  }

  bool get isSakit {
    return status == 'sakit';
  }

  bool get isAlpha {
    return status == 'alpha';
  }
}

class Colors {
  static Color? get green => null;

  static Color? get red => null;

  static Color? get blue => null;

  static Color? get orange => null;
}
