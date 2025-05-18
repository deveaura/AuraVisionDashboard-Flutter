import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cameras/presentation/pages/cameras_page.dart';
import '../../../campus_areas/presentation/pages/campus_areas_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../users/presentation/pages/users_page.dart';
import '../../../violations/presentation/pages/violations_page.dart';
import '../../data/enums/feature_enum.dart';
import '../cubit/home_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PageController _pageController;
  late final HomeCubit _cubit;

  final _pages = [
    CamerasPage(),
    CampusAreasPage(),
    ViolationsPage(),
    UsersPage(),
    NotificationsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _cubit = context.read<HomeCubit>();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    _cubit.changePage(index);
  }

  void _onNavigationRailSelected(int index) {
    _pageController.jumpToPage(index);
    _cubit.changePage(index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Scaffold(
          appBar: _buildAppBar(),
          drawer: _buildDrawer(),
          body: Row(
            children: [
              _buildNavigationRail(state.currentPageIndex),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _pages[index];
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        'AuraVision Dashboard',
        style: AppStyles.f23w500.copyWith(
          fontFamily: AppTheme.candal,
          shadows: [
            Shadow(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
              offset: Offset(0, 3.sp),
              blurRadius: 4.sp,
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer() {
    final userName = 'John Doe'; // Placeholder for now

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            accountName: Text(
              userName,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
            ),
            accountEmail: null,
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.grey,
              // backgroundImage: NetworkImage(userImageUrl),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: Text('Profile', style: TextStyle(fontSize: 16.sp)),
                  onTap: () {
                    // Navigate to settings or handle tap
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: Text('Settings', style: TextStyle(fontSize: 16.sp)),
                  onTap: () {
                    // Navigate to settings or handle tap
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(
                'Logout',
                style: TextStyle(color: Colors.red, fontSize: 16.sp),
              ),
              onTap: () {
                // Handle logout action
              },
            ),
          ),
        ],
      ),
    );
  }

  NavigationRail _buildNavigationRail(int selectedIndex) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      elevation: 1,
      onDestinationSelected: _onNavigationRailSelected,
      labelType: NavigationRailLabelType.all,
      indicatorColor: Theme.of(context).colorScheme.primary,
      destinations: [
        for (final feature in Feature.values)
          NavigationRailDestination(
            icon: Icon(feature.icon),
            selectedIcon: Icon(feature.selectedIcon),
            label: Text(feature.name).tr(),
          ),
      ],
    );
  }
}
