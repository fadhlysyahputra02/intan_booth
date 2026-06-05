import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnackBar {
  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM, // selalu di bawah
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
      snackStyle: SnackStyle.FLOATING,
    );
  }

  static void success(String title, String message) {
    _show(title: title, message: message, backgroundColor: Colors.green);
  }

  static void error(String title, String message) {
    _show(title: title, message: message, backgroundColor: Colors.red);
  }
}
