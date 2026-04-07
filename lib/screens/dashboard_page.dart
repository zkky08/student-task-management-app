import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import 'login_page.dart';
import 'input_mk_page.dart';
import 'atur_jadwal_page.dart';
import 'pengingat_tugas_page.dart';
import 'laporan_tugas_page.dart';
import 'profil_page.dart';

import '../models/data_models.dart';
import '../models/data_manager.dart';

/// =====================
/// ENUM MENU SIDEBAR
/// =====================
enum DrawerMenu {
  dashboard,
  inputMK,
  jadwal,
  pengingat,
  laporan,
  profil,
}

/// =====================
/// WARNA & STYLE
/// =====================
const primaryColor = Color(0xFF7494EC);
const bgLight = Color(0xFFF7F8FA);
const cardLight = Colors.white;
const cardDark = Color(0xFF1E1E1E);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  /// ================= LOGIC =================
  static const int maxHariIni = 5;
  bool _isSameDate(DateTime a, DateTime b) {
  return a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;
}

  
  List<Tugas> _tugas = [];
  List<MataKuliah> _mataKuliah = [];
  Map<DateTime, List<Tugas>> _eventsMap = {};
  bool _darkMode = false;

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  StreamSubscription<String>? _changesSub;

  DateTime get _startOfWeek {
    final now = DateTime.now();
    return now.subtract(Duration(days: now.weekday - 1));
  }

  int get tugasMingguIni =>
      _tugas.where((t) => t.tanggal != null && t.tanggal!.isAfter(_startOfWeek)).length;

  int get selesaiMingguIni =>
      _tugas.where((t) => t.selesai && t.tanggal != null && t.tanggal!.isAfter(_startOfWeek)).length;

  int get totalTugas => _tugas.length;
  int get tugasSelesai => _tugas.where((t) => t.selesai).length;

  double get progressTugas =>
      totalTugas == 0 ? 0 : tugasSelesai / totalTugas;

  List<Tugas> get tugasHariIni {
  final now = DateTime.now();

  final list = _tugas.where((t) {
    if (t.tanggal == null) return false;
    return _isSameDate(t.tanggal!, now);
  }).toList();

  list.sort((a, b) {
    if (a.waktu == null && b.waktu == null) return 0;
    if (a.waktu == null) return 1;
    if (b.waktu == null) return -1;

    final aMinutes = a.waktu!.hour * 60 + a.waktu!.minute;
    final bMinutes = b.waktu!.hour * 60 + b.waktu!.minute;
    return aMinutes.compareTo(bMinutes);
  });

  return list;
}



  int get total => _mataKuliah.length;

  int get selesai => _mataKuliah.where((mk) {
        final tugasMK = _tugas.where((t) => t.mataKuliah == mk.nama).toList();
        return tugasMK.isNotEmpty && tugasMK.every((t) => t.selesai);
      }).length;

  int get belum => _mataKuliah.where((mk) {
        final tugasMK = _tugas.where((t) => t.mataKuliah == mk.nama).toList();
        return tugasMK.any((t) => !t.selesai);
      }).length;

  @override
  void initState() {
    super.initState();
    _initDashboard();
  }

  Future<void> _initDashboard() async {
    final pref = await SharedPreferences.getInstance();
    _darkMode = pref.getBool('darkMode') ?? false;
    await _loadData();
    _changesSub ??= DataManager.onDataChanged.listen((_) => _loadData());
    setState(() {});
  }

  @override
  void dispose() {
    _changesSub?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
  final tugasData = await DataManager.loadTugas();

  debugPrint('===== DEBUG TUGAS =====');
  for (var t in tugasData) {
    debugPrint(
      'DESC: ${t.deskripsi} | '
      'TANGGAL: ${t.tanggal} | '
      'WAKTU: ${t.waktu} | '
      'SELESAI: ${t.selesai}'
    );
  }
  debugPrint('===== END DEBUG =====');

  final mkData = await DataManager.loadMataKuliah();
  final ev = await DataManager.buildCalendarEvents();

  setState(() {
    _tugas = tugasData;
    _mataKuliah = mkData;
    _eventsMap = ev;
  });
}


  Future<void> _toggleDarkMode() async {
    final pref = await SharedPreferences.getInstance();
    setState(() => _darkMode = !_darkMode);
    pref.setBool('darkMode', _darkMode);
  }

  /// ================= PREVIEW DETAIL TUGAS PER TANGGAL =================
