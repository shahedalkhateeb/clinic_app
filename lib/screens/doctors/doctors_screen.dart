import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/department_model.dart';
import '../../providers/doctor_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/doctor_card.dart';
import '../../widgets/screen_header.dart';
import 'doctor_details_screen.dart';

class DoctorsScreen extends StatefulWidget {
  final DepartmentModel department;

  const DoctorsScreen({super.key, required this.department});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => context.read<DoctorProvider>().loadDoctors(widget.department.id!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorProvider = context.watch<DoctorProvider>();

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr(widget.department.name)),
            Expanded(
              child: doctorProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : doctorProvider.doctors.isEmpty
                      ? Center(
                          child: Text(
                            tr('No doctors in this department yet'),
                            style: TextStyle(color: AppColors.textGrey),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                          itemCount: doctorProvider.doctors.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final doctor = doctorProvider.doctors[index];
                            return DoctorCard(
                              doctor: doctor,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DoctorDetailsScreen(doctor: doctor),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
