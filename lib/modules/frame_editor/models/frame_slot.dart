import 'package:flutter/material.dart';

class FrameSlot {
  Offset position;
  Size size;

  FrameSlot({required this.position, required this.size});

  // Convert ke Map agar bisa di-encode ke JSON
  Map<String, dynamic> toMap() {
    return {
      'x': position.dx,
      'y': position.dy,
      'width': size.width,
      'height': size.height,
    };
  }

  // Convert dari Map (decode dari JSON)
  factory FrameSlot.fromMap(Map<String, dynamic> map) {
    return FrameSlot(
      position: Offset((map['x'] ?? 0).toDouble(), (map['y'] ?? 0).toDouble()),
      size: Size(
        (map['width'] ?? 100).toDouble(),
        (map['height'] ?? 140).toDouble(),
      ),
    );
  }
}
