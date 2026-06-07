import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:canvas_studio/domain/usecases/layout_usecases.dart';
import 'package:canvas_studio/domain/entities/widget_instance.dart';
import 'package:canvas_studio/domain/repositories/layout_repository.dart';

class MockLayoutRepository extends Mock implements LayoutRepository {}

void main() {
  late MockLayoutRepository mockRepository;
  late SaveLayoutUseCase saveLayoutUseCase;
  late LoadLayoutUseCase loadLayoutUseCase;

  setUp(() {
    mockRepository = MockLayoutRepository();
    saveLayoutUseCase = SaveLayoutUseCase(mockRepository);
    loadLayoutUseCase = LoadLayoutUseCase(mockRepository);
  });

  test('SaveLayoutUseCase should call repository.saveLayout', () async {
    final testWidgets = <WidgetInstance>[];
    when(() => mockRepository.saveLayout(any())).thenAnswer((_) async => true);

    await saveLayoutUseCase(testWidgets);

    verify(() => mockRepository.saveLayout(testWidgets)).called(1);
  });

  test('LoadLayoutUseCase should return widgets from repository', () async {
    final testWidgets = [const WidgetInstance(id: '1', type: 'ButtonWidget', properties: {})];
    when(() => mockRepository.loadLayout()).thenAnswer((_) async => testWidgets);

    final result = await loadLayoutUseCase();

    expect(result, testWidgets);
    verify(() => mockRepository.loadLayout()).called(1);
  });
}