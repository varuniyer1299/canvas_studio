import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:canvas_studio/domain/entities/widget_instance.dart';
import 'package:canvas_studio/domain/usecases/layout_usecases.dart';
import 'package:canvas_studio/presentation/bloc/editor_bloc.dart';
import 'package:canvas_studio/presentation/bloc/editor_event.dart';
import 'package:canvas_studio/presentation/bloc/editor_state.dart';

class MockSaveLayoutUseCase extends Mock implements SaveLayoutUseCase {}
class MockLoadLayoutUseCase extends Mock implements LoadLayoutUseCase {}

void main() {
  late MockSaveLayoutUseCase mockSave;
  late MockLoadLayoutUseCase mockLoad;

  setUpAll(() {
    registerFallbackValue(<WidgetInstance>[]);
  });

  setUp(() {
    mockSave = MockSaveLayoutUseCase();
    mockLoad = MockLoadLayoutUseCase();
    when(() => mockSave(any())).thenAnswer((_) async {});
  });

  group('EditorBloc Tests', () {
    blocTest<EditorBloc, EditorState>(
      'emits state with empty canvas and updated history when ClearCanvasEvent is added',
      build: () => EditorBloc(saveLayoutUseCase: mockSave, loadLayoutUseCase: mockLoad),
      act: (bloc) => bloc.add(ClearCanvasEvent()),
      expect: () => [
        isA<EditorState>()
            .having((s) => s.canvasWidgets, 'canvas is empty', isEmpty)
            .having((s) => s.historyIndex, 'history index is updated', isPositive),
      ],
      verify: (_) => verify(() => mockSave([])).called(1),
    );

    blocTest<EditorBloc, EditorState>(
      'undo reverts to previous canvas state and persists',
      build: () => EditorBloc(saveLayoutUseCase: mockSave, loadLayoutUseCase: mockLoad),
      seed: () => EditorState(
        canvasWidgets: [const WidgetInstance(id: '1', type: 'TextWidget', properties: {})],
        history: [
          [], 
          [const WidgetInstance(id: '1', type: 'TextWidget', properties: {})]
        ],
        historyIndex: 1,
      ),
      act: (bloc) => bloc.add(UndoEvent()),
      expect: () => [
        isA<EditorState>()
            .having((s) => s.canvasWidgets, 'canvas reverts to empty', isEmpty)
            .having((s) => s.historyIndex, 'history index reverts', 0),
      ],
      verify: (_) => verify(() => mockSave([])).called(1),
    );

    blocTest<EditorBloc, EditorState>(
      'adds a new widget when AddWidgetEvent is added',
      build: () => EditorBloc(saveLayoutUseCase: mockSave, loadLayoutUseCase: mockLoad),
      act: (bloc) => bloc.add(const AddWidgetEvent('ButtonWidget',10, 10)),
      expect: () => [
        isA<EditorState>().having((s) => s.canvasWidgets.length, 'widget added', 1),
      ],
      verify: (_) => verify(() => mockSave(any())).called(1),
    );

    blocTest<EditorBloc, EditorState>(
      'removes widget when DeleteWidgetEvent is added',
      build: () => EditorBloc(saveLayoutUseCase: mockSave, loadLayoutUseCase: mockLoad),
      seed: () => EditorState(
        canvasWidgets: [const WidgetInstance(id: '1', type: 'TextWidget', properties: {})],
        history: [[const WidgetInstance(id: '1', type: 'TextWidget', properties: {})]],
        historyIndex: 0,
      ),
      act: (bloc) => bloc.add(const DeleteWidgetEvent('1')),
      expect: () => [
        isA<EditorState>().having((s) => s.canvasWidgets, 'canvas is empty', isEmpty),
      ],
      verify: (_) => verify(() => mockSave([])).called(1),
    );

    blocTest<EditorBloc, EditorState>(
      'reverts state on RedoEvent if history exists ahead',
      build: () => EditorBloc(saveLayoutUseCase: mockSave, loadLayoutUseCase: mockLoad),
      seed: () => EditorState(
        canvasWidgets: [],
        history: [[], [const WidgetInstance(id: '1', type: 'TextWidget', properties: {})]],
        historyIndex: 0,
      ),
      act: (bloc) => bloc.add(RedoEvent()),
      expect: () => [
        isA<EditorState>()
            .having((s) => s.historyIndex, 'index moves forward', 1)
            .having((s) => s.canvasWidgets.length, 'widget restored', 1),
      ],
      verify: (_) => verify(() => mockSave(any())).called(1),
    );
  });
}