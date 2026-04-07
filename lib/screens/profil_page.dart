import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/data_models.dart';
import '../models/data_manager.dart';
import '../widgets/responsive_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _loading = true;
  bool _tersimpan = false;
  File? _fotoProfil;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _jurusanController = TextEditingController();
  final TextEditingController _semesterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _jurusanController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final data = await DataManager.loadProfil();

    final profil = data ??
        Profil(
          nama: '',
          nim: '',
          jurusan: '',
          semester: '',
        );

    if (!mounted) return;

    setState(() {
      _namaController.text = profil.nama;
      _nimController.text = profil.nim;
      _jurusanController.text = profil.jurusan;
      _semesterController.text = profil.semester;
      _loading = false;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null && mounted) {
      setState(() {
        _fotoProfil = File(picked.path);
      });
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    final profilBaru = Profil(
      nama: _namaController.text,
      nim: _nimController.text,
      jurusan: _jurusanController.text,
      semester: _semesterController.text,
    );

    await DataManager.saveProfil(profilBaru);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan')),
    );
    setState(() {
      _tersimpan = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ResponsivePage(
          padding: EdgeInsets.all(
            MediaQuery.of(context).size.width >= 600 ? 24.0 : 16.0,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                /// ================= FORM =================
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        /// ================= AVATAR =================
                        GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 55,
                                backgroundColor: const Color(0xFF7494EC),
                                backgroundImage:
                                    _fotoProfil != null ? FileImage(_fotoProfil!) : null,
                                child: _fotoProfil == null
                                    ? Text(
                                        _getInitials(_namaController.text),
                                        style: const TextStyle(
                                          fontSize: 28,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.white,
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 18,
                                    color: Color(0xFF7494EC),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Informasi ini digunakan sebagai identitas mahasiswa\n'
                          'dan akan ditampilkan pada laporan tugas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 24),

                        if (_tersimpan)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Profil tersimpan',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// ================= INPUT FIELD =================   
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Identitas Mahasiswa',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                        _inputField(
                          controller: _namaController,
                          label: 'Nama Lengkap',
                          icon: Icons.person,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                        ),
                        _inputField(
                          controller: _nimController,
                          label: 'NIM',
                          icon: Icons.badge,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'NIM wajib diisi';
                            }
                            if (v.length < 8) {
                              return 'NIM minimal 8 digit';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Informasi Akademik',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                        _inputField(
                          controller: _jurusanController,
                          label: 'Jurusan',
                          icon: Icons.school,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Jurusan wajib diisi' : null,
                        ),
                        _inputField(
                          controller: _semesterController,
                          label: 'Semester',
                          icon: Icons.calendar_today,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Semester wajib diisi';
                            }
                            final s = int.tryParse(v);
                            if (s == null || s < 1 || s > 14) {
                              return 'Semester harus 1 - 14';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                /// ================= TOMBOL SIMPAN =================
                Container(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'Simpan Profil',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7494EC),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _saveData,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= INPUT FIELD =================
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF7494EC)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
