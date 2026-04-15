import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// REGISTER SCREEN
// Clean registration form matching the Stitch mockup.
// Role selection with Teacher / Parent toggle cards.
// Full form validation before submitting to Firebase.
// ============================================================

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Selected role — default to parent
  String _selectedRole = AppConstants.roleParent;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Handle register button press
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    // Check passwords match
    if (_passwordController.text != _confirmPasswordController.text) {
      AppSnackbar.show(
        context,
        AppConstants.validPasswordMatch,
        isError: true,
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();

    final bool success = await authProvider.register(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      role: _selectedRole,
    );

    if (!mounted) return;

    if (success) {
      // Navigate to correct dashboard based on role
      if (authProvider.isTeacher) {
        Navigator.pushReplacementNamed(
            context, AppConstants.routeTeacherDashboard);
      } else {
        Navigator.pushReplacementNamed(
            context, AppConstants.routeParentDashboard);
      }
    } else {
      AppSnackbar.show(
        context,
        authProvider.errorMessage ?? AppConstants.errGeneral,
        isError: true,
      );
      authProvider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: AppTheme.textPrimary,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.surface,
                    padding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusSM),
                      side: const BorderSide(color: AppTheme.border),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceLG),

                // Page heading
                const Text(
                  'Join EduLink',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXS),
                const Text(
                  'Create your account to start connecting.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXL),

                // Full name field
                CustomTextField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppConstants.validName;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Email field
                CustomTextField(
                  label: 'Email Address',
                  hint: 'name@company.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppConstants.validRequired;
                    }
                    if (!value.contains('@')) {
                      return AppConstants.validEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Phone field
                CustomTextField(
                  label: 'Phone Number',
                  hint: '+94 77 000 0000',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppConstants.validPhone;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Password field
                CustomTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  controller: _passwordController,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppConstants.validRequired;
                    }
                    if (value.length < 6) {
                      return AppConstants.validPasswordMin;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Confirm password field
                CustomTextField(
                  label: 'Confirm Password',
                  hint: 'Repeat your password',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppConstants.validRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spaceXL),

                // Role selection heading
                const Text(
                  'Are you a teacher or a parent?',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),

                // Role selection cards — Teacher / Parent
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleCard(
                        role: AppConstants.roleTeacher,
                        label: 'Teacher',
                        icon: Icons.school_rounded,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: _buildRoleCard(
                        role: AppConstants.roleParent,
                        label: 'Parent',
                        icon: Icons.people_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXL),

                // Create account button
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return CustomButton(
                      label: 'Create Account',
                      isLoading: authProvider.isLoading,
                      onPressed: _handleRegister,
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Login link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Terms text
                const Text(
                  'By registering, you agree to EduLink\'s Terms of Service and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppTheme.textHint,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceLG),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // ROLE SELECTION CARD
  // Tappable card for Teacher or Parent role selection.
  // Highlights with indigo border when selected.
  // ----------------------------------------------------------
  Widget _buildRoleCard({
    required String role,
    required String label,
    required IconData icon,
  }) {
    final bool isSelected = _selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: AppTheme.spaceMD,
          horizontal: AppTheme.spaceSM,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight : AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color:
                  isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(height: AppTheme.spaceXS),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}