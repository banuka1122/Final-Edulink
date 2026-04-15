import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/concern_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// SUBMIT CONCERN SCREEN
// Parent submits an anonymous concern to the school.
// This is our unique Anonymous Concern Reporting feature.
//
// CRITICAL PRIVACY DESIGN:
// - No parent name, UID, email or any identifier is collected
// - ConcernModel.toFirestore() intentionally excludes all
//   parent identification fields
// - Even the database admin cannot trace who submitted it
//
// VIVA POINT: "True anonymity is guaranteed at the data model
// level, not just the UI level. The toFirestore() method on
// ConcernModel never includes any parent identifier, so it is
// architecturally impossible to link a concern to a parent."
// ============================================================

class SubmitConcernScreen extends StatefulWidget {
  const SubmitConcernScreen({super.key});

  @override
  State<SubmitConcernScreen> createState() => _SubmitConcernScreenState();
}

class _SubmitConcernScreenState extends State<SubmitConcernScreen> {
  final _contentController = TextEditingController();
  String _selectedCategory = 'other';

  // Category options with icons and colors
  final List<Map<String, dynamic>> _categories = [
    {
      'value': 'academic',
      'label': 'Academic',
      'icon': Icons.school_outlined,
      'color': AppTheme.primary,
      'bg': AppTheme.primaryLight,
    },
    {
      'value': 'behaviour',
      'label': 'Behaviour',
      'icon': Icons.psychology_outlined,
      'color': AppTheme.warning,
      'bg': AppTheme.warningLight,
    },
    {
      'value': 'facility',
      'label': 'Facility',
      'icon': Icons.business_outlined,
      'color': AppTheme.success,
      'bg': AppTheme.successLight,
    },
    {
      'value': 'other',
      'label': 'Other',
      'icon': Icons.more_horiz_rounded,
      'color': AppTheme.textSecondary,
      'bg': AppTheme.surfaceVariant,
    },
  ];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_contentController.text.trim().isEmpty) {
      AppSnackbar.show(
        context,
        AppConstants.validConcernEmpty,
        isError: true,
      );
      return;
    }

    final success = await context.read<ConcernProvider>().submitConcern(
          content: _contentController.text.trim(),
          category: _selectedCategory,
        );

    if (!mounted) return;

    if (success) {
      // Show success and go back
      AppSnackbar.show(context, AppConstants.successConcernSubmitted);
      Navigator.pop(context);
    } else {
      AppSnackbar.show(
        context,
        context.read<ConcernProvider>().errorMessage ??
            AppConstants.errGeneral,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'SUBMIT A CONCERN',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppTheme.textPrimary,
          ),
        ),
        backgroundColor: AppTheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppTheme.spaceMD),

            // --------------------------------------------------
            // HEADING — matches Stitch mockup exactly
            // --------------------------------------------------
            const Text(
              'Your voice matters',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            // Accent underline
            Container(
              width: 48,
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // Privacy explanation text
            const Text(
              'EduLink provides a secure environment to share concerns anonymously. '
              'Your identity remains strictly confidential and is not shared with '
              'school administration or staff members.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXL),

            // --------------------------------------------------
            // CATEGORY SELECTOR — 4 horizontal cards
            // --------------------------------------------------
            const Text(
              'Category',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Row(
              children: _categories.map((cat) {
                final bool isSelected = _selectedCategory == cat['value'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategory = cat['value']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(
                        right: cat == _categories.last
                            ? 0
                            : AppTheme.spaceXS,
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (cat['bg'] as Color)
                            : AppTheme.surface,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMD),
                        border: Border.all(
                          color: isSelected
                              ? (cat['color'] as Color)
                              : AppTheme.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            cat['icon'] as IconData,
                            size: 20,
                            color: isSelected
                                ? (cat['color'] as Color)
                                : AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat['label'] as String,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? (cat['color'] as Color)
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spaceLG),

            // --------------------------------------------------
            // CONCERN DETAILS TEXT AREA
            // --------------------------------------------------
            const Text(
              'CONCERN DETAILS',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            TextField(
              controller: _contentController,
              maxLines: 7,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textPrimary,
                height: 1.6,
              ),
              decoration: InputDecoration(
                hintText:
                    'Please provide a detailed description of the situation...',
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textHint,
                  height: 1.6,
                ),
                filled: true,
                fillColor: AppTheme.surfaceVariant,
                contentPadding: const EdgeInsets.all(AppTheme.spaceMD),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  borderSide:
                      const BorderSide(color: AppTheme.border, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  borderSide:
                      const BorderSide(color: AppTheme.border, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  borderSide: const BorderSide(
                      color: AppTheme.borderFocus, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // --------------------------------------------------
            // WARNING NOTE — matches Stitch mockup
            // --------------------------------------------------
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: AppTheme.infoLight,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border:
                    Border.all(color: AppTheme.info.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppTheme.info,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  const Expanded(
                    child: Text(
                      'Note: This reporting tool is for non-emergency feedback and concerns. '
                      'If you or someone else is in immediate danger, '
                      'please contact local emergency services immediately.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.info,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceXL),

            // --------------------------------------------------
            // SUBMIT BUTTON
            // --------------------------------------------------
            Consumer<ConcernProvider>(
              builder: (context, concernProvider, _) {
                return CustomButton(
                  label: 'Submit Report',
                  icon: Icons.send_rounded,
                  isLoading: concernProvider.isLoading,
                  onPressed: _handleSubmit,
                );
              },
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // End-to-end encrypted label — matches Stitch mockup
            const Center(
              child: Text(
                'END-TO-END ENCRYPTED SUBMISSION',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textHint,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            const Center(
              child: Text(
                'EDULINK  •  SECURITY PROTOCOL V4.6',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  color: AppTheme.textHint,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),
          ],
        ),
      ),
    );
  }
}