import 'package:canvas_studio/presentation/registry/widget_registry.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/widget_instance.dart';
import '../../domain/usecases/layout_usecases.dart';
import 'editor_event.dart';
import 'editor_state.dart';

class EditorBloc extends Bloc<EditorEvent, EditorState> {
  final SaveLayoutUseCase saveLayoutUseCase;
  final LoadLayoutUseCase loadLayoutUseCase;

  EditorBloc({required this.saveLayoutUseCase, required this.loadLayoutUseCase})
    : super(const EditorState()) {
    on<AddWidgetEvent>(_onAddWidget);
    on<MoveWidgetEvent>(_onMoveWidget);
    on<DeleteWidgetEvent>(_onDeleteWidget);
    on<UpdatePropertyEvent>(_onUpdateProperty);
    on<SelectWidgetEvent>(_onSelectWidget);
    on<UndoEvent>(_onUndo);
    on<RedoEvent>(_onRedo);
    on<SaveCanvasEvent>(_onSaveCanvas);
    on<LoadCanvasEvent>(_onLoadCanvas);
    on<ClearCanvasEvent>(_onClearCanvas);
  }

  void _pushToHistory(
    List<WidgetInstance> newWidgets,
    Emitter<EditorState> emit,
  ) {
    final newHistory = state.history.sublist(0, state.historyIndex + 1);
    if (newHistory.length >= 20) newHistory.removeAt(0);
    newHistory.add(newWidgets);

    emit(
      state.copyWith(
        canvasWidgets: newWidgets,
        history: newHistory,
        historyIndex: newHistory.length - 1,
      ),
    );
    add(SaveCanvasEvent());
  }

  void _onAddWidget(AddWidgetEvent event, Emitter<EditorState> emit) {
    final newWidget = WidgetInstance(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: event.widgetType,
      x: event.x,
      y: event.y,
      properties: WidgetRegistry.getDefaultProperties(event.widgetType),
    );
    _pushToHistory([...state.canvasWidgets, newWidget], emit);
  }

  void _onSelectWidget(SelectWidgetEvent event, Emitter<EditorState> emit) =>
      emit(state.copyWith(selectedWidgetId: event.widgetId));

  void _onMoveWidget(MoveWidgetEvent event, Emitter<EditorState> emit) {
    final updated = state.canvasWidgets
        .map(
          (w) => w.id == event.widgetId
              ? w.copyWith(x: event.newX, y: event.newY)
              : w,
        )
        .toList();
    _pushToHistory(updated, emit);
  }

  void _onDeleteWidget(DeleteWidgetEvent event, Emitter<EditorState> emit) {
    final updated = state.canvasWidgets
        .where((w) => w.id != event.widgetId)
        .toList();
    emit(state.copyWith(selectedWidgetId: 'CLEAR'));
    _pushToHistory(updated, emit);
  }

  void _onUpdateProperty(UpdatePropertyEvent event, Emitter<EditorState> emit) {
    final updated = state.canvasWidgets.map((w) {
      if (w.id == event.widgetId) {
        final newProps = Map<String, dynamic>.from(w.properties);
        newProps[event.propertyKey] = event.newValue;
        return w.copyWith(properties: newProps);
      }
      return w;
    }).toList();
    _pushToHistory(updated, emit);
  }

  void _onSaveCanvas(SaveCanvasEvent event, Emitter<EditorState> emit) async =>
      await saveLayoutUseCase(state.canvasWidgets);

  void _onUndo(UndoEvent event, Emitter<EditorState> emit) async {
    if (state.historyIndex > 0) {
      final newIndex = state.historyIndex - 1;
      final previousState = state.history[newIndex];
      emit(
        state.copyWith(
          canvasWidgets: state.history[newIndex],
          historyIndex: newIndex,
        ),
      );

      await saveLayoutUseCase.call(previousState);
    }
  }

  void _onRedo(RedoEvent event, Emitter<EditorState> emit) async{
    if (state.historyIndex < state.history.length - 1) {
      final newIndex = state.historyIndex + 1;
      final nextState = state.history[newIndex];
      emit(
        state.copyWith(
          canvasWidgets: state.history[newIndex],
          historyIndex: newIndex,
        ),
      );
      await saveLayoutUseCase.call(nextState);
    }
  }

  void _onLoadCanvas(LoadCanvasEvent event, Emitter<EditorState> emit) async {
    final widgets = await loadLayoutUseCase();
    emit(
      state.copyWith(
        canvasWidgets: widgets,
        history: [widgets],
        historyIndex: 0,
      ),
    );
  }

  void _onClearCanvas(ClearCanvasEvent event, Emitter<EditorState> emit) {
    final newHistory = state.history.sublist(0, state.historyIndex + 1);
    newHistory.add(List<WidgetInstance>.from(state.canvasWidgets));
    final emptyList = <WidgetInstance>[];
    newHistory.add(emptyList);

    emit(
      state.copyWith(
        canvasWidgets: emptyList,
        selectedWidgetId: 'CLEAR',
        history: newHistory,
        historyIndex: newHistory.length - 1,
      ),
    );
    saveLayoutUseCase.call(emptyList);
  }
}
