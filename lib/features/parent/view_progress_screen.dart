import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_provider.dart';
import '../../models/progress_model.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// VIEW PROGRESS SCREEN
// Parent views all progress reports posted by teachers.
// showAsTab: true = embedded inside parent dashboard Grades tab
// showAsTab: false = pushed as standalone screen
//
// Each report card shows subject, grade with color coding,
// term badge, teacher name, and comment.
// ============================================================

class ViewProgressScreen extends StatelessWidget {
  final bool showAsTab;

  const ViewProgressScreen({super.key, this.showAsTab = false});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Student Progress'),
        backgroundColor: AppTheme.surface,
        automaticallyImplyLeading: !showAsTab,
        leading: showAsTab
            ? null
            : IconButton(
                icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18),
                onPressed: () => Navigator.pop(context),
              ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: user == null
          ? const LoadingWidget()
          : StreamBuilder<List<ProgressModel>>(
              stream: context
                  .read<ProgressProvider>()
                  .getReportsForParent(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(
                      message: 'Loading progress reports...');
                }

                final reports = snapshot.data ?? [];

                if (reports.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.bar_chart_rounded,
                    title: AppConstants.emptyProgress,
                    description: AppConstants.emptyProgressDesc,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  itemCount: reports.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppTheme.spaceMD),
                  itemBuilder: (context, index) {
                    return _buildReportCard(reports[index]);
                  },
                );
              },
            ),
    );
  }

  // ----------------------------------------------------------
  // PROGRESS REPORT CARD
  // Shows subject, grade badge, term, teacher, comment.
  // Grade color: A=green, B=blue, C=amber, D/F=red
  // ----------------------------------------------------------
  Widget _buildReportCard(ProgressModel report) {
    final Color gradeColor = _getGradeColor(report.grade);
    final Color gradeBg = gradeColor.withValues(alpha: 0.1);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --------------------------------------------------
          // CARD HEADER — subject + grade badge
          // --------------------------------------------------
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusLG),
                topRight: Radius.circular(AppTheme.radiusLG),
              ),
            ),
            child: Row(
              children: [
                // Subject icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: gradeColor.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Icon(
                    _getSubjectIcon(report.subject),
                    size: 22,
                    color: gradeColor,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),

                // Subject + teacher
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.subject,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        report.teacherName,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Grade badge
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: gradeBg,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    border: Border.all(
                      color: gradeColor.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      report.grade,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: gradeColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --------------------------------------------------
          // CARD BODY — term, student name, comment
          // --------------------------------------------------
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Term + student name row
                Row(
                  children: [
                    _buildChip(
                      label: report.term,
                      color: AppTheme.primary,
                      bgColor: AppTheme.primaryLight,
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    _buildChip(
                      label: report.studentName,
                      color: AppTheme.textSecondary,
                      bgColor: AppTheme.surfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Divider
                const Divider(color: AppTheme.border, height: 1),
                const SizedBox(height: AppTheme.spaceMD),

                // Teacher comment label
                const Text(
                  'Teacher\'s Comment',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 6),

                // Comment text
                Text(
                  report.comment,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceMD),

                // Posted date
                Text(
                  'Posted ${_formatDate(report.createdAt)}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppTheme.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    if (grade.startsWith('A')) return AppTheme.success;
    if (grade.startsWith('B')) return AppTheme.info;
    if (grade.startsWith('C')) return AppTheme.warning;
    return AppTheme.error;
  }

  IconData _getSubjectIcon(String subject) {
    return switch (subject.toLowerCase()) {
      'mathematics' => Icons.calculate_outlined,
      'science' => Icons.science_outlined,
      'english' => Icons.menu_book_outlined,
      'sinhala' => Icons.translate_outlined,
      'history' => Icons.history_edu_outlined,
      'geography' => Icons.public_outlined,
      'art' => Icons.palette_outlined,
      'physical education' => Icons.sports_soccer_outlined,
      'ict' => Icons.computer_outlined,
      _ => Icons.school_outlined,
    };
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}