import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import 'package:online17000ft_new/components/responsive_helper.dart';
import 'package:online17000ft_new/components/snackbar.dart';
import 'package:online17000ft_new/forms/change_password/change_password.dart';
import 'package:online17000ft_new/profile/profile_page.dart';
import '../login/login_screen.dart';
import '../theme/theme_controller.dart';
import 'app_version.dart';
import 'color_const.dart';
import '../shared_preferences/shared_preferences.dart';
import '../api_helper/api.dart';
import '../modals/profile_modal.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Future<ProfileData?> _loadProfile() async {
    final userData = await UserSession.getUserData();

    if (userData == null || userData["emp_id"] == null) return null;

    final empId = userData["emp_id"].toString();
    final profileRes = await ApiHelper.getProfile(empId);

    return profileRes.data;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    double screenWidth = MediaQuery.of(context).size.width;
    double drawerWidth = screenWidth < 600 ? 0.80 : 0.60;

    Future<void> logout() async {
      await UserSession.logout();
      customSnackbarPremium("Success", "Logged out successfully", "success");
      Get.offAll(() => LoginScreen());
    }

    return FractionallySizedBox(
      widthFactor: drawerWidth,
      child: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
                Colors.grey.shade50,
              ],
              stops: const [0.0, 0.4, 0.4],
            ),
          ),
          child: Column(
            children: [
              // 🔥 FETCH PROFILE FROM API HERE
              FutureBuilder<ProfileData?>(
                future: _loadProfile(),
                builder: (context, snapshot) {
                  String name = "USER";
                  String location = "LOCATION";
                  String? profileImg;

                  if (snapshot.hasData && snapshot.data != null) {
                    final p = snapshot.data!;
                    name =
                        [
                              p.firstName,
                              if (p.middleName != null &&
                                  p.middleName!.isNotEmpty)
                                p.middleName,
                              if (p.lastName != null && p.lastName!.isNotEmpty)
                                p.lastName,
                            ]
                            .where((e) => e != null && e.trim().isNotEmpty)
                            .join(" ")
                            .toUpperCase();

                    location =
                        p.location.isNotEmpty
                            ? p.location.toUpperCase()
                            : "LOCATION";

                    profileImg = p.profileImg;
                  }

                  String version =
                      AppVersion.getCurrentVersion() != null
                          ? AppVersion.getCurrentVersion()!.toUpperCase()
                          : "VERSION";

                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      24,
                      MediaQuery.of(context).padding.top + 32,
                      24,
                      40,
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: CircleAvatar(
                              radius: responsive.responsiveValue(
                                small: 45,
                                medium: 50,
                                large: 55,
                              ),
                              backgroundColor: Colors.white,
                              backgroundImage:
                                  (profileImg != null && profileImg!.isNotEmpty)
                                      ? NetworkImage(profileImg!)
                                      : null,
                              child:
                                  (profileImg == null || profileImg!.isEmpty)
                                      ? Icon(
                                        Icons.person_rounded,
                                        size: responsive.responsiveValue(
                                          small: 45,
                                          medium: 50,
                                          large: 55,
                                        ),
                                        color: AppColors.primary,
                                      )
                                      : null,
                            ),
                          ),
                        ),

                        SizedBox(
                          height: responsive.responsiveValue(
                            small: 20,
                            medium: 22,
                            large: 24,
                          ),
                        ),

                        // NAME from API
                        Text(
                          name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsive.responsiveValue(
                              small: 22,
                              medium: 24,
                              large: 26,
                            ),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        // LOCATION from API
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  location,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: responsive.responsiveValue(
                                      small: 11,
                                      medium: 12,
                                      large: 13,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // VERSION Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            version,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: responsive.responsiveValue(
                                small: 10,
                                medium: 11,
                                large: 12,
                              ),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Menu Items --------------------
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: ListView(
                    children: [
                      _buildStylishMenuItem(
                        context: context,
                        icon: Icons.home_rounded,
                        title: "Home",
                        subtitle: "Back to dashboard",
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade400, Colors.blue.shade600],
                        ),
                        onTap: () => Get.back(),
                      ),

                      const SizedBox(height: 16),

                      _buildStylishMenuItem(
                        context: context,
                        icon: Icons.person_rounded,
                        title: "Profile",
                        subtitle: "View your profile",
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.shade400,
                            Colors.purple.shade600,
                          ],
                        ),
                        onTap: () => Get.to(() => ProfileScreen()),
                      ),
                      const SizedBox(height: 16),
                      _buildStylishMenuItem(
                        context: context,
                        icon: Icons.person_rounded,
                        title: "Change Password",
                        subtitle: "Update your account password",
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.shade400,
                            Colors.purple.shade600,
                          ],
                        ),
                        onTap: () => Get.to(() => ChangePasswordScreen()),
                      ),

                      const SizedBox(height: 24),
                      const Divider(height: 1),
                      const SizedBox(height: 16),

                      _buildStylishMenuItem(
                        context: context,
                        icon: Icons.logout_rounded,
                        title: "Logout",
                        subtitle: "Sign out of your account",
                        gradient: LinearGradient(
                          colors: [Colors.red.shade400, Colors.red.shade600],
                        ),
                        onTap: logout,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStylishMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: gradient.colors.first.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
