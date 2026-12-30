import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/api_helper/api.dart';
import 'package:online17000ft_new/forms/expense_claim/expense_claim.dart';
import 'package:online17000ft_new/forms/leave_application/leave_application.dart';
import 'package:online17000ft_new/forms/travel_requisition_form/trf.dart';
import 'package:online17000ft_new/homepage/employee_task.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/app_version.dart';
import '../components/color_const.dart';
import '../components/drawer.dart';
import '../components/responsive_helper.dart';
import '../components/snackbar.dart';
import '../forms/daily_allowance/daily_allowance.dart' show DailyAllowance;
import '../forms/expense_form/expense_form.dart';
import '../login/login_screen.dart';
import '../modals/profile_modal.dart';
import '../shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  Map<String, dynamic>? userData;
  List<EmployeeTask> onlineTasks = [];
  bool isLoading = true;

  late AnimationController _headerAnimationController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  ProfileData? profile; // <-- ADDED
  String fullName = "User"; // <-- ADDED
  @override
  void initState() {
    super.initState();
    _setupAnimations();
    loadUserData();
    checkAppVersion();
  }

  void _setupAnimations() {
    // Header animations
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _headerAnimationController,
        curve: Curves.easeOut,
      ),
    );

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _headerAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Future<void> checkAppVersion() async {
    try {
      final apiVersionRes = await ApiHelper.getAppVersion();
      final apiVersion = apiVersionRes.version;
      final currentVersion = AppVersion.getCurrentVersion();

      if (apiVersion != currentVersion) {
        if (!mounted) return;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => _UpdateDialog(),
        );
      }
    } catch (e) {
      print("Version check failed: $e");
    }
  }

  Future<void> logout() async {
    await UserSession.logout();
    customSnackbarPremium("Success", "Logged out successfully", "success");
    Get.offAll(() => LoginScreen());
  }

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    setState(() => userData = data);

    // 🔥 LOAD PROFILE FROM API
    if (data != null && data["emp_id"] != null) {
      final empId = data["emp_id"].toString();
      final profileRes = await ApiHelper.getProfile(empId);
      profile = profileRes.data;

      if (profile != null) {
        String f = profile!.firstName.trim();
        String m = (profile!.middleName ?? "").trim();
        String l = (profile!.lastName ?? "").trim();

        fullName = [f, m, l].where((e) => e.isNotEmpty).join(" ");
      }
    }

    await empTask();

    if (mounted) {
      _headerAnimationController.forward();
    }
  }

  Future<void> empTask() async {
    if (userData == null) return;

    final rawId = userData?['emp_id'];
    final empId = int.tryParse(rawId.toString());

    if (empId == null) return;

    final tasks = await ApiHelper.employeeTask(empId);

    if (mounted) {
      setState(() {
        onlineTasks = tasks;
        isLoading = false;
      });
    }
  }

  navigateTask(String? formName) {
    switch (formName) {
      case "Expense Form":
        Get.to(() => ExpenseForm());
        break;
      case "Daily Allowance":
        Get.to(() => DailyAllowance());
        break;
      case "Expense Claim Form":
        Get.to(() => ExpenseClaim());
        break;
      case "Travel Requisition Form":
        Get.to(() => TrfForm());
        break;
      case "Leave Application Form":
        Get.to(() => LeaveApplication());
        break;
      case "Pending Payments":
        break;
    }
  }

  IconData _getTaskIcon(String? formName) {
    switch (formName) {
      case "Expense Form":
        return Icons.receipt_long_rounded;
      case "Pending Payments":
        return Icons.pending_actions_rounded;
      case "Daily Allowance":
        return Icons.event_available_rounded;
      case "Travel Requisition Form":
        return Icons.event_available_rounded;
      case "Expense Claim Form":
        return Icons.schedule_rounded;
      case "Leave Application Form":
        return Icons.schedule_rounded;
      default:
        return Icons.assignment_rounded;
    }
  }

  Color _getTaskColor(int index) {
    final colors = [
      Colors.blue.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.orange.shade400,
      Colors.pink.shade400,
      Colors.indigo.shade400,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Dashboard',
          style: AppStyles.appBarTitle(context, Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: logout,
            tooltip: 'Logout',
          ),
          const SizedBox(width: 8),
        ],

        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
            ),
          ),
        ),
      ),

      drawer: const AppDrawer(),
      body:
          userData == null || isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 4,
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Loading your tasks...',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
              : CustomScrollView(
                slivers: [
                  // Welcome Header
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _headerFadeAnimation,
                      child: SlideTransition(
                        position: _headerSlideAnimation,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primary,
                                AppColors.primary.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(30),
                              bottomRight: Radius.circular(30),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 600),
                                tween: Tween(begin: 0.0, end: 1.0),
                                curve: Curves.easeOut,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value.clamp(0.0, 1.0),
                                    child: Transform.translate(
                                      offset: Offset(0, 20 * (1 - value)),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  'Welcome back,',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsive.responsiveValue(
                                      small: 22,
                                      medium: 24,
                                      large: 26,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 800),
                                tween: Tween(begin: 0.0, end: 1.0),
                                curve: Curves.easeOut,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value.clamp(0.0, 1.0),
                                    child: Transform.translate(
                                      offset: Offset(0, 20 * (1 - value)),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  fullName,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: responsive.responsiveValue(
                                      small: 20,
                                      medium: 24,
                                      large: 28,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 1000),
                                tween: Tween(begin: 0.0, end: 1.0),
                                curve: Curves.easeOut,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value.clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: (0.8 + (0.2 * value)).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.task_alt_rounded,
                                          color: Colors.white,
                                          size: responsive.responsiveValue(
                                            small: 20,
                                            medium: 22,
                                            large: 24,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${onlineTasks.length} Tasks Available',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: responsive.responsiveValue(
                                            small: 14,
                                            medium: 16,
                                            large: 18,
                                          ),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Tasks Section Title
                  SliverToBoxAdapter(
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 600),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value.clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(30 * (1 - value), 0),
                            child: child,
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Your Tasks',
                              style: TextStyle(
                                fontSize: responsive.responsiveValue(
                                  small: 20,
                                  medium: 22,
                                  large: 24,
                                ),
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Tasks Grid
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: responsive.responsiveValue(
                          small: 2,
                          medium: 3,
                          large: 4,
                        ),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final task = onlineTasks[index];
                        final color = _getTaskColor(index);
                        final icon = _getTaskIcon(task.formName);

                        return AnimatedTaskCard(
                          index: index,
                          task: task,
                          color: color,
                          icon: icon,
                          responsive: responsive,
                          onTap: () => navigateTask(task.formName),
                        );
                      }, childCount: onlineTasks.length),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
    );
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }
}

