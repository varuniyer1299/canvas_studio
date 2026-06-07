import 'package:shared_preferences/shared_preferences.dart';

abstract class LayoutLocalDataSource {
  Future<void> saveString(String key, String data);
  Future<String?> getString(String key);
}

class LayoutLocalDataSourceImpl implements LayoutLocalDataSource {
  final SharedPreferences sharedPreferences;

  LayoutLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> saveString(String key, String data) async {
    await sharedPreferences.setString(key, data);
  }

  @override
  Future<String?> getString(String key) async {
    return sharedPreferences.getString(key);
  }
}