import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../models/user_model.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// SEND MESSAGE SCREEN
// Teacher composes and sends a message to a parent.
// Unique feature: Smart Notification Type selector
// (urgent / normal / reminder) with color-coded pills.
//
// VIVA POINT: "This is our Smart Notification System feature.
// Teachers categorise each message so parents immediately
// understand the priority without reading the full message."
// ============================================================

class SendMessageScreen extends StatefulWidget {
  const SendMessageScreen({super.key});

  @override
  State<SendMessageScreen> createState() => _SendMessageScreenState();
}

class _SendMessageScreenState extends State<SendMessageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  // Selected recipient parent
  UserModel? _selectedParent;

  // Selected notification type — default normal
  String _notificationType = AppConstants.notifNormal;

  @override
  void initState() {
    super.initState();
    // Load parent list when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessageProvider>().loadParents();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedParent == null) {
      AppSnackbar.show(
        context,
        AppConstants.validSelectParent,
        isError: true,
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final success = await context.read<MessageProvider>().sendMessage(
          senderId: user.uid,
          senderName: user.name,
          receiverId: _selectedParent!.uid,
          receiverName: _selectedParent!.name,
          subject: _subjectController.text,
          content: _messageController.text,
          notificationType: _notificationType,
        );

    if (!mounted) return;

    if (success) {
      AppSnackbar.show(context, AppConstants.successMessageSent);
      Navigator.pop(context);
    } else {
      AppSnackbar.show(
        context,
        context.read<MessageProvider>().errorMessage ??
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
        title: const Text('New Message'),
        backgroundColor: AppTheme.surface,
        leading: IconButton(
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
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------
              // RECIPIENT SELECTOR
              // --------------------------------------------------
              const Text(
                'Recipient',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Consumer<MessageProvider>(
                builder: (context, msgProvider, _) {
                  if (msgProvider.loadingParents) {
                    return Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariant,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSM),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Center(
                        child: LoadingWidget.inline(),
                      ),
                    );
                  }

                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceVariant,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusSM),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<UserModel>(
                        isExpanded: true,
                        hint: const Text(
                          'Select a student or parent',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppTheme.textHint,
                          ),
                        ),
                        value: _selectedParent,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppTheme.textSecondary,
                        ),
                        items: msgProvider.parents.map((parent) {
                          return DropdownMenuItem<UserModel>(
                            value: parent,
                            child: Text(
                              parent.name,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedParent = value;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),

              // Show selected parent email
              if (_selectedParent != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.email_outlined,
                      size: 13,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _selectedParent!.email,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // SUBJECT FIELD
              // --------------------------------------------------
              CustomTextField(
                label: 'Subject',
                hint: 'Enter subject line',
                controller: _subjectController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // MESSAGE FIELD
              // --------------------------------------------------
              CustomTextField(
                label: 'Message',
                hint: 'Write your message here...',
                controller: _messageController,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validMessageEmpty;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // --------------------------------------------------
              // NOTIFICATION TYPE SELECTOR
              // This is the unique Smart Notification feature.
              // Three pill buttons — urgent / normal / reminder
              // --------------------------------------------------
              const Text(
                'Notification Priority',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              Row(
                children: [
                  _buildTypepill(
                    type: AppConstants.notifNormal,
                    label: 'Normal',
                    activeColor: AppTheme.primary,
                    activeBg: AppTheme.primaryLight,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  _buildTypepill(
                    type: AppConstants.notifUrgent,
                    label: 'Urgent',
                    activeColor: AppTheme.error,
                    activeBg: AppTheme.errorLight,
                  ),
                  const SizedBox(width: AppTheme.spaceSM),
                  _buildTypepill(
                    type: AppConstants.notifReminder,
                    label: 'Reminder',
                    activeColor: AppTheme.warning,
                    activeBg: AppTheme.warningLight,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _getTypeDescription(_notificationType),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXL),

              // --------------------------------------------------
              // INFO CARD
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
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppTheme.info,
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    const Expanded(
                      child: Text(
                        'The parent will receive a push notification when you send this message.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppTheme.info,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // --------------------------------------------------
              // SEND BUTTON
              // --------------------------------------------------
              Consumer<MessageProvider>(
                builder: (context, msgProvider, _) {
                  return CustomButton(
                    label: 'Send Message',
                    icon: Icons.send_rounded,
                    isLoading: msgProvider.isLoading,
                    onPressed: _handleSend,
                  );
                },
              ),
              const SizedBox(height: AppTheme.spaceLG),
            ],
          ),
        ),
      ),
    );
  }

  // Notification type pill selector
  Widget _buildTypepill({
    required String type,
    required String label,
    required Color activeColor,
    required Color activeBg,
  }) {
    final bool isSelected = _notificationType == type;

    return GestureDetector(
      onTap: () => setState(() => _notificationType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? activeColor : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? activeColor : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  String _getTypeDescription(String type) {
    return switch (type) {
      'urgent' =>
        'Parent will see a red urgent badge — use for important matters.',
      'reminder' =>
        'Parent will see an amber reminder badge — use for follow-ups.',
      _ =>
        'Parent will see a standard blue badge — use for regular updates.',
    };
  }
}