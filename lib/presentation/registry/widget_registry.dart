import 'package:flutter/material.dart';
import '../../domain/entities/widget_instance.dart';

enum PropertyType { string, double, color, boolean }

class PropertyDefinition {
  final String name;
  final PropertyType type;
  final dynamic defaultValue;

  const PropertyDefinition({
    required this.name,
    required this.type,
    required this.defaultValue,
  });
}

class WidgetRegistry {
  static final Map<String, List<PropertyDefinition>> _registry = {
    'ButtonWidget': [
      const PropertyDefinition(name: 'text', type: PropertyType.string, defaultValue: 'Click Me'),
      const PropertyDefinition(name: 'width', type: PropertyType.double, defaultValue: 160.0),
      const PropertyDefinition(name: 'height', type: PropertyType.double, defaultValue: 50.0),
      const PropertyDefinition(name: 'backgroundColor', type: PropertyType.color, defaultValue: 0xFF2196F3),
      const PropertyDefinition(name: 'textColor', type: PropertyType.color, defaultValue: 0xFFFFFFFF),
      const PropertyDefinition(name: 'borderRadius', type: PropertyType.double, defaultValue: 8.0),
    ],
    'TextWidget': [
      const PropertyDefinition(name: 'text', type: PropertyType.string, defaultValue: 'Enter your typography content'),
      const PropertyDefinition(name: 'fontSize', type: PropertyType.double, defaultValue: 18.0),
      const PropertyDefinition(name: 'color', type: PropertyType.color, defaultValue: 0xFF000000),
    ],
    'CameraTileWidget': [
      const PropertyDefinition(name: 'width', type: PropertyType.double, defaultValue: 240.0),
      const PropertyDefinition(name: 'height', type: PropertyType.double, defaultValue: 150.0),
      const PropertyDefinition(name: 'borderRadius', type: PropertyType.double, defaultValue: 12.0),
      const PropertyDefinition(name: 'label', type: PropertyType.string, defaultValue: 'Primary Stream Feed'),
      const PropertyDefinition(name: 'showOverlay', type: PropertyType.boolean, defaultValue: true),
    ],
  };

  static List<String> get availableTypes => _registry.keys.toList();

  static List<PropertyDefinition> getSchema(String type) => _registry[type] ?? [];

  static Map<String, dynamic> getDefaultProperties(String type) {
    final schema = getSchema(type);
    return {for (var prop in schema) prop.name: prop.defaultValue};
  }

  static Widget render(WidgetInstance instance) {
    final props = instance.properties;
    
    switch (instance.type) {
      case 'ButtonWidget':
        return SizedBox(
          width: (props['width'] ?? 160.0) as double,
          height: (props['height'] ?? 50.0) as double,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color((props['backgroundColor'] ?? 0xFF2196F3) as int),
              disabledBackgroundColor:  Color((props['backgroundColor'] ?? 0xFF2196F3) as int),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular((props['borderRadius'] ?? 8.0) as double),
              ),
            ),
            onPressed: null,
            child: Text(
              (props['text'] ?? 'Click Me') as String,
              style: TextStyle(color: Color((props['textColor'] ?? 0xFFFFFFFF) as int)),
            ),
          ),
        );

      case 'TextWidget':
        return Text(
          (props['text'] ?? '') as String,
          style: TextStyle(
            fontSize: (props['fontSize'] ?? 16.0) as double,
            color: Color((props['color'] ?? 0xFF000000) as int),
          ),
        );

      case 'CameraTileWidget':
        return Container(
          width: (props['width'] ?? 240.0) as double,
          height: (props['height'] ?? 150.0) as double,
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular((props['borderRadius'] ?? 12.0) as double),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              const Center(child: Icon(Icons.videocam, color: Colors.white24, size: 44)),
              if ((props['showOverlay'] ?? true) as bool)
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              Positioned(
                top: 10,
                left: 10,
                child: Text(
                  (props['label'] ?? 'Camera') as String,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              )
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}