import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/color_const.dart';
import '../components/custom_textform_field.dart';
import '../components/responsive_helper.dart';
import 'login_controller.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.85),
              AppColors.primary.withOpacity(0.7),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.responsiveValue(
                  small: 24,
                  medium: 40,
                  large: 60,
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.06),
                  // Logo Section with Glow Effect
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.3),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/logo.png',
                      height: responsive.responsiveValue(
                        small: 110,   // bigger on mobile
                        medium: 110,
                        large: 130,
                      ),
                      width: responsive.responsiveValue(
                        small: 110,
                        medium: 110,
                        large: 130,
                      ),

                    ),

                  ),

                  SizedBox(height: screenHeight * 0.04),

                  // Welcome Text
                  Text(
                    'Welcome Back!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.responsiveValue(
                        small: 32,
                        medium: 38,
                        large: 44,
                      ),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.2),
                          offset: const Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Login to your account',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.95),
                      fontSize: responsive.responsiveValue(
                        small: 15,
                        medium: 17,
                        large: 19,
                      ),
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.3,
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.05),

                  // Login Card with Glass Morphism
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 40,
                          offset: const Offset(0, 20),
                          spreadRadius: -5,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        responsive.responsiveValue(
                          small: 28,
                          medium: 36,
                          large: 44,
                        ),
                      ),
                      child: Form(
                        key: controller.loginFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Username Field
                            _buildInputLabel('Username', responsive),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                  width: 1.5,
                                ),
                              ),
                              child: CustomTextFormField(
                                textController: controller.usernameController,
                                validator:
                                    (value) =>
                                        value!.isEmpty
                                            ? 'Please enter your username'
                                            : null,
                                prefixIcon: Icons.person_outline_rounded,
                                hintText: 'Enter your username',
                                labelText: '',
                              ),
                            ),

                            SizedBox(
                              height: responsive.responsiveValue(
                                small: 24,
                                medium: 28,
                                large: 32,
                              ),
                            ),

                            // Password Field
                            _buildInputLabel('Password', responsive),
                            const SizedBox(height: 10),
                            Obx(
                              () => Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: CustomTextFormField(
                                  textController: controller.passwordController,
                                  validator:
                                      (value) =>
                                          value!.isEmpty
                                              ? 'Please enter your password'
                                              : null,
                                  obscureText: controller.passwordVisible.value,
                                  prefixIcon: Icons.lock_outline_rounded,
                                  hintText: 'Enter your password',
                                  labelText: '',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      controller.passwordVisible.value
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: Colors.grey.shade600,
                                    ),
                                    onPressed: controller.togglePassword,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(
                              height: responsive.responsiveValue(
                                small: 16,
                                medium: 18,
                                large: 20,
                              ),
                            ),

                            SizedBox(
                              height: responsive.responsiveValue(
                                small: 32,
                                medium: 36,
                                large: 40,
                              ),
                            ),

                            // Login Button
                            Obx(
                              () => Container(
                                width: double.infinity,
                                height: responsive.responsiveValue(
                                  small: 56,
                                  medium: 60,
                                  large: 64,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primary.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed:
                                      controller.isLoading.value
                                          ? null
                                          : controller.login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child:
                                      controller.isLoading.value
                                          ? SizedBox(
                                            height: 26,
                                            width: 26,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 3,
                                            ),
                                          )
                                          : Text(
                                            'Login',
                                            style: TextStyle(
                                              fontSize: responsive
                                                  .responsiveValue(
                                                    small: 17,
                                                    medium: 18,
                                                    large: 19,
                                                  ),
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                ),
                              ),
                            ),

                            SizedBox(
                              height: responsive.responsiveValue(
                                small: 24,
                                medium: 28,
                                large: 32,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.04),

                  // Footer
                  Text(
                    '© 2026 | 17000ft Foundation',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: responsive.responsiveValue(
                        small: 12,
                        medium: 13,
                        large: 14,
                      ),
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label, Responsive responsive) {
    return Text(
      label,
      style: TextStyle(
        fontSize: responsive.responsiveValue(small: 15, medium: 16, large: 17),
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade800,
        letterSpacing: 0.3,
      ),
    );
  }
}
