import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/doctor_model.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<DoctorModel> _favorites = [];
  Set<int> _favoriteIds = {};

  List<DoctorModel> get favorites => _favorites;

  bool isFavorite(int? doctorId) => _favoriteIds.contains(doctorId);

  Future<void> loadFavorites(int userId) async {
    _favorites = await _db.getFavoriteDoctors(userId);
    _favoriteIds = _favorites.map((d) => d.id!).toSet();
    notifyListeners();
  }

  Future<void> toggleFavorite(int userId, DoctorModel doctor) async {
    if (isFavorite(doctor.id)) {
      await _db.removeFavorite(userId, doctor.id!);
    } else {
      await _db.addFavorite(userId, doctor.id!);
    }
    await loadFavorites(userId);
  }

  void clear() {
    _favorites = [];
    _favoriteIds = {};
    notifyListeners();
  }
}
