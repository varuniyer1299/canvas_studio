import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/editor_bloc.dart';
import '../bloc/editor_event.dart';
import '../widgets/canvas_area.dart';
import '../widgets/palette_panel.dart';
import '../widgets/properties_panel.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  bool isPaletteVisible = false;
  bool isPropertiesVisible = false;

  void _exportLayout(BuildContext context) {
    final widgets = context.read<EditorBloc>().state.canvasWidgets;
    final jsonString = jsonEncode(widgets.map((w) => w.toJson()).toList());
    Clipboard.setData(ClipboardData(text: jsonString));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Layout JSON copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: CanvasArea()),
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.undo),
                      onPressed: () =>
                          context.read<EditorBloc>().add(UndoEvent()),
                    ),
                    IconButton(
                      icon: const Icon(Icons.redo),
                      onPressed: () =>
                          context.read<EditorBloc>().add(RedoEvent()),
                    ),
                    const SizedBox(
                      width: 8,
                      height: 24,
                      child: VerticalDivider(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.content_copy),
                      tooltip: "Export JSON",
                      onPressed: () => _exportLayout(context),
                    ),
                    //Clear Canvas functionality
                    IconButton(
                      icon: const Icon(Icons.delete_forever),
                      tooltip: 'Clear Canvas',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Clear Canvas'),
                            content: const Text(
                              'Are you sure you want to delete all widgets?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<EditorBloc>().add(
                                    ClearCanvasEvent(),
                                  );
                                  Navigator.pop(ctx);
                                },
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          //Left palette panel
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            left: isPaletteVisible ? 0 : -200,
            top: 0,
            bottom: 0,
            width: 240,
            child: Row(
              children: [
                SizedBox(
                  width: 200,
                  child: isPaletteVisible ? const PalettePanel() : null,
                ),
                GestureDetector(
                  onTap: () =>
                      setState(() => isPaletteVisible = !isPaletteVisible),
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(8),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isPaletteVisible
                              ? Icons.chevron_left
                              : Icons.chevron_right,
                        ),
                        const RotatedBox(
                          quarterTurns: 3,
                          child: Text("Widgets"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          //Right properties panel
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            right: isPropertiesVisible ? 0 : -210,
            top: 0,
            bottom: 0,
            width: 250,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => setState(
                    () => isPropertiesVisible = !isPropertiesVisible,
                  ),
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(8),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isPropertiesVisible
                              ? Icons.chevron_right
                              : Icons.chevron_left,
                        ),
                        const RotatedBox(
                          quarterTurns: 3,
                          child: Text("Properties"),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: isPropertiesVisible
                      ? PropertiesPanel()
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
