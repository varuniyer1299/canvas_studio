import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/main.dart';
import 'package:canvas_studio/domain/repositories/layout_repository.dart';
import 'package:canvas_studio/domain/usecases/layout_usecases.dart';
import 'package:canvas_studio/domain/entities/widget_instance.dart';

class SimpleMockRepository implements LayoutRepository {
  @override
  Future<List<WidgetInstance>> loadLayout() async => [];

  @override
  Future<void> saveLayout(List<WidgetInstance> widgets) async {}
}

void main() {
  testWidgets('Canvas Studio App UI shell builds up successfully', (
    WidgetTester tester,
  ) async {
    final mockRepo = SimpleMockRepository();
    final loadUseCase = LoadLayoutUseCase(mockRepo);
    final saveUseCase = SaveLayoutUseCase(mockRepo);

    await tester.pumpWidget(
      CanvasStudioApp(
        loadLayoutUseCase: loadUseCase,
        saveLayoutUseCase: saveUseCase,
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Studio Canvas'), findsOneWidget);
    expect(find.textContaining('Drag & Drop elements'), findsOneWidget);
  });
}
