import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'karyawan_view.dart';
import 'presensi_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi Karyawan'),
        backgroundColor: const Color.fromARGB(255, 0, 101, 184),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView( 
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.business_center,
                size: 80, 
                color: Colors.blue,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sistem Presensi Karyawan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kelola data karyawan dan presensi',
                style: TextStyle(fontSize: 12, color: Color.fromARGB(255, 7, 101, 201)), 
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30), 

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),  
                crossAxisCount: 2,
                childAspectRatio: 1.2,  
                padding: const EdgeInsets.all(12),      
                mainAxisSpacing: 12,  
                crossAxisSpacing: 12,   
                children: [
                  _buildMenuCard(
                    icon: Icons.group,
                    title: 'Karyawan',  
                    color: const Color.fromARGB(255, 14, 140, 243),
                    onTap: () => Get.to(() => KaryawanView()),
                    iconSize: 32,
                  ),
                  _buildMenuCard(
                    icon: Icons.calendar_month,
                    title: 'Presensi',
                    color: const Color.fromARGB(255, 49, 192, 54),
                    onTap: () => Get.to(() => PresensiView()),
                    iconSize: 32,
                  ),
                  _buildMenuCard(
                    icon: Icons.login,
                    title: 'Check-in',
                    color: const Color.fromARGB(255, 239, 144, 1),
                    onTap: () => _showCheckInDialog(),
                    iconSize: 32,
                  ),
                  _buildMenuCard(
                    icon: Icons.logout,
                    title: 'Check-out',
                    color: const Color.fromARGB(255, 152, 12, 2),
                    onTap: () => _showCheckOutDialog(),
                    iconSize: 32,
                  ),
                  
                  _buildMenuCard(
                    icon: Icons.report,
                    title: 'Laporan',
                    color: const Color.fromARGB(255, 74, 2, 87),
                    onTap: () => _showComingSoon(),
                    iconSize: 28,
                  ),
                  _buildMenuCard(
                    icon: Icons.settings,
                    title: 'Settings', 
                    color: const Color.fromARGB(255, 249, 21, 21),
                    onTap: () => _showComingSoon(),
                    iconSize: 28,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    double iconSize = 32,
  }) {
    return Card(
      elevation: 2, 
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // KECILKAN DARI 15 KE 12
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10), // TAMBAHKAN PADDING
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.1), color.withOpacity(0.2)], // KURANGI OPACITY
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: iconSize, color: color),
              const SizedBox(height: 8), // KECILKAN DARI 10 KE 8
              Text(
                title,
                style: TextStyle(
                  fontSize: 12, // KECILKAN DARI 16 KE 12
                  fontWeight: FontWeight.w600, // PAKAI w600 DARI BOLD
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCheckInDialog() {
    Get.defaultDialog(
      title: 'Check-in',
      middleText: 'Fitur check-in akan segera tersedia',
      textConfirm: 'OK',
      onConfirm: () => Get.back(),
    );
  }

  void _showCheckOutDialog() {
    Get.defaultDialog(
      title: 'Check-out',
      middleText: 'Fitur check-out akan segera tersedia',
      textConfirm: 'OK',
      onConfirm: () => Get.back(),
    );
  }

  void _showComingSoon() {
    Get.snackbar(
      'Info',
      'Fitur akan segera tersedia',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}