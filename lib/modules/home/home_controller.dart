import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/db/database_helper.dart';
import '../../data/models/project_model.dart';

class HomeController extends GetxController {
  RxList<ProjectModel> projects = <ProjectModel>[].obs;
  RxBool isSearching = false.obs;
  RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  void startSearch() {
    isSearching.value = true;
  }

  void stopSearch() {
    isSearching.value = false;
    searchQuery.value = '';
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    // TODO: filter project sesuai query kalau mau
  }

  Future<void> loadProjects() async {
    projects.value = await DatabaseHelper.instance.getProjects();
  }

  Future<void> createProject(String name) async {
    final newProject = ProjectModel(
      name: name,
      shots: 1,
      timer: 3,
      delay: 1,
      framePath: null,
      layout: null,
      createdAt: DateFormat("yyyy-MM-dd HH:mm:ss").format(DateTime.now()),
    );

    await DatabaseHelper.instance.insertProject(newProject);
    await loadProjects();
  }

  Future<void> deleteProject(int id) async {
    await DatabaseHelper.instance.deleteProject(id);
    await loadProjects();
  }
}
