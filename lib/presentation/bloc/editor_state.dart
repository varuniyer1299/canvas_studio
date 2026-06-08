import 'package:canvas_studio/domain/entities/widget_instance.dart';
import 'package:equatable/equatable.dart';

class EditorState extends Equatable {
  final List<WidgetInstance> canvasWidgets;
  final List<List<WidgetInstance>> history;
  final int historyIndex;
  final String? selectedWidgetId;

  const EditorState({
    this.canvasWidgets = const [],
    this.history = const [[]],
    this.historyIndex = 0,
    this.selectedWidgetId,
  });

  EditorState copyWith({
    List<WidgetInstance>? canvasWidgets,
    List<List<WidgetInstance>>? history,
    int? historyIndex,
    String? selectedWidgetId,
  }) {
    return EditorState(
      canvasWidgets: canvasWidgets ?? this.canvasWidgets,
      history: history ?? this.history,
      historyIndex: historyIndex ?? this.historyIndex,
      selectedWidgetId: selectedWidgetId == 'CLEAR'
          ? null
          : (selectedWidgetId ?? this.selectedWidgetId),
    );
  }

  @override
  List<Object?> get props => [
    canvasWidgets,
    history,
    historyIndex,
    selectedWidgetId,
  ];

  WidgetInstance? selectedWidget() {
    try {
      return canvasWidgets.firstWhere((w) => w.id == selectedWidgetId);
    } catch (e) {
      return null;
    }
  }

  bool widgetExists(String id) => canvasWidgets.any((w) => w.id == id);
}
