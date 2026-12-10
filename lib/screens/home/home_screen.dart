import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/department_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_background.dart';
import '../../widgets/department_card.dart';
import '../../widgets/doctor_card.dart';
import '../appointments/my_bookings_screen.dart';
import '../doctors/doctor_details_screen.dart';
import '../doctors/doctors_screen.dart';
import '../messages/messages_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/settings_screen.dart';
import 'all_departments_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  final bool openSettings;

  const HomeScreen({
    super.key,
    this.initialIndex = 0,
    this.openSettings = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
      if (widget.openSettings) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
      }
    });
  }

  void _loadUserData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    context.read<AppointmentProvider>().loadAppointments(user.id!);
    context.read<FavoriteProvider>().loadFavorites(user.id!);
    context.read<NotificationProvider>().loadNotifications(user.id!);
    context.read<MessageProvider>().loadConversations(user.id!);
  }

  void _openTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final unreadMessages = context.watch<MessageProvider>().unreadCount;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const _HomeTab(),
          MyBookingsScreen(onBack: () => _openTab(0)),
          MessagesScreen(onBack: () => _openTab(0)),
          ProfileScreen(onOpenBookings: () => _openTab(1)),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _openTab,
          backgroundColor: AppColors.card,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textGrey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: tr('Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              activeIcon: const Icon(Icons.calendar_month),
              label: tr('Bookings'),
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: unreadMessages > 0,
                label: Text('$unreadMessages'),
                child: const Icon(Icons.mail_outline),
              ),
              activeIcon: Badge(
                isLabelVisible: unreadMessages > 0,
                label: Text('$unreadMessages'),
                child: const Icon(Icons.mail),
              ),
              label: tr('Messages'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: tr('Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<DepartmentProvider>().loadDepartments();
      context.read<DoctorProvider>().loadTopDoctors();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDoctor(DoctorModel doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DoctorDetailsScreen(doctor: doctor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final departmentProvider = context.watch<DepartmentProvider>();
    final doctorProvider = context.watch<DoctorProvider>();
    final firstName = (user?.fullName ?? '').split(' ').first;
    final isSearching = _searchController.text.trim().isNotEmpty;

    return AppBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 60, 22, 24),
        children: [
          Text(
            tr('Hello, {name}', {'name': firstName}),
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            tr('How are you today'),
            style: TextStyle(fontSize: 18, color: AppColors.textDark),
          ),
          const SizedBox(height: 22),

          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {});
              context.read<DoctorProvider>().search(value);
            },
            style: TextStyle(color: AppColors.textDark, fontSize: 13),
            decoration: InputDecoration(
              hintText: tr('Search for a doctor or specialty'),
              hintStyle: TextStyle(fontSize: 12, color: AppColors.textGrey),
              prefixIcon: Icon(Icons.search, color: AppColors.textGrey),
              suffixIcon: isSearching
                  ? IconButton(
                      icon: Icon(Icons.close, color: AppColors.textGrey),
                      onPressed: () {
                        _searchController.clear();
                        context.read<DoctorProvider>().search('');
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.primaryLight,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 22),

          if (isSearching) ...[
            Text(tr('Search results'), style: AppStyles.sectionTitle),
            const SizedBox(height: 12),
            if (doctorProvider.searchResults.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(
                  child: Text(tr('No results'),
                      style: TextStyle(color: AppColors.textGrey)),
                ),
              ),
            ...doctorProvider.searchResults.map(
              (doctor) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DoctorCard(
                    doctor: doctor, onTap: () => _openDoctor(doctor)),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: Text(tr('Specializations'),
                      style: AppStyles.sectionTitle),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const AllDepartmentsScreen()),
                  ),
                  child: Text(tr('View All'),
                      style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 96,
              child: departmentProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: departmentProvider.departments.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final department =
                            departmentProvider.departments[index];
                        return SizedBox(
                          width: 92,
                          child: DepartmentCard(
                            department: department,
                            iconSize: 24,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    DoctorsScreen(department: department),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 22),
            Text(tr('Top doctors'), style: AppStyles.sectionTitle),
            const SizedBox(height: 12),
            ...doctorProvider.topDoctors.map(
              (doctor) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DoctorCard(
                    doctor: doctor, onTap: () => _openDoctor(doctor)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
