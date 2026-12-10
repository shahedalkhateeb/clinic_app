import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/department_provider.dart';
import '../../utils/app_strings.dart';
import '../../widgets/app_background.dart';
import '../../widgets/department_card.dart';
import '../../widgets/screen_header.dart';
import '../doctors/doctors_screen.dart';

class AllDepartmentsScreen extends StatelessWidget {
  const AllDepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final departments = context.watch<DepartmentProvider>().departments;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('All specialties')),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                itemCount: departments.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final department = departments[index];
                  return DepartmentCard(
                    department: department,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DoctorsScreen(department: department),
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
