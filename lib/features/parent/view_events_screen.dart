import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../models/event_model.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// VIEW EVENTS SCREEN
// Shows all upcoming school events to parents.
// Parents can confirm or cancel attendance inline.
// showAsTab: true = embedded in parent dashboard Events tab
// showAsTab: false = pushed as standalone screen
//
// Events are ordered by date (soonest first) from Firestore.
// Each card shows type badge, title, date, time, location,
// attendance count, and confirm/cancel button.
// ============================================================

class ViewEventsScreen extends StatelessWidget {
  final bool showAsTab;

  const ViewEventsScreen({super.key, this.showAsTab = false});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Events'),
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
      body: StreamBuilder<List<EventModel>>(
        stream: context.read<EventProvider>().getAllEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading events...');
          }

          final events = snapshot.data ?? [];

          if (events.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.event_outlined,
              title: AppConstants.emptyEvents,
              description: AppConstants.emptyEventsDesc,
            );
          }

          // Separate upcoming and past events
          final now = DateTime.now();
          final upcoming =
              events.where((e) => e.eventDate.isAfter(now)).toList();
          final past =
              events.where((e) => e.eventDate.isBefore(now)).toList();

          return CustomScrollView(
            slivers: [
              // Upcoming events section
              if (upcoming.isNotEmpty) ...[
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.spaceMD,
                    AppTheme.spaceMD,
                    AppTheme.spaceMD,
                    AppTheme.spaceSM,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Upcoming Events',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppTheme.spaceMD),
                        child: _buildEventCard(
                          context: context,
                          event: upcoming[index],
                          parentId: user?.uid ?? '',
                          isPast: false,
                        ),
                      ),
                      childCount: upcoming.length,
                    ),
                  ),
                ),
              ],

              // Past events section
              if (past.isNotEmpty) ...[
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.spaceMD,
                    AppTheme.spaceSM,
                    AppTheme.spaceMD,
                    AppTheme.spaceSM,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Past Events',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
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
                        child: _buildEventCard(
                          context: context,
                          event: past[index],
                          parentId: user?.uid ?? '',
                          isPast: true,
                        ),
                      ),
                      childCount: past.length,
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
  // EVENT CARD
  // Full card with image-style date block, type badge,
  // title, description, time, location, attendance button.
  // ----------------------------------------------------------
  Widget _buildEventCard({
    required BuildContext context,
    required EventModel event,
    required String parentId,
    required bool isPast,
  }) {
    final bool confirmed = event.isConfirmedBy(parentId);
    final Color typeColor = _getTypeColor(event.eventType);
    final Color typeBg = typeColor.withOpacity(0.1);
    final IconData typeIcon = _getTypeIcon(event.eventType);

    return Opacity(
      opacity: isPast ? 0.6 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(
            color: confirmed && !isPast
                ? AppTheme.success.withOpacity(0.4)
                : AppTheme.border,
            width: confirmed && !isPast ? 1.5 : 1,
          ),
          boxShadow: isPast ? null : AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------------------------------
            // CARD HEADER — date block + type + title
            // ------------------------------------------------
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date block
                  Container(
                    width: 52,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isPast
                          ? AppTheme.surfaceVariant
                          : AppTheme.primaryLight,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMD),
                      border: Border.all(
                        color: isPast
                            ? AppTheme.border
                            : AppTheme.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _monthShort(event.eventDate.month),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isPast
                                ? AppTheme.textSecondary
                                : AppTheme.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          '${event.eventDate.day}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: isPast
                                ? AppTheme.textSecondary
                                : AppTheme.primary,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),

                  // Title + type badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: typeBg,
                            borderRadius: BorderRadius.circular(
                                AppTheme.radiusFull),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(typeIcon,
                                  size: 11, color: typeColor),
                              const SizedBox(width: 4),
                              Text(
                                event.eventType.toUpperCase(),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: typeColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Title
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Teacher
                        Text(
                          'By ${event.teacherName}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ------------------------------------------------
            // DESCRIPTION
            // ------------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD),
              child: Text(
                event.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // ------------------------------------------------
            // TIME + LOCATION ROW
            // ------------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD),
              child: Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 13, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(event.eventDate),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  const Icon(Icons.location_on_outlined,
                      size: 13, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // ------------------------------------------------
            // FOOTER — attendance count + confirm button
            // ------------------------------------------------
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
                  // Attendance count
                  const Icon(Icons.people_outline_rounded,
                      size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '${event.confirmedParents.length} confirmed',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),

                  // Confirm / Cancel attendance button
                  if (!isPast && parentId.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        if (confirmed) {
                          context
                              .read<EventProvider>()
                              .cancelAttendance(
                                eventId: event.id,
                                parentId: parentId,
                              );
                        } else {
                          context
                              .read<EventProvider>()
                              .confirmAttendance(
                                eventId: event.id,
                                parentId: parentId,
                              );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: confirmed
                              ? AppTheme.successLight
                              : AppTheme.primary,
                          borderRadius: BorderRadius.circular(
                              AppTheme.radiusFull),
                          border: confirmed
                              ? Border.all(
                                  color: AppTheme.success
                                      .withOpacity(0.4))
                              : null,
                        ),
                        child: Text(
                          confirmed
                              ? 'Confirmed'
                              : 'Confirm Attendance',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: confirmed
                                ? AppTheme.success
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),

                  // Past event label
                  if (isPast)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(
                            AppTheme.radiusFull),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Text(
                        'Ended',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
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

  Color _getTypeColor(String type) {
    return switch (type) {
      'meeting' => AppTheme.primary,
      'exam' => AppTheme.error,
      'holiday' => AppTheme.success,
      _ => AppTheme.warning,
    };
  }

  IconData _getTypeIcon(String type) {
    return switch (type) {
      'meeting' => Icons.groups_rounded,
      'exam' => Icons.edit_document,
      'holiday' => Icons.celebration_rounded,
      _ => Icons.directions_run_rounded,
    };
  }

  String _monthShort(int m) =>
      ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
       'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][m - 1];

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}