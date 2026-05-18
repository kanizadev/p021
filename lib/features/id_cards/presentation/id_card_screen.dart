import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/providers/repository_providers.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/components/id_card_widget.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class IdCardScreen extends ConsumerStatefulWidget {
  const IdCardScreen({
    super.key,
    required this.userId,
    this.user,
  });

  final String userId;
  final UserModel? user;

  @override
  ConsumerState<IdCardScreen> createState() => _IdCardScreenState();
}

class _IdCardScreenState extends ConsumerState<IdCardScreen> {
  final _screenshotController = ScreenshotController();
  UserModel? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    if (widget.user != null) {
      setState(() {
        _user = widget.user;
        _loading = false;
      });
      return;
    }
    final user = await ref.read(userRepositoryProvider).findById(widget.userId);
    if (mounted) {
      setState(() {
        _user = user;
        _loading = false;
      });
    }
  }

  Future<Uint8List?> _captureCard() async {
    return _screenshotController.capture(pixelRatio: 3);
  }

  Future<void> _shareImage() async {
    final bytes = await _captureCard();
    if (bytes == null) return;
    await Share.shareXFiles([
      XFile.fromData(
        bytes,
        name: 'id_card_${widget.userId}.png',
        mimeType: 'image/png',
      ),
    ]);
  }

  Future<void> _printPdf() async {
    final bytes = await _captureCard();
    if (bytes == null) return;

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(340, 214, marginAll: 0),
        build: (_) => pw.Center(
          child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }

  Future<void> _uploadToStorage() async {
    final bytes = await _captureCard();
    if (bytes == null || _user == null) return;

    final url = await ref.read(storageRepositoryProvider).uploadIdCard(
          _user!.id,
          bytes,
        );
    await ref.read(userRepositoryProvider).updateIdCardUrl(_user!.id, url);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID card saved to cloud')),
      );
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
          title: const Text('ID Card'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _user == null
                ? const Center(child: Text('User not found'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Center(
                          child: Screenshot(
                            controller: _screenshotController,
                            child: IdCardWidget(user: _user!),
                          ),
                        ),
                        const SizedBox(height: 24),
                        GlassCard(
                          animated: false,
                          child: Column(
                            children: [
                              GradientGlassButton(
                                label: 'Print ID Card',
                                icon: Icons.print,
                                onPressed: _printPdf,
                              ),
                              const SizedBox(height: 12),
                              GradientGlassButton(
                                label: 'Share Image',
                                icon: Icons.share,
                                onPressed: _shareImage,
                              ),
                              const SizedBox(height: 12),
                              GradientGlassButton(
                                label: 'Save to Cloud',
                                icon: Icons.cloud_upload,
                                onPressed: _uploadToStorage,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
