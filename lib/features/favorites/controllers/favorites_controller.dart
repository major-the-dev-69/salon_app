import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../salon_detail/models/salon_model.dart';
import '../repository/favorites_repository.dart';

class FavoritesController extends BaseController {
  FavoritesController(this._repo);
  final FavoritesRepository _repo;

  final favorites = <SalonModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    await safeCall(() async {
      favorites.assignAll(await _repo.getFavorites());
    });
  }
}
