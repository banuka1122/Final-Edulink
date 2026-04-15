import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/message_provider.dart';
import '../../models/user_model.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../../shared/widgets/loading_widget.dart';

// ============================================================
// POST PROGRESS SCREEN
// Teacher posts a student progress report for a parent.
// This is our unique Progress Tracker Dashboard feature.
//
// Fields: parent (dropdown), student name, subject,
//         grade, term, teacher comment.
//
// VIVA POINT: "Teachers post structured progress reports
// per subject and term. Parents see them in real time using
// Firestore StreamBuilder — no page refresh needed."
// ============================================================

class PostProgressScreen extends StatefulWidget {
  const PostProgressScreen({super.key});

  @override
  State<PostProgressScreen> createState() => _PostProgressScreenState();
}

class _PostProgressScreenState extends State<PostProgressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();
  final _commentController = TextEditingController();

  UserModel? _selectedParent;
  String _selectedSubject = 'Mathematics';
  String _selectedGrade = 'A';
  String _selectedTerm = 'Term 1';

  // Subject options
  final List<String> _subjects = [
    'Mathematics',
    'Science',
    'English',
    'Sinhala',
    'History',
    'Geography',
    'Art',
    'Physical Education',
    'ICT',
    'Other',
  ];

  // Grade options
  final List<String> _grades = [
    'A+', 'A', 'A-',
    'B+', 'B', 'B-',
    'C+', 'C', 'C-',
    'D', 'F',
  ];

  // Term options
  final List<String> _terms = [
    'Term 1',
    'Term 2',
    'Term 3',
    'Mid-term',
    'Final',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MessageProvider>().loadParents();
    });
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedParent == null) {
      AppSnackbar.show(
        context,
        'Please select a parent',
        isError: true,
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final success = await context.read<ProgressProvider>().postReport(
          teacherId: user.uid,
          teacherName: user.name,
          parentId: _selectedParent!.uid,
          studentName: _studentNameController.text.trim(),
          subject: _selectedSubject,
          grade: _selectedGrade,
          comment: _commentController.text.trim(),
          term: _selectedTerm,
        );

    if (!mounted) return;

    if (success) {
      AppSnackbar.show(context, AppConstants.successProgressPosted);
      Navigator.pop(context);
    } else {
      AppSnackbar.show(
        context,
        context.read<ProgressProvider>().errorMessage ??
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
        title: const Text('Post Progress Report'),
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
              // INFO BANNER
              // --------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  border: Border.all(
                      color: AppTheme.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      size: 20,
                      color: AppTheme.success,
                    ),
                    const SizedBox(width: AppTheme.spaceSM),
                    const Expanded(
                      child: Text(
                        'This report will be visible to the parent in real time once posted.',
                        style: TextStyle(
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
              const SizedBox(height: AppTheme.spaceLG),

              // --------------------------------------------------
              // PARENT SELECTOR
              // --------------------------------------------------
              const Text(
                'Parent',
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
                      child:
                          const Center(child: LoadingWidget.inline()),
                    );
                  }
                  return _buildDropdown<UserModel>(
                    hint: 'Select parent',
                    value: _selectedParent,
                    items: msgProvider.parents,
                    itemLabel: (p) => p.name,
                    onChanged: (val) =>
                        setState(() => _selectedParent = val),
                  );
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // STUDENT NAME
              // --------------------------------------------------
              CustomTextField(
                label: 'Student Name',
                hint: 'Enter student full name',
                controller: _studentNameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // SUBJECT + TERM (side by side)
              // --------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Subject',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildDropdown<String>(
                          hint: 'Subject',
                          value: _selectedSubject,
                          items: _subjects,
                          itemLabel: (s) => s,
                          onChanged: (val) => setState(
                              () => _selectedSubject = val ?? _selectedSubject),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Term',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildDropdown<String>(
                          hint: 'Term',
                          value: _selectedTerm,
                          items: _terms,
                          itemLabel: (t) => t,
                          onChanged: (val) => setState(
                              () => _selectedTerm = val ?? _selectedTerm),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // GRADE SELECTOR — horizontal scrollable pills
              // --------------------------------------------------
              const Text(
                'Grade',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _grades.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppTheme.spaceSM),
                  itemBuilder: (context, index) {
                    final grade = _grades[index];
                    final isSelected = _selectedGrade == grade;
                    final color = _getGradeColor(grade);

                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedGrade = grade),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.15)
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(
                              AppTheme.radiusSM),
                          border: Border.all(
                            color:
                                isSelected ? color : AppTheme.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            grade,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? color
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppTheme.spaceMD),

              // --------------------------------------------------
              // TEACHER COMMENT
              // --------------------------------------------------
              CustomTextField(
                label: 'Teacher Comment',
                hint:
                    'Write a detailed comment about the student\'s performance...',
                controller: _commentController,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppConstants.validRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceXL),

              // --------------------------------------------------
              // SUBMIT BUTTON
              // --------------------------------------------------
              Consumer<ProgressProvider>(
                builder: (context, progressProvider, _) {
                  return CustomButton(
                    label: 'Post Progress Report',
                    icon: Icons.bar_chart_rounded,
                    isLoading: progressProvider.isLoading,
                    onPressed: _handleSubmit,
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

  // Reusable styled dropdown
  Widget _buildDropdown<T>({
    required String hint,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(color: AppTheme.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppTheme.textHint,
            ),
          ),
          value: value,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppTheme.textSecondary,
          ),
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(
                itemLabel(item),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // Grade color coding
  Color _getGradeColor(String grade) {
    if (grade.startsWith('A')) return AppTheme.success;
    if (grade.startsWith('B')) return AppTheme.info;
    if (grade.startsWith('C')) return AppTheme.warning;
    return AppTheme.error;
  }
}