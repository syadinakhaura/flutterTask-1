import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_task1/constants/colors.dart';

class AddOutletPage extends StatefulWidget {
  const AddOutletPage({super.key});

  @override
  State<AddOutletPage> createState() => _AddOutletPageState();
}

class _AddOutletPageState extends State<AddOutletPage> {
  final TextEditingController outletNameController = TextEditingController();
  final TextEditingController fullAddressController = TextEditingController();

  String? selectedCategory;
  String? selectedProvinsi;
  String? selectedKota;
  String? selectedKecamatan;

  Uint8List? outletImageBytes;
  List<CameraDescription> _cameras = [];
  CameraController? _cameraController;
  bool _isCameraInitializing = false;

  @override
  void initState() {
    super.initState();
    _loadCameras();
  }

  Future<void> _loadCameras() async {
    try {
      final cams = await availableCameras();
      if (mounted) {
        setState(() {
          _cameras = cams;
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil daftar kamera: $e');
      if (mounted) {
        setState(() {
          _cameras = [];
        });
      }
    }
  }

  Future<void> _openCamera() async {
    setState(() {
      _isCameraInitializing = true;
    });

    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kamera tidak ditemukan. Pastikan browser punya akses ke kamera.'),
            duration: Duration(seconds: 3),
          ),
        );
        setState(() {
          _isCameraInitializing = false;
        });
        return;
      }

      if (_cameraController != null) {
        await _cameraController!.dispose();
        _cameraController = null;
      }

      _cameraController = CameraController(
        cams.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;
      setState(() {
        _isCameraInitializing = false;
        _cameras = cams;
      });

      _showCameraDialog();
    } catch (e) {
      debugPrint('Error camera: $e');
      if (!mounted) return;
      
      String errorMsg = 'Gagal membuka kamera';
      if (e.toString().contains('NotAllowedError') || 
          e.toString().contains('PermissionDenied')) {
        errorMsg = 'Akses kamera ditolak. Klik icon kamera di address bar dan izinkan akses.';
      } else if (e.toString().contains('NotFoundError')) {
        errorMsg = 'Kamera tidak ditemukan di perangkat ini.';
      } else if (e.toString().contains('NotReadableError') || 
                 e.toString().contains('cameraNotReadable')) {
        errorMsg = 'Kamera sedang digunakan aplikasi lain. Tutup aplikasi tersebut dan coba lagi.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          duration: const Duration(seconds: 4),
        ),
      );
      setState(() {
        _isCameraInitializing = false;
      });
    }
  }

  void _showCameraDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: SizedBox(
            width: 350,
            height: 450,
            child: Column(
              children: [
                Expanded(
                  child: _cameraController == null ||
                          !_cameraController!.value.isInitialized
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : AspectRatio(
                          aspectRatio: _cameraController!.value.aspectRatio,
                          child: CameraPreview(_cameraController!),
                        ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton.icon(
                    onPressed: _takePicture,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Ambil Foto'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _takePicture() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _cameraController!.value.isTakingPicture) {
      return;
    }

    try {
      final XFile picture = await _cameraController!.takePicture();
      final bytes = await picture.readAsBytes();
      setState(() {
        outletImageBytes = bytes;
      });

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Error ambil foto: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF26C6DA),
        elevation: 0,
        leading: IconButton(
           icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Tambah Outlet",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            
            GestureDetector(
              onTap: _isCameraInitializing ? null : _openCamera,
              child: Container(
                width: 300,
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: outletImageBytes == null
                    ? Icon(
                        _isCameraInitializing ? Icons.hourglass_empty : Icons.camera_alt_outlined,
                        size: 60,
                        color: Colors.white,
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          outletImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 25),

            
            _buildRoundedTextField(
              controller: outletNameController,
              hintText: "Nama Outlet",
            ),

            const SizedBox(height: 12),

            
            _buildRoundedDropdown(
              value: selectedCategory,
              hint: "--Pilih Kategori--",
              items: const ["Retail", "Food & Beverage", "Service"],
              onChanged: (v) => setState(() => selectedCategory = v),
            ),

            const SizedBox(height: 12),

            
            _buildRoundedDropdown(
              value: selectedProvinsi,
              hint: "--Pilih Provinsi--",
              items: const ["Jawa Barat", "Jawa Tengah", "Jawa Timur"],
              onChanged: (v) => setState(() {
                selectedProvinsi = v;
                selectedKota = null;
                selectedKecamatan = null;
              }),
            ),

            const SizedBox(height: 12),

            
            _buildRoundedDropdown(
              value: selectedKota,
              hint: "--Pilih Kota--",
              items: const ["Bandung", "Cimahi", "Cianjur"],
              onChanged: (v) => setState(() {
                selectedKota = v;
                selectedKecamatan = null;
              }),
            ),

            const SizedBox(height: 12),

            
            _buildRoundedDropdown(
              value: selectedKecamatan,
              hint: "--Pilih Kecamatan--",
              items: const ["Cugenang", "Ciranjang", "Pacet"],
              onChanged: (v) => setState(() => selectedKecamatan = v),
            ),

            const SizedBox(height: 12),

            
            _buildRoundedTextField(
              controller: fullAddressController,
              hintText: "Alamat Outlet",
              maxLines: 4,
            ),

            const SizedBox(height: 40),

            
            SizedBox(
              width: 250,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF26C6DA),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Simpan",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  
  Widget _buildRoundedTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade400, width: 1),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  
  Widget _buildRoundedDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade400, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(
                      e,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}