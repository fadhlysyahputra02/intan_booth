import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../common/snackbar_helper.dart';
import '../frame_preview/frame_preview_page.dart';
import 'home_controller.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  Color get primaryColor => const Color(0xFF1D5BFF);
  Color get accentOrange => const Color(0xFFFF8A3D);
  Color get softBg => const Color(0xFFF4F5F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar:
          true, // biar body (background) naik sampai belakang AppBar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Obx(() {
          final isSearching = controller.isSearching.value;

          return AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            centerTitle: true,
            titleSpacing: 0,
            // animasi ganti title <-> search field
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                // animasi slide horizontal + fade (kayak karpet digeser)
                final offsetAnimation =
                    Tween<Offset>(
                      begin: const Offset(0.2, 0),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    );
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  ),
                );
              },
              child: isSearching
                  ? _buildSearchField(context) // widget search
                  : _buildTitle(), // widget title awal
            ),
            actions: [
              IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: Tween<double>(begin: 0.7, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: isSearching
                      ? const Icon(
                          Icons.close_rounded,
                          key: ValueKey('close'),
                          color: Colors.black87,
                        )
                      : const Icon(
                          Icons.search_rounded,
                          key: ValueKey('search'),
                          color: Colors.black87,
                        ),
                ),
                onPressed: () {
                  if (isSearching) {
                    controller.stopSearch();
                  } else {
                    controller.startSearch();
                  }
                },
              ),
              const SizedBox(width: 4),
            ],
          );
        }),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background-home.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: Obx(() {
          // ambil query
          final query = controller.searchQuery.value.trim().toLowerCase();

          // copy dan urutkan dulu berdasarkan createdAt (terbaru di atas)
          var projects = controller.projects.toList()
            ..sort((a, b) {
              final DateTime aTime = (a.createdAt is DateTime)
                  ? a.createdAt as DateTime
                  : DateTime.fromMillisecondsSinceEpoch(0);

              final DateTime bTime = (b.createdAt is DateTime)
                  ? b.createdAt as DateTime
                  : DateTime.fromMillisecondsSinceEpoch(0);

              return bTime.compareTo(aTime); // descending
            });

          // kalau query tidak kosong -> filter
          if (query.isNotEmpty) {
            projects = projects
                .where(
                  (p) =>
                      (p.name ?? '').toString().toLowerCase().contains(query),
                )
                .toList();
          }

          // kalau kosong semua (baik karena memang nggak ada project, atau hasil filter kosong)
          if (projects.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 56,
                      color: Colors.grey.withOpacity(0.6),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.searchQuery.value.isEmpty
                          ? "Belum ada project"
                          : "Project tidak ditemukan",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.searchQuery.value.isEmpty
                          ? "Buat project baru untuk menyimpan template dan hasil photobooth di sini."
                          : "Coba gunakan kata kunci lain yang lebih spesifik.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          // kalau ada data -> tampilkan list
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 100, 16, 100),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];

              final hasFinal =
                  project.finalPhotos != null &&
                  project.finalPhotos!.isNotEmpty;

              // ... card yang sudah kamu punya (pakai `project` ini)
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Card(
                    elevation: 0,
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Get.toNamed(
                          '/frame-editor',
                          arguments: {'projectId': project.id},
                        );
                      },
                      child: Card(
                        elevation: 0,
                        color: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Get.toNamed(
                              '/frame-editor',
                              arguments: {'projectId': project.id},
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // HEADER: ICON + NAMA (center secara vertikal) + MENU
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // ICON BADGE
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFFFFCDD2),
                                            Color(0xFFF8BBD0),
                                          ],
                                        ),
                                      ),
                                      child: Icon(
                                        hasFinal
                                            ? Icons.photo_library_rounded
                                            : Icons.insert_photo_outlined,
                                        color: Colors.pink[600],
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // NAMA PROJECT (tengah vertikal)
                                    Expanded(
                                      child: Text(
                                        project.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),

                                    // MENU BUTTON
                                    IconButton(
                                      icon: const Icon(
                                        Icons.more_vert_rounded,
                                        color: Colors.black54,
                                      ),
                                      onPressed: () {
                                        _showProjectMenu(context, project);
                                      },
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // (opsional) garis pemisah tipis biar rapi
                                Container(
                                  height: 1,
                                  width: double.infinity,
                                  color: const Color.fromARGB(
                                    255,
                                    121,
                                    121,
                                    121,
                                  ).withOpacity(0.5),
                                ),

                                const SizedBox(height: 12),

                                // BUTTON ROW: Setting & Mulai
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF8E8E8E,
                                          ).withOpacity(0.85),
                                          foregroundColor: accentOrange,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          Get.toNamed(
                                            '/frame-editor',
                                            arguments: {
                                              'projectId': project.id,
                                            },
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.tune_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          "Setting",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryColor,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          Get.toNamed(
                                            '/camera',
                                            arguments: project,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.play_circle_fill,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          "Mulai",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                // BUTTON LIHAT HASIL FINAL
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: hasFinal
                                          ? Colors.green[600]
                                          : Colors.white.withOpacity(0.7),
                                      foregroundColor: hasFinal
                                          ? Colors.white
                                          : Colors.grey[800],
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                    onPressed: hasFinal
                                        ? () {
                                            Get.to(
                                              () => FramePreviewPage(),
                                              arguments: project,
                                            );
                                          }
                                        : null,
                                    icon: const Icon(
                                      Icons.image_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      hasFinal
                                          ? "Lihat Hasil Final"
                                          : "Belum Ada Hasil",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9, // 90% lebar layar
        child: FloatingActionButton.extended(
          backgroundColor: primaryColor,
          elevation: 4,
          icon: Icon(Icons.add, color: Colors.white),
          label: const Text(
            "Buat Project Baru",
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
          ),
          onPressed: () => _showCreateProjectDialog(context),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      key: const ValueKey('title'),
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Masintan Photobooth",
          style: GoogleFonts.playfairDisplay(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "Kelola preset & hasil photobooth-mu",
          style: GoogleFonts.poppins(
            color: Colors.grey.shade800,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('searchField'),
        margin: const EdgeInsets.only(right: 8),
        child: TextField(
          autofocus: true,
          cursorColor: Colors.black87,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
          onChanged: controller.onSearchChanged,
          decoration: InputDecoration(
            hintText: "Cari project...",
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey[500],
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.9),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  void _showProjectMenu(BuildContext context, dynamic project) {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Wrap(
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: const Text("Setting project ini"),
                onTap: () {
                  Get.back();
                  Get.toNamed(
                    '/frame-editor',
                    arguments: {'projectId': project.id},
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  "Hapus project",
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  // Tutup bottom sheet / menu dulu
                  Get.back();

                  final confirm = await Get.dialog<bool>(
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          backgroundColor: const Color.fromARGB(
                            255,
                            255,
                            221,
                            221,
                          ),
                          insetPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            18,
                            20,
                            10,
                          ),
                          titlePadding: const EdgeInsets.fromLTRB(
                            20,
                            20,
                            20,
                            0,
                          ),
                          actionsPadding: const EdgeInsets.fromLTRB(
                            16,
                            8,
                            16,
                            16,
                          ),

                          title: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withOpacity(0.16),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.delete_forever_rounded,
                                  color: Colors.redAccent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Hapus Project \"${project.name}\"?",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Color.fromARGB(255, 85, 89, 95),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),

                              const Text(
                                "Semua pengaturan, layout frame, dan hasil foto final "
                                "yang terkait dengan project ini akan dihapus permanen "
                                "dan tidak dapat dikembalikan.",
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: Color.fromARGB(255, 85, 89, 95),
                                ),
                              ),
                            ],
                          ),

                          actions: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              onPressed: () => Get.back(result: false),

                              label: const Text(
                                "Batal",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              onPressed: () => Get.back(result: true),
                              label: const Text(
                                "Hapus",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    barrierDismissible: false,
                  );

                  if (confirm == true) {
                    await controller.deleteProject(project.id!);
                    AppSnackBar.success(
                      "Terhapus",
                      "Project \"${project.name}\" berhasil dihapus",
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateProjectDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();

    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.add_box_rounded,
                      size: 22,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Buat Project Baru",
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Atur nama project untuk memudahkan pencarian.",
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // LABEL
              Text(
                "Nama project",
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 6),

              // TEXT FIELD
              TextField(
                controller: nameController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                style: GoogleFonts.poppins(fontSize: 13, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: "Contoh: Photobooth Wedding Aulia & Raka",
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8F8FA),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: primaryColor.withOpacity(0.9),
                      width: 1.2,
                    ),
                  ),
                ),
                onSubmitted: (_) {
                  final name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    controller.createProject(name);
                    Get.back();
                    AppSnackBar.success(
                      "Berhasil",
                      "Project \"$name\" berhasil dibuat",
                    );
                  }
                },
              ),

              const SizedBox(height: 18),

              // FOOTER BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () => Get.back(),
                    child: Text(
                      "Batal",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isNotEmpty) {
                        controller.createProject(name);
                        Get.back();
                        AppSnackBar.success(
                          "Berhasil",
                          "Project \"$name\" berhasil dibuat",
                        );
                      }
                    },
                    child: Text(
                      "Simpan",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
