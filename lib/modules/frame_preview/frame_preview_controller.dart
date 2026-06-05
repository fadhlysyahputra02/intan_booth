import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../common/snackbar_helper.dart';

class FramePreviewController extends GetxController {
  Future<bool> _requestGalleryPermission() async {
    final photosStatus = await Permission.photos.request();
    final storageStatus = await Permission.storage.request();

    if (photosStatus.isGranted || storageStatus.isGranted) {
      return true;
    }

    if (photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
      AppSnackBar.error(
        "Izin diblokir",
        "Aktifkan izin galeri/storage dari Pengaturan aplikasi.",
      );
    } else {
      AppSnackBar.error(
        "Izin diperlukan",
        "Silakan izinkan akses galeri/storage untuk menyimpan foto.",
      );
    }
    return false;
  }

  Future<void> shareFrame(GlobalKey repaintKey, BuildContext context) async {
    try {
      final boundary =
          repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        AppSnackBar.error("AirDrop", "Gagal mengambil preview untuk dibagikan");
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        AppSnackBar.error("AirDrop", "Gagal mengubah gambar ke byte");
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // simpan ke file sementara
      final tempDir = await getTemporaryDirectory();
      final filePath =
          "${tempDir.path}/intanbooth_share_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      if (!file.existsSync()) {
        AppSnackBar.error(
          "AirDrop",
          "Gagal membuat file sementara untuk share",
        );
        return;
      }

      // ambil posisi tombol / context sebagai share origin
      final RenderBox box = context.findRenderObject() as RenderBox;
      final Offset position = box.localToGlobal(Offset.zero);
      final Size size = box.size;

      await Share.shareXFiles(
        [XFile(filePath)],
        text: null,
        sharePositionOrigin: Rect.fromLTWH(
          position.dx,
          position.dy,
          size.width,
          size.height,
        ),
      );
    } catch (e, st) {
      print("❌ Error shareFrame: $e\n$st");
      AppSnackBar.error("AirDrop", "Terjadi kesalahan saat share: $e");
    }
  }

  /// Capture widget (canvas frame) menjadi image dan simpan ke galeri
  Future<void> captureAndSave(GlobalKey repaintKey) async {
    final allowed = await _requestGalleryPermission();
    if (!allowed) return;

    try {
      // Ambil RenderRepaintBoundary dari key
      final boundary =
          repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        AppSnackBar.error("Error", "Gagal mengambil preview untuk disimpan");
        return;
      }

      // Render ke ui.Image
      final ui.Image image = await boundary.toImage(
        pixelRatio: 3.0, // makin besar makin tajam, tapi file lebih besar
      );

      // Convert ke byte data (PNG)
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        AppSnackBar.error("Error", "Gagal mengubah gambar ke byte");
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // Simpan pakai image_gallery_saver_plus
      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: "intanbooth_frame_${DateTime.now().millisecondsSinceEpoch}",
      );

      final isSuccess =
          (result['isSuccess'] ?? result['success'] ?? false) == true;

      if (isSuccess) {
        AppSnackBar.success("Berhasil", "Frame berhasil disimpan ke galeri");
      } else {
        AppSnackBar.error("Gagal", "Gagal menyimpan frame ke galeri");
      }
    } catch (e) {
      AppSnackBar.error("Error", "Terjadi kesalahan: $e");
    }
  }

  /// Capture canvas dan share sebagai file image
  Future<void> captureAndShare(GlobalKey repaintKey) async {
    try {
      final boundary =
          repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        AppSnackBar.error("Error", "Gagal mengambil preview untuk dibagikan");
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        AppSnackBar.error("Error", "Gagal mengubah gambar ke byte");
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // Simpan ke file sementara
      final tempDir = await getTemporaryDirectory();
      final filePath =
          "${tempDir.path}/intanbooth_share_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      // Share file
      ([XFile(filePath)]);
    } catch (e) {
      AppSnackBar.error("Error", "Terjadi kesalahan saat share: $e");
    }
  }
}