// Animated Task Card Widget
class AnimatedTaskCard extends StatefulWidget {
  final int index;
  final EmployeeTask task;
  final Color color;
  final IconData icon;
  final Responsive responsive;
  final VoidCallback onTap;

  const AnimatedTaskCard({
    super.key,
    required this.index,
    required this.task,
    required this.color,
    required this.icon,
    required this.responsive,
    required this.onTap,
  });

  @override
  State<AnimatedTaskCard> createState() => _AnimatedTaskCardState();
}

class _AnimatedTaskCardState extends State<AnimatedTaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    final delay = widget.index * 100;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        // Clamp values to ensure they're within valid ranges
        final opacity = value.clamp(0.0, 1.0);
        final scale = (0.8 + (0.2 * value)).clamp(0.0, 1.0);

        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTapDown: (_) => _scaleController.forward(),
          onTapUp: (_) {
            _scaleController.reverse();
            widget.onTap();
          },
          onTapCancel: () => _scaleController.reverse(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.15),
                  spreadRadius: 0,
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  spreadRadius: 0,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Gradient overlay
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          widget.color.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(20),
                      ),
                    ),
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Hero(
                        tag:
                            'task_icon_${widget.index}_${widget.task.formName}',
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                widget.color.withOpacity(0.2),
                                widget.color.withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: widget.color.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.color,
                            size: widget.responsive.responsiveValue(
                              small: 28,
                              medium: 32,
                              large: 36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.task.formName ?? "No Name",
                        style: TextStyle(
                          fontSize: widget.responsive.responsiveValue(
                            small: 13,
                            medium: 14,
                            large: 15,
                          ),
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Tap indicator
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: widget.color,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }
}

class _UpdateDialog extends StatelessWidget {
  const _UpdateDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.25),
              blurRadius: 40,
              spreadRadius: 0,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gradient header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.8),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Update Required',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'A new version of the app is available. Please update from the Play Store to continue using the app.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14.5,
                  height: 1.6,
                ),
              ),
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Divider(color: Colors.grey.shade200, height: 1),
            ),

            // Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () async {
                    await _launchPlayStore();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.85),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.open_in_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'OK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchPlayStore() async {
    final Uri url = Uri.parse(
      'https://play.google.com/store/apps/details?id=org.foundation17000ft.online',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}