void _showPreviewDetailTugas(DateTime day) {
  final date = DateTime(day.year, day.month, day.day);
  final list = _eventsMap[date] ?? [];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.45,
        maxChildSize: 0.85,
        builder: (_, controller) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tugas, ${day.day}/${day.month}/${day.year}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Total: ${list.length}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (list.isEmpty)
                  const Text(
                    'Tidak ada tugas di tanggal ini',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final tugas = list[i];

                        final jam = tugas.waktu != null
                            ? '${tugas.waktu!.hour.toString().padLeft(2, '0')}:${tugas.waktu!.minute.toString().padLeft(2, '0')}'
                            : '-';

                        final Color badgeColor =
                            tugas.selesai ? Colors.green : primaryColor;

                        final String badgeText =
                            tugas.selesai ? 'Selesai' : 'Belum';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: bgLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      tugas.deskripsi,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: badgeColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      badgeText,
                                      style: TextStyle(
                                        color: badgeColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tugas.mataKuliah ?? '-',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.access_time,
                                      size: 16, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(jam),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}


  /// ================= PREVIEW JUMLAH TUGAS PER TANGGAL =================
void _showPreviewJumlahTugas(DateTime day) {
  final date = DateTime(day.year, day.month, day.day);
  final list = _eventsMap[date] ?? [];

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tanggal ${day.day}/${day.month}/${day.year}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              list.isEmpty
                  ? 'Tidak ada tugas'
                  : 'Total tugas: ${list.length}',
              style: TextStyle(
                fontSize: 15,
                color: list.isEmpty ? Colors.grey : primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}



  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    final bg = _darkMode ? Colors.black : bgLight;
    final card = _darkMode ? cardDark : cardLight;
    final text = _darkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bg,
      drawer: DashboardDrawer(activeMenu: DrawerMenu.dashboard),

      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_darkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: _toggleDarkMode,
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _Header(text),
          const SizedBox(height: 24),

          /// QUICK ACTION
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.add_task,
                  label: '+ Tugas',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PengingatTugasPage()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.book,
                  label: '+ MK',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InputMKPage()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.schedule,
                  label: 'Jadwal',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AturJadwalPage()),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// STAT
          Row(
            children: [
              Expanded(child: _Stat('Total', total, Colors.blue, card, text)),
              Expanded(child: _Stat('Selesai', selesai, Colors.green, card, text)),
              Expanded(child: _Stat('Belum', belum, Colors.orange, card, text)),
            ],
          ),

          const SizedBox(height: 24),

          /// PROGRESS
          Card(
            color: card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progress Tugas',
                      style: TextStyle(fontWeight: FontWeight.bold, color: text)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: progressTugas,
                    minHeight: 10,
                    valueColor: const AlwaysStoppedAnimation(primaryColor),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${(progressTugas * 100).toStringAsFixed(0)}% selesai',
                    style: TextStyle(color: text.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// ===== HIGHLIGHT HARI INI =====
          if (tugasHariIni.isNotEmpty)
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.today, color: primaryColor),
                        SizedBox(width: 8),
                        Text(
                          'Hari Ini',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ...tugasHariIni.take(maxHariIni).map((tugas) {
                      final now = TimeOfDay.now();

                      bool isLewat = false;
                      if (!tugas.selesai && tugas.waktu != null) {
                        final nowMinutes = now.hour * 60 + now.minute;
                        final tugasMinutes =
                            tugas.waktu!.hour * 60 + tugas.waktu!.minute;
                        isLewat = tugasMinutes < nowMinutes;
                      }

                      Color badgeColor;
                      String badgeText;

                      if (tugas.selesai) {
                        badgeColor = Colors.green;
                        badgeText = 'Selesai';
                      } else if (isLewat) {
                        badgeColor = Colors.red;
                        badgeText = 'Terlewat';
                      } else {
                        badgeColor = primaryColor;
                        badgeText = 'Hari Ini';
                      }
                      /// FORMAT JAM
                      final jam = tugas.waktu != null
                          ? '${tugas.waktu!.hour.toString().padLeft(2, '0')}:${tugas.waktu!.minute.toString().padLeft(2, '0')}'
                          : '-';

                      /// FORMAT TANGGAL
                      final tanggal = tugas.tanggal != null
                          ? '${tugas.tanggal!.day}/${tugas.tanggal!.month}/${tugas.tanggal!.year}'
                          : '-';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bgLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// DESKRIPSI TUGAS
                              Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    tugas.deskripsi,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            /// MATA KULIAH
                            Text(
                              tugas.mataKuliah ?? '-',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                            const SizedBox(height: 6),

                            /// JAM & TANGGAL
                            Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(jam),
                                const SizedBox(width: 12),
                                const Icon(Icons.calendar_today,
                                    size: 16, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(tanggal),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    if (tugasHariIni.length > maxHariIni)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '+ ${tugasHariIni.length - maxHariIni} tugas lainnya',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            /// EMPTY STATE HARI INI
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: const [
                    Icon(Icons.event_available, color: Colors.grey),
                    SizedBox(width: 12),
                    Text(
                      'Tidak ada tugas hari ini',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 24),

          /// STATISTIK MINGGUAN
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Minggu Ini',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('• $tugasMingguIni tugas baru'),
                  Text('• $selesaiMingguIni tugas selesai'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          /// ===== KALENDER =====
          Text(
            'Kalender Deadline',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: text,
            ),
          ),
          const SizedBox(height: 12),

          TableCalendar<Tugas>(
            focusedDay: _focusedDay,
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),

            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

            eventLoader: (day) {
              final date = DateTime(day.year, day.month, day.day);
              return _eventsMap[date] ?? <Tugas>[];
            },

            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });

              _showPreviewDetailTugas(selected);
            },

            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return null;

                final tugas = events.cast<Tugas>();
                final selesai = tugas.where((t) => t.selesai).length;

                Color color;
                if (selesai == tugas.length) {
                  color = Colors.green; // 🟢
                } else if (tugas.length <= 2) {
                  color = Colors.orange; // 🟡
                } else {
                  color = Colors.red; // 🔴
                }

                return Positioned(
                  bottom: 4,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ),
        ],      
      ),
    );
  }
}

/// ================= HEADER =================
class _Header extends StatelessWidget {
  final Color text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selamat Datang 👋',
            style:
                TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: text)),
        const SizedBox(height: 6),
        Text('Kelola tugas dengan rapi dan tepat waktu.',
            style: TextStyle(color: text.withOpacity(0.7))),
      ],
    );
  }
}

