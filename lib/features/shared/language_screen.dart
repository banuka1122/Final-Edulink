import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/strings/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// LANGUAGE SCREEN
// User selects English or Sinhala.
// Selection instantly rebuilds the entire app via
// LanguageProvider → MaterialApp Consumer.
// ============================================================

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(s.selectLanguage),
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
      body: Consumer<LanguageProvider>(
        builder: (context, langProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppTheme.spaceMD),

                Text(
                  s.language,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSM),

                // English option
                _buildLanguageOption(
                  context: context,
                  languageCode: 'en',
                  label: 'English',
                  nativeLabel: 'English',
                  flag: 'EN',
                  isSelected: langProvider.isEnglish,
                  onTap: () async {
                    await langProvider.setLanguage('en');
                    if (context.mounted) {
                      AppSnackbar.show(
                          context, 'Language changed to English');
                    }
                  },
                ),
                const SizedBox(height: AppTheme.spaceSM),

                // Sinhala option
                _buildLanguageOption(
                  context: context,
                  languageCode: 'si',
                  label: 'Sinhala',
                  nativeLabel: 'සිංහල',
                  flag: 'SI',
                  isSelected: langProvider.isSinhala,
                  onTap: () async {
                    await langProvider.setLanguage('si');
                    if (context.mounted) {
                      AppSnackbar.show(
                          context, 'භාෂාව සිංහලට වෙනස් කළා');
                    }
                  },
                ),
                const SizedBox(height: AppTheme.spaceXL),

                // Info note
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 18,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: AppTheme.spaceSM),
                      Expanded(
                        child: Text(
                          'Changing the language updates all app text immediately. '
                          'Your preference is saved automatically.',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: AppTheme.primary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String languageCode,
    required String label,
    required String nativeLabel,
    required String flag,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight : AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Flag badge
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.surfaceVariant,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Center(
                child: Text(
                  flag,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? Colors.white
                        : AppTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),

            // Labels
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    nativeLabel,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.7)
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Checkmark
            if (isSelected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              )
            else
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppTheme.border, width: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}