import 'doctor_model.dart';

class AppointmentModel {
  static const String statusConfirmed = 'Confirmed';
  static const String statusCancelled = 'Cancelled';

  final int? id;
  final int userId;
  final int doctorId;
  final String appointmentDate;
  final String appointmentTime;
  final String status;

  final String? doctorName;
  final String? doctorImage;
  final String? doctorSpecialty;
  final int? doctorExperience;
  final double? doctorRating;
  final double? doctorPrice;
  final int? departmentId;
  final String? departmentName;

  AppointmentModel({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.status,
    this.doctorName,
    this.doctorImage,
    this.doctorSpecialty,
    this.doctorExperience,
    this.doctorRating,
    this.doctorPrice,
    this.departmentId,
    this.departmentName,
  });

  bool get isCancelled => status == statusCancelled;

  bool get isCompleted {
    if (isCancelled) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime.parse(appointmentDate).isBefore(today);
  }

  bool get isUpcoming => !isCancelled && !isCompleted;

  String get bookingNumber => '#DR-$id';

  DoctorModel get doctor => DoctorModel(
        id: doctorId,
        departmentId: departmentId ?? 0,
        name: doctorName ?? '',
        specialty: doctorSpecialty,
        experience: doctorExperience ?? 0,
        rating: doctorRating ?? 0,
        price: doctorPrice ?? 0,
        image: doctorImage,
      );

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      doctorId: map['doctor_id'] as int,
      appointmentDate: map['appointment_date'] as String,
      appointmentTime: map['appointment_time'] as String,
      status: map['status'] as String,
      doctorName: map['doctor_name'] as String?,
      doctorImage: map['doctor_image'] as String?,
      doctorSpecialty: map['doctor_specialty'] as String?,
      doctorExperience: (map['doctor_experience'] as num?)?.toInt(),
      doctorRating: (map['doctor_rating'] as num?)?.toDouble(),
      doctorPrice: (map['doctor_price'] as num?)?.toDouble(),
      departmentId: map['department_id'] as int?,
      departmentName: map['department_name'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate,
      'appointment_time': appointmentTime,
      'status': status,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
