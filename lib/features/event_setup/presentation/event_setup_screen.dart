import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import 'event_setup_provider.dart';

class EventSetupScreen extends ConsumerStatefulWidget {
  const EventSetupScreen({super.key});

  @override
  ConsumerState<EventSetupScreen> createState() => _EventSetupScreenState();
}

class _EventSetupScreenState extends ConsumerState<EventSetupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _capacityController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(eventSettingsProvider) != null) {
        context.go('/dashboard');
      }
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      _showError('Please select an event date.');
      return;
    }
    if (_selectedTime == null) {
      _showError('Please select an event time.');
      return;
    }

    HapticFeedback.mediumImpact();
    await ref.read(eventSettingsProvider.notifier).saveSettings(
          name: _nameController.text.trim(),
          capacity: int.parse(_capacityController.text),
          date: _selectedDate!,
          hour: _selectedTime!.hour,
          minute: _selectedTime!.minute,
        );
    if (mounted) context.go('/dashboard');
  }

  void _showError(String msg) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.statusFull,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App logo / header
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF9C63FF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.38),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: const Icon(Icons.event_available_rounded,
                      color: Colors.white, size: 30),
                ),
                const SizedBox(height: 28),
                Text('Create New Event',
                    style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5)),
                const SizedBox(height: 6),
                Text('Fill in the details to set up your event',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 36),

                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Event Name ──
                      _label('Event Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'e.g. TechFest 2026',
                          prefixIcon: Icon(Icons.event_note_outlined,
                              color: AppColors.primary),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Event name is required'
                            : null,
                      ),
                      const SizedBox(height: 20),

                      // ── Capacity ──
                      _label('Maximum Capacity'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(
                          hintText: 'e.g. 500',
                          prefixIcon: Icon(Icons.people_outline,
                              color: AppColors.primary),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Capacity is required';
                          final n = int.tryParse(v);
                          if (n == null || n <= 0) return 'Enter a valid number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── Date & Time row ──
                      _label('Date & Time'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Date picker
                          Expanded(
                            child: GestureDetector(
                              onTap: _pickDate,
                              child: _PickerField(
                                icon: Icons.calendar_today_outlined,
                                text: _selectedDate == null
                                    ? 'Select date'
                                    : DateFormat('MMM dd, yyyy')
                                        .format(_selectedDate!),
                                hasValue: _selectedDate != null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Time picker
                          Expanded(
                            child: GestureDetector(
                              onTap: _pickTime,
                              child: _PickerField(
                                icon: Icons.access_time_rounded,
                                text: _selectedTime == null
                                    ? 'Select time'
                                    : _selectedTime!.format(context),
                                hasValue: _selectedTime != null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // ── Submit ──
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Create Event & Continue'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  Widget _label(String text) => Text(text,
      style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary));
}

// ── Reusable picker field widget ──────────────────────────────────────────
class _PickerField extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool hasValue;
  const _PickerField(
      {required this.icon, required this.text, required this.hasValue});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasValue ? AppColors.primary : const Color(0xFFE0E0E0),
          width: hasValue ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: hasValue ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: hasValue
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
