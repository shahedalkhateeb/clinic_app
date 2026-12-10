import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/department_model.dart';

class DepartmentProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<DepartmentModel> _departments = [];
  bool _isLoading = false;

  List<DepartmentModel> get departments => _departments;
  bool get isLoading => _isLoading;

  Future<void> loadDepartments() async {
    _isLoading = true;
    notifyListeners();

    _departments = await _db.getDepartments();

    _isLoading = false;
    notifyListeners();
  }
}
