import 'package:flutter_test/flutter_test.dart';
import 'package:latihan4_navigasi/models/database_helper.dart';
import 'package:latihan4_navigasi/models/data_manager.dart';
import 'package:latihan4_navigasi/models/data_models.dart';

void main() {
  test('add and delete jadwal updates calendar mapping', () async {
    final db = DatabaseHelper.instance;

    // clean slate
    await db.deleteAllJadwal();
    await db.deleteAllTugas();
    await db.deleteAllMataKuliah();

    // add a course
    final mk = MataKuliah(nama: 'MK1');
    await db.insertMataKuliah(mk);

    // add two jadwal on different dates
    final j1 = Jadwal(mataKuliah: 'MK1', tanggal: '2026-01-20', waktu: '10:00');
    final j2 = Jadwal(mataKuliah: 'MK1', tanggal: '2026-01-21', waktu: '11:00');
    await db.insertJadwal(j1);
    await db.insertJadwal(j2);

    final jadwals = await DataManager.loadJadwal();
    expect(jadwals.length, 2);

    // build calendar mapping
    final map = <DateTime, List<Jadwal>>{};
    for (final j in jadwals) {
      final dt = DateTime.parse(j.tanggal);
      final day = DateTime(dt.year, dt.month, dt.day);
      map.putIfAbsent(day, () => []).add(j);
    }

    expect(map[DateTime(2026, 1, 20)]?.length, 1);
    expect(map[DateTime(2026, 1, 21)]?.length, 1);

    // remove course (save empty list) -> should delete related jadwal/tugas
    await DataManager.saveMataKuliah([]);

    final jadwalsAfter = await DataManager.loadJadwal();
    expect(jadwalsAfter.isEmpty, true);

    // logging
    print('Initial jadwals: ${jadwals.length}, after delete: ${jadwalsAfter.length}');
  });
}
