import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// CREATE EVENT SCREEN
// Teacher creates a school event or meeting.
// This is our unique Event & Meeting Scheduler feature.
//
// Fields: title, description, location, event type,
//         date picker, time picker.
// Reminder is automatically set to 1 day before event.
//
// VIVA POINT: "The reminder date is automatically calculated
// as 1 day before the event. FCM sends a push notification
// to all parents on the reminder date — no manual setup."
// ============================================================

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String _selectedType = 'activity';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // Event type options with colors and icons
  final List<Map<String, dynamic>> _eventTypes = [
    {
      'value': 'meeting',
      'label': 'Meeting',
      'icon': Icons.groups_rounded,
      'color': AppTheme.primary,
      'bg': AppTheme.primaryLight,
    },
    {
      'value': 'exam',
      'label': 'Exam',
      'icon': Icons.edit_document,
      'color': AppTheme.error,
      'bg': AppTheme.errorLight,
    },
    {
      'value': 'holiday',
      'label': 'Holiday',
      'icon': Icons.celebration_rounded,
      'color': AppTheme.success,
      'bg': AppTheme.successLight,
    },
    {
      'value': 'activity',
      'label': 'Activity',
      'icon': Icons.directions_run_rounded,
      'color': AppTheme.warning,
      'bg': AppTheme.warningLight,
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Open date picker
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.surface,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Open time picker
  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.surface,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null || _selectedTime == null) {
      AppSnackbar.show(
        context,
        AppConstants.validEventDate,
        isError: true,
      );
      return;
    }

    // Combine date and time into single DateTime
    final DateTime eventDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final success = await context.read<EventProvider>().createEvent(
          teacherId: user.uid,
          teacherName: user.name,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          location: _locationController.text.trim(),
          eventDate: eventDateTime,
          eventType: _selectedType,
        );

    if (!mounted) return;

    if (success) {
      AppSnackbar.show(context, AppConstants.successEventCreated);
      Navigator.pop(context);
    } else {
      AppSnackbar.show(
        context,
        context.read<EventProvider>().errorMessage ??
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
        title: const Text('Create Event'),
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
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------
              // EVENT TYPE SELECTOR — 2x2 grid of type cards
              // --------------------------------------------------
              const Text(
                'Event Type',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSM),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: AppTheme.spaceSM,
                mainAxisSpacing: AppTheme.spaceSM,
                childAspectRatio: 0.85,
                children: _eventTypes.map((type) {
                  final bool isSelected =
                      _selectedType == type['value'];
                  return GestureDetector(
                    onTap: () => setState(
                        () => _selectedType = type['value']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (type['bg'] as Color)
                            : AppTheme.surface,
                        borderRadius: BorderRadius.circular(
                            AppTheme.radiusMD),
                        border: Border.all(
                          color: isSelected
                              ? (type['color'] as Color)
                              : AppTheme.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            type['icon'] as IconData,
                            size: 22,
                            color: isSelected
                                ? (type['color'] as Color)
                                : AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type['label'] as String,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? (type['color'] as Color)
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // --------------------------------------------------
              // TITLE FIELD
              // --------------------------------------------------
              CustomTextField(
                label: 'Event Title',
                hint: 'e.g. Parent-Teacher Meeting',
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validEventTitle;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // DESCRIPTION FIELD
              // --------------------------------------------------
              CustomTextField(
                label: 'Description',
                hint: 'Provide details about this event...',
                controller: _descriptionController,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // LOCATION FIELD
              // --------------------------------------------------
              CustomTextField(
                label: 'Location',
                hint: 'e.g. Main Hall, Room 204',
                controller: _locationController,
                prefixIcon: Icons.location_on_outlined,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // --------------------------------------------------
              // DATE & TIME PICKERS — side by side
              // --------------------------------------------------
              const Text(
                'Date & Time',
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
                  // Date picker button
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        decoration: BoxDecoration(
                          color: _selectedDate != null
                              ? AppTheme.primaryLight
                              : AppTheme.surfaceVariant,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSM),
                          border: Border.all(
                            color: _selectedDate != null
                                ? AppTheme.primary
                                : AppTheme.border,
                            width: _selectedDate != null ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: _selectedDate != null
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedDate != null
                                    ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                    : 'Select date',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: _selectedDate != null
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: _selectedDate != null
                                      ? AppTheme.primary
                                      : AppTheme.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSM),

                  // Time picker button
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickTime,
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spaceMD),
                        decoration: BoxDecoration(
                          color: _selectedTime != null
                              ? AppTheme.primaryLight
                              : AppTheme.surfaceVariant,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSM),
                          border: Border.all(
                            color: _selectedTime != null
                                ? AppTheme.primary
                                : AppTheme.border,
                            width: _selectedTime != null ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: _selectedTime != null
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedTime != null
                                    ? _selectedTime!.format(context)
                                    : 'Select time',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: _selectedTime != null
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: _selectedTime != null
                                      ? AppTheme.primary
                                      : AppTheme.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSM),

              // Auto reminder note
              Row(
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Automatic reminder will be sent to all parents 1 day before this event.',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXL),

              // --------------------------------------------------
              // CREATE BUTTON
              // --------------------------------------------------
              Consumer<EventProvider>(
                builder: (context, eventProvider, _) {
                  return CustomButton(
                    label: 'Create Event',
                    icon: Icons.event_rounded,
                    isLoading: eventProvider.isLoading,
                    onPressed: _handleCreate,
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
}