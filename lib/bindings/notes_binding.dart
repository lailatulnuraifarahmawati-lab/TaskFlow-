import 'package:get/get.dart';

import '../controllers/notes_controller.dart';

/// Binding untuk halaman terlindungi (/catatan) yang mendaftarkan NotesController.
class NotesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotesController>(() => NotesController());
  }
}

