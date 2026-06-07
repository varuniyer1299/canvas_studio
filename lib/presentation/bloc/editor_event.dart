import 'package:equatable/equatable.dart';

abstract class EditorEvent extends Equatable {
  const EditorEvent();

  @override
  List<Object?> get props => [];
}

class AddWidgetEvent extends EditorEvent {
  final String widgetType;
  final double x;
  final double y;

  const AddWidgetEvent(this.widgetType, this.x, this.y);

  @override
  List<Object?> get props => [widgetType, x, y];
}

class MoveWidgetEvent extends EditorEvent {
  final String widgetId;
  final double newX;
  final double newY;

  const MoveWidgetEvent(this.widgetId, this.newX, this.newY);

  @override
  List<Object?> get props => [widgetId, newX, newY];
}

class SelectWidgetEvent extends EditorEvent {
  final String widgetId;

  const SelectWidgetEvent(this.widgetId);

  @override
  List<Object?> get props => [widgetId];
}

class DeleteWidgetEvent extends EditorEvent {
  final String widgetId;

  const DeleteWidgetEvent(this.widgetId);

  @override
  List<Object?> get props => [widgetId];
}

class UpdatePropertyEvent extends EditorEvent {
  final String widgetId;
  final String propertyKey;
  final dynamic newValue;

  const UpdatePropertyEvent(this.widgetId, this.propertyKey, this.newValue);

  @override
  List<Object?> get props => [widgetId, propertyKey, newValue];
}

class UndoEvent extends EditorEvent {}

class RedoEvent extends EditorEvent {}

class LoadCanvasEvent extends EditorEvent {}

class SaveCanvasEvent extends EditorEvent {}

class ClearCanvasEvent extends EditorEvent {}