import 'package:flutter/material.dart';
import '../models/data_models.dart';
import '../widgets/responsive_page.dart';
import '../models/data_manager.dart';

class InputMKPage extends StatefulWidget {
  const InputMKPage({super.key});

  @override
  _InputMKPageState createState() => _InputMKPageState();
}

class _InputMKPageState extends State<InputMKPage> {
  final TextEditingController _mkController = TextEditingController();
  List<MataKuliah> _mataKuliah = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DataManager.loadMataKuliah();
    setState(() {
      _mataKuliah = data;
    });
  }

  Future<void> _saveData() async {
    await DataManager.saveMataKuliah(_mataKuliah);
  }

  void _addMK() {
    if (_mkController.text.isNotEmpty) {
      setState(() {
        _mataKuliah.add(MataKuliah(nama: _mkController.text));
        _mkController.clear();
      });
      _saveData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata kuliah berhasil ditambahkan')),
      );
    }
  }

  void _editMK(int index) {
    _mkController.text = _mataKuliah[index].nama;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Mata Kuliah'),
        content: TextField(
          controller: _mkController,
          decoration: InputDecoration(labelText: 'Nama Mata Kuliah'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _mkController.clear();
            },
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _mataKuliah[index] = MataKuliah(nama: _mkController.text);
              });
              _saveData();
              Navigator.of(context).pop();
              _mkController.clear();
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _deleteMK(int index) {
    setState(() {
      _mataKuliah.removeAt(index);
    });
    _saveData();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final padding = isWide ? 24.0 : 16.0;
    return Scaffold(
      appBar: AppBar(title: Text('Input Mata Kuliah'), centerTitle: true),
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
                controller: _mkController,
                decoration: InputDecoration(
                  labelText: 'Nama Mata Kuliah',
                  prefixIcon: Icon(Icons.book, color: Color(0xFF7494EC)),
                ),
                style: TextStyle(color: Colors.black),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  ElevatedButton(onPressed: _addMK, child: Text('Tambah MK')),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Selesai'),
                  ),
                ],
              ),
              SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Total mata kuliah: ${_mataKuliah.length}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: _mataKuliah.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.menu_book,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada mata kuliah',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Silakan tambahkan mata kuliah terlebih dahulu',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _mataKuliah.length,
                        itemBuilder: (context, index) {
                          return Card(
                            color: Color(0xFF7494EC),
                            child: ListTile(
                              title: Text(
                                _mataKuliah[index].nama,
                                style: TextStyle(color: Colors.white),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.white),
                                    onPressed: () => _editMK(index),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.white),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text('Hapus Mata Kuliah'),
                                          content: Text(
                                            'Yakin ingin menghapus "${_mataKuliah[index].nama}"?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                              child: Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                _deleteMK(index);
                                              },
                                              child: Text(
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
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
