import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/editor_bloc.dart';
import '../bloc/editor_event.dart';
import '../bloc/editor_state.dart';
import '../registry/widget_registry.dart';

class CanvasArea extends StatelessWidget {
  CanvasArea({super.key});
  final GlobalKey canvasKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      key: canvasKey,
      onAcceptWithDetails: (details) {
        final state = context.read<EditorBloc>().state;
        final isExisting = state.widgetExists(details.data);
        if (!isExisting) {
          final RenderBox? box =
              canvasKey.currentContext?.findRenderObject() as RenderBox?;
          if (box != null) {
            final local = box.globalToLocal(details.offset);
            context.read<EditorBloc>().add(
              AddWidgetEvent(details.data, local.dx, local.dy),
            );
          }
        }
      },
      builder: (context, _, __) => Container(
        color: Colors.white,
        child: BlocBuilder<EditorBloc, EditorState>(
          builder: (context, state) {
            final selectedWidget = state.selectedWidget();
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ...state.canvasWidgets.map((w) {
                  final isSelected = state.selectedWidgetId == w.id;
                  return Positioned(
                    key: ValueKey(w.id),
                    left: w.x,
                    top: w.y,
                    child: GestureDetector(
                      onTap: () => context.read<EditorBloc>().add(
                        SelectWidgetEvent(w.id),
                      ),
                      child: Draggable<String>(
                        data: w.id,
                        feedback: Opacity(
                          opacity: 0.6,
                          child: WidgetRegistry.render(w),
                        ),
                        onDragEnd: (details) {
                          final RenderBox? box =
                              canvasKey.currentContext?.findRenderObject()
                                  as RenderBox?;
                          if (box != null) {
                            final local = box.globalToLocal(details.offset);
                            context.read<EditorBloc>().add(
                              MoveWidgetEvent(w.id, local.dx, local.dy),
                            );
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: isSelected
                                ? Border.all(color: Colors.blue, width: 2)
                                : null,
                          ),
                          child: IgnorePointer(
                            ignoring: true,
                            child: WidgetRegistry.render(w),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (selectedWidget != null)
                  Positioned(
                    left: selectedWidget.x + 80,
                    top: selectedWidget.y - 15,
                    child: GestureDetector(
                      onTap: () => context.read<EditorBloc>().add(
                        DeleteWidgetEvent(selectedWidget.id),
                      ),
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.red,
                        child: Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
