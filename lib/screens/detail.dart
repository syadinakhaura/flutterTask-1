import 'package:flutter/material.dart';

class OutletData {
  final String imagePath;
  final String name;
  final String address;
  final String tanggal;
  final String checkIn;
  final String checkOut;
  final String durasi;

  OutletData({
    required this.imagePath,
    required this.name,
    required this.address,
    required this.tanggal,
    required this.checkIn,
    required this.checkOut,
    required this.durasi,
  });
}

class DetailPage extends StatelessWidget {
  final OutletData data;

  const DetailPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(0, 188, 212, 1),
        title: const Text(
          "Detail Outlet",
          style: TextStyle(
            color: Colors.white,          
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,            
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                data.imagePath,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.store, size: 60, color: Colors.grey);
                },
              ),
            ),

            const SizedBox(height: 20),

          
            Text(
              data.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 10),

            
            Text(
              data.address,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 30),

            
            _detailRow("Tanggal", data.tanggal),
            const SizedBox(height: 12),
            _detailRow("Check-In", data.checkIn),
            const SizedBox(height: 12),
            _detailRow("Check-Out", data.checkOut),
            const SizedBox(height: 12),
            _detailRow("Durasi", data.durasi),
          ],
        ),
      ),
    );
  }

  
  Widget _detailRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
