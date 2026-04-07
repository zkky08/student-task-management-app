import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/data_models.dart';
import '../widgets/responsive_page.dart';
import '../models/data_manager.dart';

class PengingatTugasPage extends StatefulWidget {
  const PengingatTugasPage({super.key});

  @override
  _PengingatTugasPageState createState() => _PengingatTugasPageState();
}

class _PengingatTugasPageState extends State<PengingatTugasPage> {
  final TextEditingController _tugasController = TextEditingController();
  List<Tugas> _tugas = [];
  List<MataKuliah> _mataKuliah = [];
  List<Jadwal> _jadwal = [];
  String? _selectedMK;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _loadData();
    _sub ??= DataManager.onDataChanged.listen((event) {
      if (event == 'tugas' || event == 'mata_kuliah' || event == 'jadwal') _loadData();
    });
  }

  StreamSubscription<String>? _sub;

  Future<void> _loadData() async {
    final tugasData = await DataManager.loadTugas();
    final mkData = await DataManager.loadMataKuliah();
    final jadwalData = await DataManager.loadJadwal();
    setState(() {
      _tugas = tugasData;
      _mataKuliah = mkData;
      _jadwal = jadwalData;
    });
  }

  Future<void> _saveData() async {
    await DataManager.saveTugas(_tugas);
  }

  void _addTugas() {
    if (_tugasController.text.isNotEmpty) {
      setState(() {
        _tugas.add(
          Tugas(
            deskripsi: _tugasController.text,
            mataKuliah: _selectedMK,
            tanggal: _selectedDate,
            waktu: _selectedTime,
          ),
        );
        _tugasController.clear();
        _selectedMK = null;
        _selectedDate = null;
        _selectedTime = null;
      });
      _saveData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tugas berhasil ditambahkan')),
      );
    }
  }

  void _editTugas(int index) {
    _tugasController.text = _tugas[index].deskripsi;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Tugas'),
        content: TextField(
          controller: _tugasController,
          decoration: InputDecoration(labelText: 'Deskripsi Tugas'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _tugasController.clear();
            },
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tugas[index] = Tugas(
                  deskripsi: _tugasController.text,
                  selesai: _tugas[index].selesai,
                );
              });
              _saveData();
              Navigator.of(context).pop();
              _tugasController.clear();
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteTugas(int index) {
    setState(() {
      _tugas.removeAt(index);
    });
    _saveData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tugas berhasil dihapus')),
    );
  }

  void _toggleSelesai(int index) {
    setState(() {
      _tugas[index].selesai = !_tugas[index].selesai;
    });
    _saveData();
    final status = _tugas[index].selesai ? 'diselesaikan' : 'dibatalkan';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tugas $status')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final padding = isWide ? 24.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: Text('Pengingat Tugas'), centerTitle: true),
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
            children: [
              TextField(
                controller: _tugasController,
                decoration: InputDecoration(
                  labelText: 'Deskripsi Tugas',
                  prefixIcon: Icon(Icons.task, color: Color(0xFF7494EC)),
                ),
                style: TextStyle(color: Colors.black),
              ),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedMK,
                decoration: InputDecoration(
                  labelText: 'Mata Kuliah (Opsional)',
                  prefixIcon: Icon(Icons.book, color: Color(0xFF7494EC)),
                  labelStyle: TextStyle(color: Colors.black),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF7494EC)),
                  ),
                ),
                dropdownColor: Colors.white,
                style: TextStyle(color: Colors.black),
                items: _mataKuliah.map((mk) {
                  return DropdownMenuItem(
                    value: mk.nama,
                    child: Text(mk.nama, style: TextStyle(color: Colors.black)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedMK = value;
                    // Auto-fill tanggal dan waktu dari jadwal
                    if (value != null) {
                      final jadwal = _jadwal.firstWhere(
                        (j) => j.mataKuliah == value,
                        orElse: () =>
                            Jadwal(mataKuliah: '', tanggal: '', waktu: ''),
                      );
                      if (jadwal.tanggal.isNotEmpty) {
                        _selectedDate = DateTime.parse(jadwal.tanggal);
                      }
                      if (jadwal.waktu.isNotEmpty) {
                        final parts = jadwal.waktu.split(':');
                        _selectedTime = TimeOfDay(
                          hour: int.parse(parts[0]),
                          minute: int.parse(parts[1]),
                        );
                      }
                    } else {
                      _selectedDate = null;
                      _selectedTime = null;
                    }
                  });
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed: _addTugas, child: Text('Tambah Tugas')),
              SizedBox(height: 20),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (_tugas.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.inbox, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada tugas',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tambahkan tugas pertamamu 👋',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }

                    final belumSelesai = _tugas
                        .where((t) => !t.selesai)
                        .toList()
                      ..sort((a, b) {
                        if (a.tanggal == null && b.tanggal == null) return 0;
                        if (a.tanggal == null) return 1;
                        if (b.tanggal == null) return -1;

                        final aDate = DateTime(
                          a.tanggal!.year,
                          a.tanggal!.month,
                          a.tanggal!.day,
                          a.waktu?.hour ?? 23,
                          a.waktu?.minute ?? 59,
                        );
                        final bDate = DateTime(
                          b.tanggal!.year,
                          b.tanggal!.month,
                          b.tanggal!.day,
                          b.waktu?.hour ?? 23,
                          b.waktu?.minute ?? 59,
                        );
                        return aDate.compareTo(bDate);
                      });

                    final selesai = _tugas.where((t) => t.selesai).toList();

                    return ListView(
                      children: [
                        /// ===== BELUM SELESAI =====
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '🕒 BELUM SELESAI',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),

                        ...belumSelesai.map((tugas) {
                          final index = _tugas.indexOf(tugas);

                          return Card(
                            color: Color(0xFF7494EC),
                            child: ListTile(
                              title: Text(
                                tugas.deskripsi,
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (tugas.mataKuliah != null)
                                    Text(
                                      'MK: ${tugas.mataKuliah}',
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                  if (tugas.tanggal != null)
                                    Text(
                                      'Tanggal: ${DateFormat('yyyy-MM-dd').format(tugas.tanggal!)}',
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                  if (tugas.waktu != null)
                                    Text(
                                      'Waktu: ${tugas.waktu!.format(context)}',
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                ],
                              ),
                              leading: Checkbox(
                                value: tugas.selesai,
                                onChanged: (_) => _toggleSelesai(index),
                                activeColor: Color(0xFF7494EC),
                                checkColor: Colors.white,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.white),
                                    onPressed: () => _editTugas(index),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.white),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Hapus Tugas'),
                                          content: Text(
                                            'Yakin ingin menghapus "${_tugas[index].deskripsi}"?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                _deleteTugas(index);
                                              },
                                              child: const Text(
                                                'Hapus',
                                                style: TextStyle(color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),

                        /// ===== SELESAI =====
                        if (selesai.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              '✅ SELESAI',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          ...selesai.map((tugas) {
                            final index = _tugas.indexOf(tugas);

                            return Card(
                              color: Colors.green[800],
                              child: ListTile(
                                title: Text(
                                  tugas.deskripsi,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                leading: Checkbox(
                                  value: tugas.selesai,
                                  onChanged: (_) => _toggleSelesai(index),
                                  activeColor: Color(0xFF7494EC),
                                  checkColor: Colors.white,
                                ),
                              ),
                            );
                          }),
                        ]
                      ],
                    );
                  },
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
