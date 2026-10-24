import '../domain/entities/dua_model.dart';
import 'famous_duas_data.dart';
import 'sahifa_sajjadiyya_data.dart';
import 'ziyarat_data.dart';

class DuasRepository {
  /// All 27 authentic Duas & Ziyarat across:
  /// - الأدعية المشهورة
  /// - الصحيفة السجادية
  /// - الزيارات المأثورة
  static const List<DuaItem> allDuas = [
    ...FamousDuasData.items,
    ...SahifaSajjadiyyaData.items,
    ...ZiyaratData.items,
  ];

  /// ID Aliases for flexible resolution
  static const Map<String, String> _idAliases = {
    'faraj': 'alfaraj',
    'nudba': 'nudbah',
    'thughur': 'thughoor',
    'jamiah': 'jamiah_kabirah',
    'yasin': 'alyasin',
    'al_yasin': 'alyasin',
    'nahia': 'nahiyah',
  };

  static DuaItem? getById(String id) {
    final targetId = _idAliases[id] ?? id;
    try {
      return allDuas.firstWhere((d) => d.id == targetId || d.id == id);
    } catch (_) {
      return null;
    }
  }
}
