import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// LOGIN SCREEN
// Clean design matching the Stitch mockup exactly.
// Email + password login with form validation.
// Navigates to correct dashboard based on user role.
// ============================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Handle login button press
  Future<void> _handleLogin() async {
    // Validate form fields first
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final bool success = await authProvider.login(
      email: _emailController.text,
      password: _passwordController.text,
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
      // Show error from provider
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
          child: Column(
            children: [
              // Top section with logo
              _buildHeader(),

              // Login form card
              _buildLoginCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // HEADER — Logo + App name (matches Stitch mockup)
  // ----------------------------------------------------------
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spaceLG,
        AppTheme.spaceXXL,
        AppTheme.spaceLG,
        AppTheme.spaceLG,
      ),
      child: Column(
        children: [
          // Logo
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // App name
          const Text(
            AppConstants.appName,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // LOGIN CARD — Form with email, password, login button
  // ----------------------------------------------------------
  Widget _buildLoginCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Heading
            const Text(
              'Welcome back',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            const Text(
              'Please enter your details to sign in',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXL),

            // Email field
            CustomTextField(
              label: 'Email',
              hint: 'name@school.edu',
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

            // Password field with forgot password link
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Password',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Forgot password — can be added later
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleLogin(),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textHint,
                ),
                filled: true,
                fillColor: AppTheme.surfaceVariant,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  borderSide:
                      const BorderSide(color: AppTheme.border, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  borderSide:
                      const BorderSide(color: AppTheme.border, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  borderSide: const BorderSide(
                      color: AppTheme.borderFocus, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  borderSide:
                      const BorderSide(color: AppTheme.error, width: 1),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  borderSide:
                      const BorderSide(color: AppTheme.error, width: 1.5),
                ),
                suffixIcon: const Icon(
                  Icons.visibility_outlined,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ),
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
            const SizedBox(height: AppTheme.spaceXL),

            // Sign in button
            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return CustomButton(
                  label: 'Sign in',
                  isLoading: authProvider.isLoading,
                  onPressed: _handleLogin,
                );
              },
            ),
            const SizedBox(height: AppTheme.spaceLG),

            // Divider with text
            Row(
              children: [
                const Expanded(
                    child: Divider(color: AppTheme.border, thickness: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD),
                  child: Text(
                    'OR CONTINUE WITH',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary.withOpacity(0.7),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const Expanded(
                    child: Divider(color: AppTheme.border, thickness: 1)),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLG),

            // Register link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                        context, AppConstants.routeRegister);
                  },
                  child: const Text(
                    'Create account',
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
            const SizedBox(height: AppTheme.spaceSM),
          ],
        ),
      ),
    );
  }
}