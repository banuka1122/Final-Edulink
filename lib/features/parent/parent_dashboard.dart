import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/strings/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/event_provider.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../models/message_model.dart';
import '../../models/event_model.dart';
import '../parent/view_messages_screen.dart';
import '../parent/view_progress_screen.dart';
import '../parent/view_events_screen.dart';
import '../parent/submit_concern_screen.dart';
import '../shared/language_screen.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const _HomeTab(),
      const _MessagesTab(),
      const _GradesTab(),
      const _EventsTab(),
      const _ProfileTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(context, user?.uid ?? ''),
    );
  }

  Widget _buildBottomNav(BuildContext context, String parentId) {
    final s = AppStrings.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: const Border(
            top: BorderSide(color: AppTheme.border, width: 1)),
        boxShadow: AppTheme.softShadow,
      ),
      child: SafeArea(
        child: StreamBuilder<int>(
          stream:
              context.read<MessageProvider>().getUnreadCount(parentId),
          builder: (context, snapshot) {
            final unreadCount = snapshot.data ?? 0;
            return BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) =>
                  setState(() => _currentIndex = index),
              backgroundColor: AppTheme.surface,
              selectedItemColor: AppTheme.primary,
              unselectedItemColor: AppTheme.textSecondary,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              selectedLabelStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w400),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  activeIcon: const Icon(Icons.home_rounded),
                  label: s.navHome,
                ),
                BottomNavigationBarItem(
                  icon: unreadCount > 0
                      ? Badge(
                          label: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                color: Colors.white),
                          ),
                          child: const Icon(
                              Icons.chat_bubble_outline_rounded),
                        )
                      : const Icon(
                          Icons.chat_bubble_outline_rounded),
                  activeIcon:
                      const Icon(Icons.chat_bubble_rounded),
                  label: s.navMessages,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.school_outlined),
                  activeIcon: const Icon(Icons.school_rounded),
                  label: s.navGrades,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.event_outlined),
                  activeIcon: const Icon(Icons.event_rounded),
                  label: s.navEvents,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline_rounded),
                  activeIcon:
                      const Icon(Icons.person_rounded),
                  label: s.navProfile,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// HOME TAB
// ============================================================
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final s = AppStrings.of(context);
    final now = DateTime.now();
    final dateStr =
        '${_weekday(now.weekday)}, ${_month(now.month)} ${now.day}';

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: AppTheme.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.school_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(AppConstants.appName,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  )),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined,
                  color: AppTheme.textPrimary, size: 22),
              onPressed: () {},
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppTheme.border),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(dateStr,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  )),
              const SizedBox(height: 4),
              Text(
                'Hello, ${user?.name.split(' ').first ?? 'Parent'}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // Latest Updates
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.latestUpdates,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      )),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const ViewMessagesScreen())),
                    child: Text(s.seeAll,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppTheme.primary,
                        )),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSM),

              if (user != null)
                StreamBuilder<List<MessageModel>>(
                  stream: context
                      .read<MessageProvider>()
                      .getMessagesForParent(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(AppTheme.spaceMD),
                        child: LoadingWidget.inline(),
                      );
                    }
                    final messages = snapshot.data ?? [];
                    if (messages.isEmpty) {
                      return _buildEmptyCard(
                          'No updates from teachers yet');
                    }
                    final recent = messages.take(3).toList();
                    return Column(
                      children: recent
                          .map((msg) => _buildUpdateCard(
                              context: context, msg: msg))
                          .toList(),
                    );
                  },
                ),
              const SizedBox(height: AppTheme.spaceLG),

              // School Notices
              Text(s.schoolNotices,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  )),
              const SizedBox(height: AppTheme.spaceSM),

              StreamBuilder<List<EventModel>>(
                stream:
                    context.read<EventProvider>().getAllEvents(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(AppTheme.spaceMD),
                      child: LoadingWidget.inline(),
                    );
                  }
                  final events = snapshot.data ?? [];
                  if (events.isEmpty) {
                    return _buildEmptyCard(
                        'No upcoming school notices');
                  }
                  final upcoming = events.take(2).toList();
                  return Column(
                    children: upcoming
                        .map((event) => _buildNoticeCard(
                              context: context,
                              event: event,
                              parentId: user?.uid ?? '',
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // Quick Access
              Text(s.quickAccess,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  )),
              const SizedBox(height: AppTheme.spaceSM),
              Row(
                children: [
                  Expanded(
                    child: _buildQuickCard(
                      context: context,
                      icon: Icons.bar_chart_rounded,
                      label: s.studentProgress,
                      color: AppTheme.success,
                      bgColor: AppTheme.successLight,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ViewProgressScreen())),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  Expanded(
                    child: _buildQuickCard(
                      context: context,
                      icon: Icons.shield_outlined,
                      label: s.submitConcern,
                      color: AppTheme.info,
                      bgColor: AppTheme.infoLight,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const SubmitConcernScreen())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXXL),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateCard(
      {required BuildContext context, required MessageModel msg}) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(
              builder: (_) => const ViewMessagesScreen())),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: msg.isRead ? AppTheme.border : AppTheme.primary,
            width: msg.isRead ? 1 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: msg.isRead
                    ? AppTheme.border
                    : _getNotifColor(msg.notificationType),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(msg.senderName,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: msg.isRead
                                ? FontWeight.w400
                                : FontWeight.w600,
                            color: AppTheme.textPrimary,
                          )),
                      const Spacer(),
                      NotificationBadge(
                          type: msg.notificationType),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(msg.subject,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getNotifColor(String type) {
    return switch (type) {
      'urgent' => AppTheme.error,
      'reminder' => AppTheme.warning,
      _ => AppTheme.primary,
    };
  }

  Widget _buildNoticeCard({
    required BuildContext context,
    required EventModel event,
    required String parentId,
  }) {
    final bool confirmed = event.isConfirmedBy(parentId);
    final Color typeColor = switch (event.eventType) {
      'meeting' => AppTheme.primary,
      'exam' => AppTheme.error,
      'holiday' => AppTheme.success,
      _ => AppTheme.warning,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(event.eventType.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: typeColor,
                      letterSpacing: 0.5,
                    )),
              ),
              const Spacer(),
              Text(
                '${event.eventDate.day}/${event.eventDate.month}',
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(event.title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              )),
          const SizedBox(height: 4),
          Text(event.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.4,
              )),
          const SizedBox(height: AppTheme.spaceSM),
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 13, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${_formatTime(event.eventDate)}  •  ${event.location}',
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppTheme.textSecondary),
              ),
              const Spacer(),
              GestureDetector(
                onTap: confirmed
                    ? null
                    : () => context
                        .read<EventProvider>()
                        .confirmAttendance(
                          eventId: event.id,
                          parentId: parentId,
                        ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: confirmed
                        ? AppTheme.successLight
                        : AppTheme.primary,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    confirmed ? 'Confirmed' : 'Confirm',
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: AppTheme.spaceSM),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  )),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 12, color: AppTheme.textHint),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppTheme.textSecondary,
          )),
    );
  }

  String _weekday(int d) =>
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d - 1];
  String _month(int m) => [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m - 1];
  String _formatTime(DateTime dt) =>
      '${dt.hour}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour < 12 ? 'AM' : 'PM'}';
}

