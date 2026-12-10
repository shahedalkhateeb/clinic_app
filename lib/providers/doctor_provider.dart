import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/doctor_model.dart';

class DoctorProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<DoctorModel> _doctors = [];
  List<DoctorModel> _topDoctors = [];
  List<DoctorModel> _searchResults = [];
  bool _isLoading = false;

  List<DoctorModel> get doctors => _doctors;
  List<DoctorModel> get topDoctors => _topDoctors;
  List<DoctorModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;

  Future<void> loadDoctors(int departmentId) async {
    _doctors = [];
    _isLoading = true;
    notifyListeners();

    _doctors = await _db.getDoctorsByDepartment(departmentId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTopDoctors() async {
    _topDoctors = await _db.getTopDoctors();
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = await _db.searchDoctors(query.trim());
    }
    notifyListeners();
  }

  void updateRating(int doctorId, double rating) {
    List<DoctorModel> update(List<DoctorModel> list) => list
        .map((d) => d.id == doctorId ? d.copyWith(rating: rating) : d)
        .toList();
    _doctors = update(_doctors);
    _topDoctors = update(_topDoctors);
    _searchResults = update(_searchResults);
    notifyListeners();
  }
}
