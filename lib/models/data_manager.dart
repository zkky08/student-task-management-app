import 'dart:async';

import 'data_models.dart';
import 'database_helper.dart';

class DataManager {
  static final StreamController<String> _onDataChanged = StreamController<String>.broadcast();
  static Stream<String> get onDataChanged => _onDataChanged.stream;
  // Mata Kuliah
  static Future<List<MataKuliah>> loadMataKuliah() async {
    return await DatabaseHelper.instance.getAllMataKuliah();
  }

  static Future<void> saveMataKuliah(List<MataKuliah> mk) async {
    final db = DatabaseHelper.instance;
    // determine removed mata kuliah to clean up related jadwal/tugas
    final old = await db.getAllMataKuliah();
    final oldNames = old.map((e) => e.nama).toSet();
    final newNames = mk.map((e) => e.nama).toSet();
    final removed = oldNames.difference(newNames);

    // delete related jadwal and tugas for removed mata kuliah
    var removedAny = false;
    for (final name in removed) {
      final jd = await db.deleteJadwalByMataKuliah(name);
      final td = await db.deleteTugasByMataKuliah(name);
      if (jd > 0 || td > 0) removedAny = true;
    }

    await db.deleteAllMataKuliah();
    for (final item in mk) {
      await db.insertMataKuliah(item);
    }
    _onDataChanged.add('mata_kuliah');
    if (removedAny) {
      _onDataChanged.add('jadwal');
      _onDataChanged.add('tugas');
    }
  }

  // Jadwal
  static Future<List<Jadwal>> loadJadwal() async {
    return await DatabaseHelper.instance.getAllJadwal();
  }

  static Future<void> saveJadwal(List<Jadwal> jadwal) async {
    final db = DatabaseHelper.instance;
    await db.deleteAllJadwal();
    for (final j in jadwal) {
      await db.insertJadwal(j);
    }
    _onDataChanged.add('jadwal');
  }

  // Tugas
  static Future<List<Tugas>> loadTugas() async {
    return await DatabaseHelper.instance.getAllTugas();
  }

  static Future<void> saveTugas(List<Tugas> tugas) async {
    final db = DatabaseHelper.instance;
    await db.deleteAllTugas();
    for (final t in tugas) {
      await db.insertTugas(t);
    }
    _onDataChanged.add('tugas');
  }

  // Profil
  static Future<Profil> loadProfil() async {
    final p = await DatabaseHelper.instance.getProfil();
    if (p != null) return p;
    return Profil(
      nama: 'John Doe',
      nim: '123456789',
      jurusan: 'Teknik Informatika',
      semester: '4',
    );
  }

  static Future<void> saveProfil(Profil profil) async {
    await DatabaseHelper.instance.upsertProfil(profil);
    _onDataChanged.add('profil');
  }

  // Users / Authentication
  static Future<bool> registerUser(String username, String password) async {
    final db = DatabaseHelper.instance;
    final existing = await db.getUserByUsername(username);
    if (existing != null) return false; // already exists
    final u = User(username: username, password: password);
    await db.insertUser(u);
    return true;
  }

  static Future<bool> validateLogin(String username, String password) async {
    return await DatabaseHelper.instance.validateUser(username, password);
  }

  // Build calendar events from tugas and jadwal, deduplicating by date+mataKuliah/deskripsi
  static Future<Map<DateTime, List<Tugas>>> buildCalendarEvents() async {
    final tugas = await loadTugas();
    final jadwal = await loadJadwal();
    final map = <DateTime, List<Tugas>>{};
    final seen = <String>{};

    DateTime dayFromDateTime(DateTime d) => DateTime(d.year, d.month, d.day);

    for (final t in tugas) {
      if (t.tanggal == null) continue;
      final day = dayFromDateTime(t.tanggal!);
      final key = '${day.toIso8601String()}|${t.mataKuliah ?? t.deskripsi}';
      if (seen.contains(key)) continue;
      seen.add(key);
      map.putIfAbsent(day, () => []).add(t);
    }

    for (final j in jadwal) {
      if (j.tanggal.isEmpty) continue;
      try {
        final dt = DateTime.parse(j.tanggal);
        final day = dayFromDateTime(dt);
        final key = '${day.toIso8601String()}|${j.mataKuliah}';
        if (seen.contains(key)) continue;
        seen.add(key);
        final t = Tugas(deskripsi: j.mataKuliah, mataKuliah: j.mataKuliah, tanggal: dt, selesai: false);
        map.putIfAbsent(day, () => []).add(t);
      } catch (_) {
        // ignore parse errors
      }
    }

    return map;
  }
}
