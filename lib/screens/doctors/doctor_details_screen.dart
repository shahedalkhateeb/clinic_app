import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/department_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/review_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_image.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/star_rating.dart';
import '../appointments/booking_screen.dart';
import '../messages/chat_screen.dart';
import 'evaluation_screen.dart';

class DoctorDetailsScreen extends StatefulWidget {
  final DoctorModel doctor;

  const DoctorDetailsScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  late DoctorModel _doctor;

  @override
  void initState() {
    super.initState();
    _doctor = widget.doctor;
  }

  Future<void> _openEvaluation() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EvaluationScreen(doctor: _doctor)),
    );
    if (!mounted) return;
    final reviews = context.read<ReviewProvider>();
    if (reviews.latestDoctorId == _doctor.id && reviews.latestRating != null) {
      setState(() => _doctor = _doctor.copyWith(rating: reviews.latestRating));
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isFavorite = favoriteProvider.isFavorite(_doctor.id);
    final departments = context.watch<DepartmentProvider>().departments;
    String? departmentName;
    for (final d in departments) {
      if (d.id == _doctor.departmentId) departmentName = d.name;
    }

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: tr('Doctor details'),
              action: IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppColors.heart : AppColors.textDark,
                ),
                onPressed: () {
                  final user = context.read<AuthProvider>().currentUser!;
                  favoriteProvider.toggleFavorite(user.id!, _doctor);
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: AppStyles.tileDecoration,
                      child: Column(
                        children: [
                          AppImage(path: _doctor.image, size: 80),
                          const SizedBox(height: 10),
                          Text(
                            tr(_doctor.name),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr(_doctor.specialty ?? ''),
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textGrey),
                          ),
                          const SizedBox(height: 6),
                          StarRating(rating: _doctor.rating, size: 18),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _InfoRow(
                        label: tr('Department'),
                        value: tr(departmentName ?? '-')),
                    _InfoRow(
                      label: tr('Experience'),
                      value: tr('{n} years', {'n': '${_doctor.experience}'}),
                    ),
                    _InfoRow(
                      label: tr('Consultation fee'),
                      value:
                          '${_doctor.price.toStringAsFixed(0)}${AppStyles.currency}',
                    ),
                    InkWell(
                      onTap: _openEvaluation,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppStyles.cardDecoration,
                        child: Row(
                          children: [
                            Text(
                              _doctor.rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tr('See the evaluations of patients'),
                                style: TextStyle(
                                    fontSize: 13, color: AppColors.textDark),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios,
                                size: 14, color: AppColors.textDark),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: AppStyles.primaryButton,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(doctor: _doctor),
                        ),
                      ),
                      child: Text(tr('Book an appointment')),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: AppStyles.lightButton,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(doctor: _doctor),
                        ),
                      ),
                      icon: const Icon(Icons.mail_outline, size: 18),
                      label: Text(tr('Message the doctor')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(fontSize: 14, color: AppColors.textDark)),
        ],
      ),
    );
  }
}
