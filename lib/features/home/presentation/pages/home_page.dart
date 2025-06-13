import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/presentation/cubit/user/user_cubit.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../cameras/presentation/pages/cameras_page.dart';
import '../../../campus_areas/presentation/pages/campus_areas_page.dart';
import '../../../logs/presentation/pages/logs_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../statistics/presentation/pages/statistics_page.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../../users/presentation/pages/users_page.dart';
import '../../../violations/presentation/pages/violations_page.dart';
import '../../data/feature_enum.dart';
import '../cubit/home_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PageController _pageController;
  late final HomeCubit _cubit;
  late final UserCubit _userCubit;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _cubit = context.read<HomeCubit>();
    _userCubit = context.read<UserCubit>();
    _userCubit.init(context);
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
    return MultiBlocListener(
      listeners: [
        BlocListener<TokenManagementCubit, TokenManagementState>(
          listener: (context, state) {
            if (state is Authenticated &&
                (_userCubit.state.status == UserStatus.logoutError ||
                    _userCubit.state.status == UserStatus.fetchingError)) {
              _userCubit.init(context);
            }
          },
        ),
        BlocListener<UserCubit, UserState>(
          listener: (context, state) {
            if (state.status == UserStatus.fetchingError) {
              if (state.errorMessage == null || state.errorMessage!.isEmpty) {
                return;
              }
              AppToast.show(
                context: context,
                type: AppToastType.error,
                description: state.errorMessage!,
              );
            }
          },
        ),
      ],
      child: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          if (state.status == UserStatus.fetchingUserDetails) {
            return Scaffold(body: LoadingDialog());
          }
          if (state.status == UserStatus.fetchingError) {
            return Scaffold(
              body: Center(
                child: Text(
                  AppStrings.somethingWentWrong,
                  style: AppStyles.f23w700,
                ),
              ),
            );
          }
          final isAdmin = state.userModel!.roleId == UserRole.admin.id;
          final pages = [
            CamerasPage(),
            if (!isAdmin) CampusAreasPage(),
            ViolationsPage(),
            if (!isAdmin) UsersPage(),
            if (!isAdmin) LogsPage(),
            StatisticsPage(),
          ];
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
                        physics: NeverScrollableScrollPhysics(),
                        onPageChanged: _onPageChanged,
                        itemCount: pages.length,
                        itemBuilder: (context, index) {
                          return pages[index];
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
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
    return Drawer(
      child: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          return Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                accountName: Text(
                  "${state.userModel!.profile!.firstName} ${state.userModel!.profile!.lastName}",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                accountEmail: null,
                currentAccountPicture: CircleAvatar(
                  backgroundImage: CachedNetworkImageProvider(
                    "${ApiUrls.baseApiUrl}${state.userModel!.profile!.image.url}",
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(
                        AppStrings.profile,
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      onTap: () {
                        context.pushNamed(
                          AppRoutes.userDetails,
                          queryParameters: {
                            'mode': 'viewing',
                            'user_id': '${state.userModel!.id}',
                            'profile': 'true',
                          },
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: Text(
                        AppStrings.settings,
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      onTap: () {
                        SettingsPage.show(context);
                      },
                    ),
                  ],
                ),
              ),
              BlocListener<UserCubit, UserState>(
                listener: (context, state) {
                  if (state.status == UserStatus.loggingOut) {
                    LoadingDialog.show(context);
                  }
                  if (state.status == UserStatus.loggedOut) {
                    context.pop();
                    context.goNamed(AppRoutes.splashScreen);
                  }
                  if (state.status == UserStatus.logoutError) {
                    context.pop();
                    if (state.errorMessage == null ||
                        state.errorMessage!.isEmpty) {
                      return;
                    }
                    AppToast.show(
                      context: context,
                      type: AppToastType.error,
                      description: state.errorMessage!,
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      AppStrings.logout,
                      style: TextStyle(color: Colors.red, fontSize: 16.sp),
                    ),
                    onTap: () => context.read<UserCubit>().logout(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  NavigationRail _buildNavigationRail(int selectedIndex) {
    final adminFeatures = [
      Feature.cameras,
      Feature.violations,
      Feature.statistics,
    ];
    final isAdmin = _userCubit.state.userModel!.roleId == UserRole.admin.id;
    return NavigationRail(
      selectedIndex: selectedIndex,
      elevation: 1,
      onDestinationSelected: _onNavigationRailSelected,
      labelType: NavigationRailLabelType.all,
      indicatorColor: Theme.of(context).colorScheme.primary,
      destinations: [
        if (isAdmin)
          for (final feature in adminFeatures)
            NavigationRailDestination(
              icon: Icon(feature.icon),
              selectedIcon: Icon(feature.selectedIcon),
              label: Text(feature.name).tr(),
            )
        else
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
