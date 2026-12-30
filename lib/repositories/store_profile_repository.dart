import 'package:shared_preferences/shared_preferences.dart';

// حفظ اسم المتجر على الجهاز
class StoreProfileRepository {
  static const _storeNameKey = 'storeName';

  Future<String?> loadStoreName() async {
    final preferences = await SharedPreferences.getInstance();
    final name = preferences.getString(_storeNameKey)?.trim();
    return name == null || name.isEmpty ? null : name;
  }

  Future<void> saveStoreName(String name) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storeNameKey, name.trim());
  }

  Future<void> clearStoreName() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storeNameKey);
  }
}
