import 'dart:convert';
import '../../modules/frame_editor/models/frame_slot.dart';

class EditFrameModel {
  int? id;
  int projectId;
  double canvasWidth;
  double canvasHeight;
  int canvasColorValue;
  String? framePath;
  List<FrameSlot> slots;

  EditFrameModel({
    this.id,
    required this.projectId,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.canvasColorValue,
    this.framePath,
    required this.slots,
  });

  // Convert ke Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'canvas_width': canvasWidth,
      'canvas_height': canvasHeight,
      'canvas_color': canvasColorValue,
      'frame_path': framePath,
      'slots': jsonEncode(slots.map((s) => s.toMap()).toList()),
    };
  }

  // Convert dari Map (decode dari SQLite)
  factory EditFrameModel.fromMap(Map<String, dynamic> map) {
    return EditFrameModel(
      id: map['id'],
      projectId: map['project_id'],
      canvasWidth: (map['canvas_width'] ?? 600).toDouble(),
      canvasHeight: (map['canvas_height'] ?? 800).toDouble(),
      canvasColorValue: map['canvas_color'] ?? 0xFFFFFFFF,
      framePath: map['frame_path'],
      slots: map['slots'] != null
          ? List<FrameSlot>.from(
              (jsonDecode(map['slots']) as List).map(
                (s) => FrameSlot.fromMap(s),
              ),
            )
          : [],
    );
  }
}
