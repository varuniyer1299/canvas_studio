import 'dart:convert';
import '../../domain/entities/widget_instance.dart';
import '../../domain/repositories/layout_repository.dart';
import '../datasources/layout_local_data_source.dart';

class LayoutRepositoryImpl implements LayoutRepository {
  final LayoutLocalDataSource localDataSource;
  static const String _layoutKey = 'saved_canvas_layout';

  LayoutRepositoryImpl(this.localDataSource);

  @override
  Future<void> saveLayout(List<WidgetInstance> widgets) async {
    final String rawJsonString = jsonEncode(widgets.map((w) => w.toJson()).toList());
    await localDataSource.saveString(_layoutKey, rawJsonString);
  }

  @override
  Future<List<WidgetInstance>> loadLayout() async {
    final String? rawJsonString = await localDataSource.getString(_layoutKey);
    if (rawJsonString == null || rawJsonString.isEmpty) return [];
    
    final List<dynamic> decodedList = jsonDecode(rawJsonString);
    return decodedList
        .map((item) => WidgetInstance.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}