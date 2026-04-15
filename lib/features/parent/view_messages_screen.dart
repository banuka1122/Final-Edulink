import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../models/message_model.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// VIEW MESSAGES SCREEN
// Parent reads messages received from teachers.
// showAsTab: true = used inside ParentDashboard bottom nav
// showAsTab: false = pushed as standalone screen
//
// Tapping a message marks it as read and shows full content
// in a bottom sheet with notification type badge.
// ============================================================

class ViewMessagesScreen extends StatelessWidget {
  final bool showAsTab;

  const ViewMessagesScreen({super.key, this.showAsTab = false});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: AppTheme.surface,
        automaticallyImplyLeading: !showAsTab,
        leading: showAsTab
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                ),
                onPressed: () => Navigator.pop(context),
              ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.border),
        ),
      ),
      body: user == null
          ? const LoadingWidget()
          : StreamBuilder<List<MessageModel>>(
              stream: context
                  .read<MessageProvider>()
                  .getMessagesForParent(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(
                      message: 'Loading messages...');
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: AppConstants.emptyMessages,
                    description: AppConstants.emptyMessagesDesc,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppTheme.spaceMD),
                  itemCount: messages.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppTheme.spaceSM),
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return _buildMessageCard(context, msg, user.uid);
                  },
                );
              },
            ),
    );
  }

  // ----------------------------------------------------------
  // MESSAGE CARD
  // Unread messages have indigo left border and bold text.
  // Tapping opens the full message in a bottom sheet.
  // ----------------------------------------------------------
  Widget _buildMessageCard(
      BuildContext context, MessageModel msg, String userId) {
    return GestureDetector(
      onTap: () => _openMessage(context, msg, userId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar with unread indicator
            Stack(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: msg.isRead
                        ? AppTheme.surfaceVariant
                        : AppTheme.primaryLight,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 22,
                    color: msg.isRead
                        ? AppTheme.textSecondary
                        : AppTheme.primary,
                  ),
                ),
                if (!msg.isRead)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppTheme.surface, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppTheme.spaceMD),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sender + time row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          msg.senderName,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: msg.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(msg.timestamp),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: AppTheme.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Subject
                  Text(
                    msg.subject,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: msg.isRead
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),

                  // Preview
                  Text(
                    msg.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceSM),

                  // Notification type badge
                  NotificationBadge(type: msg.notificationType),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // OPEN MESSAGE BOTTOM SHEET
  // Shows full message content, marks as read.
  // ----------------------------------------------------------
  void _openMessage(
      BuildContext context, MessageModel msg, String userId) async {
    // Mark as read if unread
    if (!msg.isRead) {
      await context.read<MessageProvider>().markAsRead(msg.id);
    }

    if (!context.mounted) return;

    // Show full message in bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MessageDetailSheet(msg: msg),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ============================================================
// MESSAGE DETAIL BOTTOM SHEET
// Shows full message content with sender info and type badge.
// ============================================================
class _MessageDetailSheet extends StatelessWidget {
  final MessageModel msg;

  const _MessageDetailSheet({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radiusXL),
          topRight: Radius.circular(AppTheme.radiusXL),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppTheme.spaceLG,
        AppTheme.spaceMD,
        AppTheme.spaceLG,
        MediaQuery.of(context).viewInsets.bottom + AppTheme.spaceXL,
      ),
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
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),

          // Sender row
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 22,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.senderName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      _formatDate(msg.timestamp),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              NotificationBadge(type: msg.notificationType),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLG),

          // Divider
          const Divider(color: AppTheme.border, thickness: 1),
          const SizedBox(height: AppTheme.spaceMD),

          // Subject
          Text(
            msg.subject,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // Message body
          Text(
            msg.content,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              color: AppTheme.textPrimary,
              height: 1.7,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),

          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.surfaceVariant,
                foregroundColor: AppTheme.textPrimary,
                elevation: 0,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMD),
                ),
              ),
              child: const Text(
                'Close',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  '
        '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}