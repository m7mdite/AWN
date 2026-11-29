import 'package:get/get.dart';

import '../services/remote/public_remotes/post_remote.dart';
import '../controllers/public_controllers/post_controller.dart';

class FeedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PostController>(() => PostController());
    Get.lazyPut<PostRemote>(() => PostRemote(Get.find()));
  }
}