// ============================================================
// MESSAGES TAB
// ============================================================
class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context) {
    return const ViewMessagesScreen(showAsTab: true);
  }
}

// ============================================================
// GRADES TAB
// ============================================================
class _GradesTab extends StatelessWidget {
  const _GradesTab();

  @override
  Widget build(BuildContext context) {
    return const ViewProgressScreen(showAsTab: true);
  }
}

// ============================================================
// EVENTS TAB
// ============================================================
class _EventsTab extends StatelessWidget {
  const _EventsTab();

  @override
  Widget build(BuildContext context) {
    return const ViewEventsScreen(showAsTab: true);
  }
}

// ============================================================
// PROFILE TAB
// ============================================================
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final s = AppStrings.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(s.profile),
        backgroundColor: AppTheme.surface,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          children: [
            const SizedBox(height: AppTheme.spaceLG),
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusFull),
                border: Border.all(color: AppTheme.border, width: 2),
              ),
              child: const Icon(Icons.person_rounded,
                  size: 44, color: AppTheme.primary),
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(user?.name ?? 'Parent',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                )),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.successLight,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Text(s.parent,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.success,
                  )),
            ),
            const SizedBox(height: AppTheme.spaceXL),
            _buildInfoRow(Icons.email_outlined, user?.email ?? ''),
            const SizedBox(height: AppTheme.spaceSM),
            _buildInfoRow(Icons.phone_outlined, user?.phone ?? ''),
            const SizedBox(height: AppTheme.spaceMD),

            // Submit concern
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SubmitConcernScreen())),
              child: Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMD),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        size: 18, color: AppTheme.info),
                    const SizedBox(width: AppTheme.spaceMD),
                    Expanded(
                      child: Text(s.submitAnonymousConcern,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          )),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 12, color: AppTheme.textHint),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            // Language option
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const LanguageScreen())),
              child: Container(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMD),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.translate_rounded,
                        size: 18, color: AppTheme.textSecondary),
                    const SizedBox(width: AppTheme.spaceMD),
                    Expanded(
                      child: Text(s.language,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          )),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 12, color: AppTheme.textHint),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceXL),

            // Logout
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(
                        context, AppConstants.routeLogin);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorLight,
                  foregroundColor: AppTheme.error,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMD),
                  ),
                ),
                child: Text(s.logout,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: AppTheme.spaceMD),
          Text(text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textPrimary,
              )),
        ],
      ),
    );
  }
}