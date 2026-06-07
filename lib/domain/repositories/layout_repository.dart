import '../entities/widget_instance.dart';

abstract class LayoutRepository {
  Future<void> saveLayout(List<WidgetInstance> widgets);
  Future<List<WidgetInstance>> loadLayout();
}