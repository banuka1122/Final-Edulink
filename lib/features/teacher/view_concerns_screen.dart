import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/concern_provider.dart';
import '../../models/concern_model.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// VIEW CONCERNS SCREEN
// Teacher views all anonymous concerns submitted by parents.
// Teacher can mark concerns as reviewed or resolved and
// add a public note visible to all parents.
//
// VIVA POINT: "The teacher sees concerns with no parent
// identity attached. The system shows only the content,
// category, and submission time — complete anonymity."
// ============================================================

class ViewConcernsScreen extends StatelessWidget {
  const ViewConcernsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Anonymous Concerns'),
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
      body: StreamBuilder<List<ConcernModel>>(
        stream: context.read<ConcernProvider>().getAllConcerns(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(
                message: 'Loading concerns...');
          }

          final concerns = snapshot.data ?? [];

          if (concerns.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.shield_outlined,
              title: AppConstants.emptyConcerns,
              description: AppConstants.emptyConcernsDesc,
            );
          }

          // Group by status for better teacher overview
          final pending =
              concerns.where((c) => c.isPending).toList();
          final reviewed =
              concerns.where((c) => c.isReviewed).toList();
          final resolved =
              concerns.where((c) => c.isResolved).toList();

          return CustomScrollView(
            slivers: [
              // Summary stats banner
              SliverToBoxAdapter(
                child: _buildStatsBanner(
                  total: concerns.length,
                  pending: pending.length,
                  resolved: resolved.length,
                ),
              ),

              // Pending section
              if (pending.isNotEmpty) ...[
                _buildSectionHeader('Pending Review', AppTheme.error),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppTheme.spaceMD),
                        child: _buildConcernCard(
                            context, pending[index]),
                      ),
                      childCount: pending.length,
                    ),
                  ),
                ),
              ],

              // Reviewed section
              if (reviewed.isNotEmpty) ...[
                _buildSectionHeader(
                    'Under Review', AppTheme.warning),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppTheme.spaceMD),
                        child: _buildConcernCard(
                            context, reviewed[index]),
                      ),
                      childCount: reviewed.length,
                    ),
                  ),
                ),
              ],

              // Resolved section
              if (resolved.isNotEmpty) ...[
                _buildSectionHeader('Resolved', AppTheme.success),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceMD,
                    0,
                    AppTheme.spaceMD,
                    AppTheme.spaceXL,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppTheme.spaceMD),
                        child: _buildConcernCard(
                            context, resolved[index]),
                      ),
                      childCount: resolved.length,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // ----------------------------------------------------------
  // STATS BANNER
  // Quick overview at the top for the teacher
  // ----------------------------------------------------------
  Widget _buildStatsBanner({
    required int total,
    required int pending,
    required int resolved,
  }) {
    return Container(
      margin: const EdgeInsets.all(AppTheme.spaceMD),
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Row(
        children: [
          _buildStatItem(
            label: 'Total',
            value: '$total',
            color: Colors.white,
          ),
          _buildStatDivider(),
          _buildStatItem(
            label: 'Pending',
            value: '$pending',
            color: Colors.white,
          ),
          _buildStatDivider(),
          _buildStatItem(
            label: 'Resolved',
            value: '$resolved',
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: color.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withOpacity(0.3),
    );
  }

  // Section header sliver
  SliverToBoxAdapter _buildSectionHeader(
      String title, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spaceMD,
          AppTheme.spaceSM,
          AppTheme.spaceMD,
          AppTheme.spaceSM,
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // CONCERN CARD
  // Shows category, content, date, status, teacher note.
  // Tapping opens the action bottom sheet for status update.
  // ----------------------------------------------------------
  Widget _buildConcernCard(
      BuildContext context, ConcernModel concern) {
    final Color statusColor = switch (concern.status) {
      'reviewed' => AppTheme.warning,
      'resolved' => AppTheme.success,
      _ => AppTheme.error,
    };

    final Color catColor = switch (concern.category) {
      'academic' => AppTheme.primary,
      'behaviour' => AppTheme.warning,
      'facility' => AppTheme.success,
      _ => AppTheme.textSecondary,
    };

    return GestureDetector(
      onTap: () => _showActionSheet(context, concern),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: AppTheme.border),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card header
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              child: Row(
                children: [
                  // Anonymous badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person_off_outlined,
                          size: 12,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Anonymous',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),

                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: catColor.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Text(
                      concern.category[0].toUpperCase() +
                          concern.category.substring(1),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: catColor,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Text(
                      concern.status[0].toUpperCase() +
                          concern.status.substring(1),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Concern content
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD),
              child: Text(
                concern.content,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            // Teacher note (if any)
            if (concern.teacherNote.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMD),
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusSM),
                  border: Border.all(
                      color: AppTheme.success.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.school_outlined,
                      size: 14,
                      color: AppTheme.success,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        concern.teacherNote,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppTheme.success,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
            ],

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMD,
                vertical: AppTheme.spaceSM,
              ),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppTheme.radiusLG),
                  bottomRight: Radius.circular(AppTheme.radiusLG),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 12, color: AppTheme.textHint),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(concern.submittedAt),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppTheme.textHint,
                    ),
                  ),
                  const Spacer(),
                  if (concern.isPending)
                    const Text(
                      'Tap to update status',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // ACTION BOTTOM SHEET
  // Teacher updates concern status and adds a note.
  // ----------------------------------------------------------
  void _showActionSheet(
      BuildContext context, ConcernModel concern) {
    final noteController =
        TextEditingController(text: concern.teacherNote);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppTheme.radiusXL),
              topRight: Radius.circular(AppTheme.radiusXL),
            ),
          ),
          padding: const EdgeInsets.all(AppTheme.spaceLG),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              const Text(
                'Update Concern Status',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // Teacher note field
              const Text(
                'Add a note (optional)',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: noteController,
                maxLines: 3,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Write a response or note...',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppTheme.textHint,
                  ),
                  filled: true,
                  fillColor: AppTheme.surfaceVariant,
                  contentPadding:
                      const EdgeInsets.all(AppTheme.spaceMD),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    borderSide: const BorderSide(
                        color: AppTheme.border, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    borderSide: const BorderSide(
                        color: AppTheme.border, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                    borderSide: const BorderSide(
                        color: AppTheme.borderFocus, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // Status buttons row
              Row(
                children: [
                  // Mark as Reviewed
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await context
                            .read<ConcernProvider>()
                            .updateStatus(
                              concernId: concern.id,
                              status: 'reviewed',
                              teacherNote: noteController.text.trim(),
                            );
                        if (context.mounted) {
                          Navigator.pop(context);
                          AppSnackbar.show(
                              context, 'Marked as reviewed');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.warningLight,
                        foregroundColor: AppTheme.warning,
                        elevation: 0,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppTheme.radiusMD),
                        ),
                      ),
                      child: const Text(
                        'Reviewed',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),

                  // Mark as Resolved
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await context
                            .read<ConcernProvider>()
                            .updateStatus(
                              concernId: concern.id,
                              status: 'resolved',
                              teacherNote: noteController.text.trim(),
                            );
                        if (context.mounted) {
                          Navigator.pop(context);
                          AppSnackbar.show(
                              context, 'Marked as resolved');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppTheme.radiusMD),
                        ),
                      ),
                      child: const Text(
                        'Resolved',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSM),

              // Cancel button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}