import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/widget_instance.dart';
import '../bloc/editor_bloc.dart';
import '../bloc/editor_event.dart';
import '../bloc/editor_state.dart';
import '../registry/widget_registry.dart';
import 'package:canvas_studio/utils/debouncer.dart';

class PropertiesPanel extends StatelessWidget {
  PropertiesPanel({super.key});

  final _debouncer = Debouncer(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: Colors.grey[300]!)),
      ),
      child: BlocBuilder<EditorBloc, EditorState>(
        builder: (context, state) {
          final selected = state.canvasWidgets.firstWhere(
            (w) => w.id == state.selectedWidgetId,
            orElse: () =>
                const WidgetInstance(id: '', type: '', properties: {}),
          );

          if (selected.id.isEmpty) {
            return const Center(
              child: Icon(Icons.touch_app, color: Colors.grey),
            );
          }

          final schema = WidgetRegistry.getSchema(selected.type);

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Properties",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...schema.map((prop) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: _buildInput(context, selected, prop),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInput(
    BuildContext context,
    WidgetInstance selected,
    PropertyDefinition prop,
  ) {
    final value = selected.properties[prop.name] ?? prop.defaultValue;

    if (prop.type == PropertyType.boolean) {
      return SwitchListTile(
        title: Text(prop.name),
        value: value as bool,
        onChanged: (val) {
          context.read<EditorBloc>().add(
            UpdatePropertyEvent(selected.id, prop.name, val),
          );
        },
      );
    }

    final isColor = prop.type == PropertyType.color;
    final displayValue = isColor
        ? _toHexString(value as int)
        : value.toString();

    return TextFormField(
      key: ValueKey('${selected.id}_${prop.name}'),
      initialValue: displayValue,
      decoration: InputDecoration(
        labelText: prop.name,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (val) {
        _debouncer.run(() {
          dynamic converted;
          if (isColor) {
            converted = _fromHexString(val) ?? prop.defaultValue;
          } else {
            converted = _convert(val, prop.type);
          }
          context.read<EditorBloc>().add(
            UpdatePropertyEvent(selected.id, prop.name, converted),
          );
        });
      },
    );
  }

  String _toHexString(int colorInt) {
    return '#${colorInt.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  int? _fromHexString(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return int.tryParse(buffer.toString(), radix: 16);
  }

  dynamic _convert(String val, PropertyType type) {
    if (type == PropertyType.double) return double.tryParse(val) ?? 0.0;
    if (type == PropertyType.boolean) return val.toLowerCase() == 'true';
    return val;
  }
}
