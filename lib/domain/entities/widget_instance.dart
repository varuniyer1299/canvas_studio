import 'package:equatable/equatable.dart';

class WidgetInstance extends Equatable {
  final String id;
  final String type;
  final Map<String, dynamic> properties;
  final double x;
  final double y;

  const WidgetInstance({
    required this.id,
    required this.type,
    required this.properties,
    this.x = 0.0,
    this.y = 0.0,
  });

  WidgetInstance copyWith({
    String? id,
    String? type,
    Map<String, dynamic>? properties,
    double? x,
    double? y,
  }) {
    return WidgetInstance(
      id: id ?? this.id,
      type: type ?? this.type,
      properties: properties ?? Map<String, dynamic>.from(this.properties),
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'type': type, 'properties': properties, 'x': x, 'y': y,
      };

  factory WidgetInstance.fromJson(Map<String, dynamic> json) {
    return WidgetInstance(
      id: json['id'],
      type: json['type'],
      properties: Map<String, dynamic>.from(json['properties']),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, type, properties, x, y];
}