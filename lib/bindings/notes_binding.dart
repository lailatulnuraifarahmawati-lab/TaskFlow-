import 'package:get/get.dart';

import '../controllers/notes_controller.dart';
import '../controllers/rewards_controller.dart';

/// Binding untuk workspace (/catatan) yang mendaftarkan NotesController & RewardsController.
class NotesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RewardsController>(() => RewardsController());
    Get.lazyPut<NotesController>(() => NotesController());
  }
}
