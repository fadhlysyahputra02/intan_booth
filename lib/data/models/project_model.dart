import 'dart:convert';

class ProjectModel {
  final int? id; // ID untuk SQLite
  final String name; // Nama project
  final int shots; // Berapa kali jepret
  final int timer;
  final int delay; // Delay antar jepretan (detik)
  final String? framePath; // Path file frame PNG
  final LayoutModel? layout; // Layout posisi frame
  final String createdAt; // Timestamp

  int cameraShots;
  int cameraTimer;
  int cameraDelay;

  List<String>? finalPhotos; // ⬅️ NEW
  String? finalFramePath;

  ProjectModel({
    this.id,
    required this.name,
    required this.shots,
    required this.timer,
    required this.delay,
    this.framePath,
    this.layout,
    required this.createdAt,
    this.cameraShots = 1,
    this.cameraTimer = 3,
    this.cameraDelay = 3,
    this.finalPhotos,
    this.finalFramePath,
  });

  // Convert SQLite row → Model
  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'],
      name: map['name'],
      shots: map['shots'],
      timer: map['timer'],
      delay: map['delay'],
      framePath: map['frame_path'],
      layout: map['layout'] != null
          ? LayoutModel.fromJson(json.decode(map['layout']))
          : null,
      createdAt: map['created_at'],
      cameraShots: map['camera_shots'] ?? 1,
      cameraTimer: map['camera_timer'] ?? 3,
      cameraDelay: map['camera_delay'] ?? 3,
      finalPhotos: map['final_photos'] != null
          ? List<String>.from(json.decode(map['final_photos']))
          : null,
      finalFramePath: map['final_frame_path'],
    );
  }

  // Convert Model → SQLite Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shots': shots,
      'timer': timer,
      'delay': delay,
      'frame_path': framePath,
      'layout': layout != null ? json.encode(layout!.toJson()) : null,
      'created_at': createdAt,
      'camera_shots': cameraShots,
      'camera_timer': cameraTimer,
      'camera_delay': cameraDelay,
      'final_photos': finalPhotos != null ? json.encode(finalPhotos) : null,
      'final_frame_path': finalFramePath,
    };
  }

  // CopyWith untuk update data
  ProjectModel copyWith({
    int? id,
    String? name,
    int? shots,
    int? timer,
    int? delay,
    String? framePath,
    LayoutModel? layout,
    String? createdAt,
    int? cameraShots,
    int? cameraTimer,
    int? cameraDelay,
    List<String>? finalPhotos,
    String? finalFramePath,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      shots: shots ?? this.shots,
      timer: timer ?? this.timer,
      delay: delay ?? this.delay,
      framePath: framePath ?? this.framePath,
      layout: layout ?? this.layout,
      createdAt: createdAt ?? this.createdAt,
      cameraShots: cameraShots ?? this.cameraShots,
      cameraTimer: cameraTimer ?? this.cameraTimer,
      cameraDelay: cameraDelay ?? this.cameraDelay,
      finalPhotos: finalPhotos ?? this.finalPhotos,
      finalFramePath: finalFramePath ?? this.finalFramePath,
    );
  }
}

/// LayoutModel: konfigurasi layout/frame
class LayoutModel {
  final double x;
  final double y;
  final double width;
  final double height;

  LayoutModel({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory LayoutModel.fromJson(Map<String, dynamic> json) {
    return LayoutModel(
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      width: (json['width'] ?? 0).toDouble(),
      height: (json['height'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    "x": x,
    "y": y,
    "width": width,
    "height": height,
  };
}
