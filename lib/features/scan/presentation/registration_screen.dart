import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/models/scan_result.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/repository_providers.dart';
import 'package:p021/providers/scan_provider.dart';
import 'package:p021/providers/session_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/glass_text_field.dart';
import 'package:p021/theme/typography.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({
    super.key,
    this.nfcUid,
    this.qrId,
    required this.scanType,
  });

  final String? nfcUid;
  final String? qrId;
  final ScanType scanType;

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _positionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _workFieldController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    _workFieldController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      var user = await ref.read(userRepositoryProvider).createUser(
            fullName: _nameController.text.trim(),
            positionName: _positionController.text.trim(),
            department: _departmentController.text.trim(),
            workField: _workFieldController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            nfcUid: widget.nfcUid,
          );

      // Generate printable ID card with QR + upload when Storage is enabled.
      user = await ref.read(idCardServiceProvider).generateAndUpload(user);

      var session = ref.read(activeSessionProvider).valueOrNull;
      session ??=
          await ref.read(sessionControllerProvider.notifier).ensureDefault();

      final result = await ref.read(scanControllerProvider.notifier).processScan(
            scanType: widget.scanType,
            nfcUid: widget.nfcUid,
            qrId: user.qrId,
            userId: user.id,
          );

      if (!mounted) return;

      if (result is ScanSuccess) {
        context.pushReplacement(AppRoutes.success, extra: {
          'user': result.user,
          'timestamp': result.timestamp,
          'scanType': widget.scanType,
        });
      } else {
        context.pushReplacement(AppRoutes.success, extra: {
          'user': user,
          'timestamp': DateTime.now(),
          'scanType': widget.scanType,
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('New User Registration'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    'User not found — register profile',
                    style: AppTypography.bodyMedium(context),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.nfcUid != null) ...[
                    const SizedBox(height: 8),
                    Text('NFC UID: ${widget.nfcUid}', style: AppTypography.label(context)),
                  ],
                  const SizedBox(height: 20),
                  GlassCard(
                    child: Column(
                      children: [
                        GlassTextField(
                          controller: _nameController,
                          label: 'Full Name *',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _positionController,
                          label: 'Position Name *',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _departmentController,
                          label: 'Department *',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _workFieldController,
                          label: 'Work Field *',
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        GlassTextField(
                          controller: _emailController,
                          label: 'Email',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 24),
                        GradientGlassButton(
                          label: 'Register & Record Attendance',
                          icon: Icons.person_add,
                          loading: _loading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
