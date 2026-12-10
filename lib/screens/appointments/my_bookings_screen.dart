import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/screen_header.dart';
import 'booking_details_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const MyBookingsScreen({super.key, this.onBack});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _tab = 0;

  Future<void> _load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<AppointmentProvider>().loadAppointments(user.id!);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final List<AppointmentModel> list = _tab == 0
        ? provider.upcoming
        : _tab == 1
            ? provider.completed
            : provider.cancelled;

    return AppBackground(
      child: Column(
        children: [
          ScreenHeader(title: tr('My Booking'), onBack: widget.onBack),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _tabButton(tr('Next'), 0),
              const SizedBox(width: 8),
              _tabButton(tr('Complete'), 1),
              const SizedBox(width: 8),
              _tabButton(tr('Cancel'), 2),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: provider.isLoading && provider.appointments.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: list.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 120),
                              Icon(Icons.event_busy,
                                  size: 60, color: AppColors.border),
                              const SizedBox(height: 12),
                              Center(
                                child: Text(
                                  tr('No bookings here yet'),
                                  style: TextStyle(color: AppColors.textGrey),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(36, 0, 36, 24),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) => AppointmentCard(
                              appointment: list[index],
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BookingDetailsScreen(
                                      appointmentId: list[index].id!),
                                ),
                              ),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final isSelected = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
