import '../entities/widget_instance.dart';
import '../repositories/layout_repository.dart';

class SaveLayoutUseCase {
  final LayoutRepository repository;

  SaveLayoutUseCase(this.repository);

  Future<void> call(List<WidgetInstance> widgets) async {
    return repository.saveLayout(widgets);
  }
}

class LoadLayoutUseCase {
  final LayoutRepository repository;

  LoadLayoutUseCase(this.repository);

  Future<List<WidgetInstance>> call() async {
    return repository.loadLayout();
  }
}