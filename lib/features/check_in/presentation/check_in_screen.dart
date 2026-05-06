import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import 'check_in_provider.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen>
    with SingleTickerProviderStateMixin {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _idFocus = FocusNode();
  late TabController _tabController;
  bool _isProcessing = false;
  bool _torchOn = false;
  MobileScannerController? _scannerCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scannerCtrl = MobileScannerController(torchEnabled: false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _idController.dispose();
    _nameController.dispose();
    _idFocus.dispose();
    _scannerCtrl?.dispose();
    super.dispose();
  }

  Future<void> _handleCheckIn(String id, String name) async {
    if (_isProcessing || id.trim().isEmpty) return;
    setState(() => _isProcessing = true);

    await ref.read(checkInProvider.notifier).processCheckIn(id.trim(), name.trim().isEmpty ? 'Guest' : name.trim());
    final checkState = ref.read(checkInProvider);

    if (mounted) {
      if (checkState.hasError) {
        HapticFeedback.heavyImpact();
        _showResult(
          message: checkState.error.toString().replaceFirst('Exception: ', ''),
          isSuccess: false,
        );
      } else {
        HapticFeedback.mediumImpact();
        _showResult(message: '✅  Welcome, ${name.trim().isEmpty ? 'Guest' : name.trim()}!', isSuccess: true);
        _idController.clear();
        _nameController.clear();
      }
    }

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isProcessing = false);
  }

  void _showResult({required String message, required bool isSuccess}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: isSuccess ? AppColors.statusSafe : AppColors.statusFull,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-In'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner_rounded), text: 'Scan QR'),
            Tab(icon: Icon(Icons.keyboard_alt_outlined), text: 'Manual Entry'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off,
                color: _torchOn ? Colors.amber : null),
            tooltip: 'Toggle Torch',
            onPressed: () {
              setState(() => _torchOn = !_torchOn);
              _scannerCtrl?.toggleTorch();
            },
          )
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildScannerTab(),
          _buildManualTab(),
        ],
      ),
    );
  }

  Widget _buildScannerTab() {
    return Stack(
      children: [
        MobileScanner(
          controller: _scannerCtrl,
          onDetect: (capture) {
            for (final barcode in capture.barcodes) {
              if (barcode.rawValue != null) {
                _handleCheckIn(barcode.rawValue!, 'QR Guest');
                break;
              }
            }
          },
        ),

        // QR scan frame overlay
        Center(
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                // Corner indicators
                for (final alignment in [
                  Alignment.topLeft,
                  Alignment.topRight,
                  Alignment.bottomLeft,
                  Alignment.bottomRight,
                ])
                  Align(
                    alignment: alignment,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        border: Border(
                          top: alignment.y < 0
                              ? const BorderSide(color: AppColors.secondary, width: 4)
                              : BorderSide.none,
                          bottom: alignment.y > 0
                              ? const BorderSide(color: AppColors.secondary, width: 4)
                              : BorderSide.none,
                          left: alignment.x < 0
                              ? const BorderSide(color: AppColors.secondary, width: 4)
                              : BorderSide.none,
                          right: alignment.x > 0
                              ? const BorderSide(color: AppColors.secondary, width: 4)
                              : BorderSide.none,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Scanning status
        Positioned(
          bottom: 48,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                _isProcessing ? 'Processing...' : 'Point camera at QR code',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ),

        if (_isProcessing)
          Container(
            color: Colors.black38,
            child: const Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
      ],
    );
  }

  Widget _buildManualTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Enter participant ID and name to manually check in.',
                    style: GoogleFonts.inter(
                        color: AppColors.primary.withValues(alpha: 0.9),
                        fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Participant ID *',
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          TextField(
            controller: _idController,
            focusNode: _idFocus,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              hintText: 'e.g. REG-2026-001',
              prefixIcon: Icon(Icons.badge_outlined, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 20),
          Text('Participant Name',
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleCheckIn(_idController.text, _nameController.text),
            decoration: const InputDecoration(
              hintText: 'Optional',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 36),
          ElevatedButton.icon(
            onPressed: _isProcessing ? null : () => _handleCheckIn(_idController.text, _nameController.text),
            icon: _isProcessing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.how_to_reg_rounded),
            label: Text(_isProcessing ? 'Processing...' : 'Submit Check-In'),
          ),
        ],
      ),
    );
  }
}
