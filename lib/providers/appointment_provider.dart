import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/appointment_model.dart';

class AppointmentProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;

  List<AppointmentModel> get upcoming =>
      _appointments.where((a) => a.isUpcoming).toList();
  List<AppointmentModel> get completed =>
      _appointments.where((a) => a.isCompleted).toList().reversed.toList();
  List<AppointmentModel> get cancelled =>
      _appointments.where((a) => a.isCancelled).toList();

  Future<void> loadAppointments(int userId) async {
    _isLoading = true;
    notifyListeners();

    _appointments = await _db.getAppointmentsByUser(userId);

    _isLoading = false;
    notifyListeners();
  }

  Future<int?> bookAppointment({
    required int userId,
    required int doctorId,
    required String date,
    required String time,
  }) async {
    try {
      final appointment = AppointmentModel(
        userId: userId,
        doctorId: doctorId,
        appointmentDate: date,
        appointmentTime: time,
        status: AppointmentModel.statusConfirmed,
      );
      final id = await _db.insertAppointment(appointment);
      await loadAppointments(userId);
      return id;
    } catch (e) {
      return null;
    }
  }

  AppointmentModel? findById(int id) {
    for (final a in _appointments) {
      if (a.id == id) return a;
    }
    return null;
  }

  bool isAlreadyBooked(int doctorId, String date, String time) {
    return _appointments.any((a) =>
        !a.isCancelled &&
        a.doctorId == doctorId &&
        a.appointmentDate == date &&
        a.appointmentTime == time);
  }

  Future<void> cancelAppointment(int appointmentId, int userId) async {
    await _db.updateAppointmentStatus(
      appointmentId,
      AppointmentModel.statusCancelled,
    );
    await loadAppointments(userId);
  }

  Future<void> rescheduleAppointment({
    required int appointmentId,
    required int userId,
    required String date,
    required String time,
  }) async {
    await _db.updateAppointmentDateTime(appointmentId, date, time);
    await loadAppointments(userId);
  }

  void clear() {
    _appointments = [];
    notifyListeners();
  }
}
