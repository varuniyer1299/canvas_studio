import 'package:flutter/material.dart';
import '../registry/widget_registry.dart';

class PalettePanel extends StatelessWidget {
  const PalettePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(right: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Widgets", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: WidgetRegistry.availableTypes.length,
              itemBuilder: (context, index) {
                final type = WidgetRegistry.availableTypes[index];
                return Draggable<String>(
                  data: type,
                  feedback: Material(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.blue.withOpacity(0.5),
                      child: Text(type),
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.widgets, size: 20),
                    title: Text(type.replaceAll('Widget', ''), overflow: TextOverflow.ellipsis),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}