/// ================= CARD STAT =================
class _Stat extends StatelessWidget {
  final String title;
  final int value;
  final Color color;
  final Color bg;
  final Color text;

  const _Stat(this.title, this.value, this.color, this.bg, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: text)),
          const SizedBox(height: 8),
          Text(value.toString(),
              style:
                  TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

/// ================= QUICK ACTION =================
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, color: primaryColor),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// ================= SIDEBAR =================
class DashboardDrawer extends StatelessWidget {
  final DrawerMenu activeMenu;

  const DashboardDrawer({
    super.key,
    required this.activeMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [

            /// ===== HEADER SIDEBAR (PERSONAL) =====
            Padding(
              padding: const EdgeInsets.all(20),
              child: FutureBuilder<Profil?>(
                future: DataManager.loadProfil(),
                builder: (context, snapshot) {
                  final profil = snapshot.data;

                  final nama = profil?.nama ?? 'Mahasiswa';
                  final jurusan = profil?.jurusan ?? '-';
                  final semester = profil?.semester ?? '-';

                  return Row(
                    children: [
                      /// AVATAR
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: primaryColor.withOpacity(0.15),
                        child: Text(
                          nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      /// INFO
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$jurusan • Semester $semester',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const Divider(),

            /// ===== MENU =====
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _item(context, Icons.dashboard, 'Dashboard',
                      DrawerMenu.dashboard, null),

                  _item(context, Icons.book, 'Input MK',
                      DrawerMenu.inputMK, const InputMKPage()),

                  _item(context, Icons.schedule, 'Atur Jadwal',
                      DrawerMenu.jadwal, const AturJadwalPage()),

                  _item(context, Icons.notifications, 'Pengingat',
                      DrawerMenu.pengingat, const PengingatTugasPage()),

                  _item(context, Icons.bar_chart, 'Laporan',
                      DrawerMenu.laporan, const LaporanTugasPage()),

                  _item(context, Icons.person, 'Profil',
                      DrawerMenu.profil, const ProfilPage()),
                ],
              ),
            ),

            const Divider(),

            /// ===== LOGOUT =====
            Padding(
              padding: const EdgeInsets.all(12),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading:
                    const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginPage()),
                    (_) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ===== ITEM MENU =====
  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    DrawerMenu menu,
    Widget? page,
  ) {
    final isActive = activeMenu == menu;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? primaryColor.withOpacity(0.12) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? primaryColor : Colors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight:
                isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? primaryColor : Colors.black,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          if (page != null && !isActive) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => page),
            );
          }
        },
      ),
    );
  }
}


