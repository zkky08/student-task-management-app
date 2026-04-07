import 'dart:async';
import 'package:flutter/material.dart';
import '../models/data_models.dart';
import '../widgets/responsive_page.dart';
import '../models/data_manager.dart';

class LaporanTugasPage extends StatefulWidget {
  const LaporanTugasPage({super.key});

  @override
  _LaporanTugasPageState createState() => _LaporanTugasPageState();
}

class _LaporanTugasPageState extends State<LaporanTugasPage> {
  int get totalTugas => _tugas.length;

  int get tugasSelesai =>
      _tugas.where((t) => t.selesai).length;

  int get tugasBelum =>
      _tugas.where((t) => !t.selesai).length;

  int get totalMK =>
      _tugas
          .where((t) => t.mataKuliah != null)
          .map((t) => t.mataKuliah)
          .toSet()
          .length;

  List<Tugas> _tugas = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _sub ??= DataManager.onDataChanged.listen((event) {
      if (event == 'tugas') _loadData();
    });
  }

  StreamSubscription<String>? _sub;

  Future<void> _loadData() async {
    final data = await DataManager.loadTugas();
    setState(() {
      _tugas = data;
    });
  }

  Future<void> _saveData() async {
    await DataManager.saveTugas(_tugas);
  }

  void _toggleSelesai(int index) {
    setState(() {
      _tugas[index].selesai = !_tugas[index].selesai;
    });
    _saveData();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final padding = isWide ? 24.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: Text('Laporan Tugas'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ResponsivePage(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar Tugas:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 12),

              /// ===== RINGKASAN + KETERANGAN =====
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ===== RINGKASAN LAPORAN (KODE LAMA KAMU, DIPINDAH KE SINI) =====
                  Expanded(
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ringkasan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('• Total tugas: $totalTugas'),
                            Text('• Selesai: $tugasSelesai'),
                            Text('• Belum selesai: $tugasBelum'),
                            Text('• Mata kuliah terlibat: $totalMK'),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 16),

                  /// ===== KETERANGAN STATUS WARNA =====
                  SizedBox(
                    width: 260,
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keterangan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 12),

                            Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF7494EC),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text('Belum selesai'),
                              ],
                            ),

                            SizedBox(height: 8),

                            Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: Colors.green[800],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text('Sudah selesai'),
                              ],
                            ),

                            SizedBox(height: 8),

                            Row(
                              children: const [
                                Icon(Icons.check_box, size: 18),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Centang untuk menyelesaikan',
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

              Expanded(
                child: ListView(
                  children: [
                    /// ===== BELUM SELESAI =====
                    Text(
                      '📌 Belum Selesai (${_tugas.where((t) => !t.selesai).length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_tugas.where((t) => !t.selesai).isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '🎉 Semua tugas sudah selesai',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else

                    ..._tugas
                        .asMap()
                        .entries
                        .where((e) => !e.value.selesai)
                        .map((entry) {
                      final index = entry.key;
                      final tugas = entry.value;

                      return Card(
                        color: const Color(0xFF7494EC),
                        child: ListTile(
                          title: Text(
                            tugas.deskripsi,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: tugas.mataKuliah != null
                              ? Text(
                                  'MK: ${tugas.mataKuliah}',
                                  style: const TextStyle(color: Colors.white70),
                                )
                              : null,
                          leading: Checkbox(
                            value: tugas.selesai,
                            onChanged: (value) => _toggleSelesai(index),
                            activeColor: Colors.white,
                            checkColor: Colors.black,
                          ),
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 24),

                    /// ===== SELESAI =====
                    Text(
                      '✅ Selesai (${_tugas.where((t) => t.selesai).length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_tugas.where((t) => t.selesai).isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '📭 Belum ada tugas yang diselesaikan',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else

                    ..._tugas
                        .asMap()
                        .entries
                        .where((e) => e.value.selesai)
                        .map((entry) {
                      final index = entry.key;
                      final tugas = entry.value;

                      return Card(
                        color: Colors.green[800],
                        child: ListTile(
                          title: Text(
                            tugas.deskripsi,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: tugas.mataKuliah != null
                              ? Text(
                                  'MK: ${tugas.mataKuliah}',
                                  style: const TextStyle(color: Colors.white70),
                                )
                              : null,
                          leading: Checkbox(
                            value: tugas.selesai,
                            onChanged: (value) => _toggleSelesai(index),
                            activeColor: Colors.white,
                            checkColor: Colors.black,
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
