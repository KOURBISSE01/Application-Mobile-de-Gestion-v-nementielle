// ============================================================
// presentation/screens/user/scan_screen.dart
// Écran de scan QR Code pour les membres
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failures.dart';
import '../../../presentation/providers/providers.dart';
import '../../../data/datasources/auth_service.dart';
import '../auth/login_selection_screen.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with WidgetsBindingObserver {
  late MobileScannerController _scannerController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scannerController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_isProcessing &&
            ref.read(scannerProvider).scanState == ScanState.idle) {
          _scannerController.start();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _scannerController.stop();
        break;
      default:
        break;
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (!mounted ||
        _isProcessing ||
        ref.read(scannerProvider).scanState != ScanState.idle) {
      return;
    }

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;
    final session = ref.read(userSessionProvider);
    if (session == null) return;

    setState(() => _isProcessing = true);
    ref.read(scannerProvider.notifier).setScanning();

    try {
      await _scannerController.stop();
      final eventName = await ref.read(registerAttendanceUseCaseProvider).call(
            qrData: barcode!.rawValue!,
            nom: session.name ?? 'Inconnu',
            userId: session.uid,
          );
      if (!mounted || ref.read(userSessionProvider)?.uid != session.uid) return;
      ref.read(scannerProvider.notifier).setSuccess(eventName);
    } on Failure catch (e) {
      if (mounted && ref.read(userSessionProvider)?.uid == session.uid) {
        ref.read(scannerProvider.notifier).setError(e.message);
      }
    } catch (e) {
      if (mounted && ref.read(userSessionProvider)?.uid == session.uid) {
        ref.read(scannerProvider.notifier).setError(AppStrings.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _resetScan() {
    ref.read(scannerProvider.notifier).reset();
    _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scannerProvider);
    final session = ref.watch(userSessionProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Caméra (fond)
          if (scanState.scanState == ScanState.idle ||
              scanState.scanState == ScanState.scanning)
            MobileScanner(
              controller: _scannerController,
              onDetect: _onDetect,
            ),

          // Overlay et UI au-dessus de la caméra
          _buildOverlay(context, scanState, session?.name ?? ''),
        ],
      ),
    );
  }

  Widget _buildOverlay(
      BuildContext context, ScannerStateData scanState, String name) {
    return Column(
      children: [
        // Header
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black87, Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  // Bouton retour / déconnexion
                  IconButton(
                    onPressed: () async {
                      await ref.read(authServiceProvider).signOut();
                      ref.read(userSessionProvider.notifier).clearSession();
                      if (context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginSelectionScreen(),
                          ),
                          (_) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.arrow_back_ios_rounded,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Bienvenue 👋',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // Bouton torche
                  IconButton(
                    onPressed: () => _scannerController.toggleTorch(),
                    icon: const Icon(Icons.flashlight_on_rounded,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),

        const Spacer(),

        // Zone centrale : résultat ou viseur
        if (scanState.scanState == ScanState.idle ||
            scanState.scanState == ScanState.scanning) ...[
          _buildScannerFrame(),
          const SizedBox(height: 32),
          const Text(
            AppStrings.scanInstructions,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ] else ...[
          _buildResultCard(scanState),
        ],

        const Spacer(),

        // Footer
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Colors.black87],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (scanState.scanState != ScanState.idle &&
                      scanState.scanState != ScanState.scanning)
                    ElevatedButton.icon(
                      onPressed: _resetScan,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text('Scanner un autre QR Code'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text(
                    'cjm — Système de présence',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Cadre de scan animé
  Widget _buildScannerFrame() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.primaryColor, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // Coins du cadre
            ..._buildCorners(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCorners() {
    const size = 30.0;
    const thickness = 4.0;
    const color = AppTheme.secondaryColor;

    return [
      // Coin haut-gauche
      Positioned(
        top: 0,
        left: 0,
        child: _Corner(
            size: size,
            thickness: thickness,
            color: color,
            borderRadius:
                const BorderRadius.only(topLeft: Radius.circular(12))),
      ),
      // Coin haut-droit
      Positioned(
        top: 0,
        right: 0,
        child: _Corner(
            size: size,
            thickness: thickness,
            color: color,
            borderRadius:
                const BorderRadius.only(topRight: Radius.circular(12))),
      ),
      // Coin bas-gauche
      Positioned(
        bottom: 0,
        left: 0,
        child: _Corner(
            size: size,
            thickness: thickness,
            color: color,
            borderRadius:
                const BorderRadius.only(bottomLeft: Radius.circular(12))),
      ),
      // Coin bas-droit
      Positioned(
        bottom: 0,
        right: 0,
        child: _Corner(
            size: size,
            thickness: thickness,
            color: color,
            borderRadius:
                const BorderRadius.only(bottomRight: Radius.circular(12))),
      ),
    ];
  }

  // Carte de résultat après scan
  Widget _buildResultCard(ScannerStateData state) {
    final isSuccess = state.scanState == ScanState.success;
    final isDuplicate = state.scanState == ScanState.duplicate;

    return FadeInUp(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSuccess
                  ? AppTheme.secondaryColor.withOpacity(0.5)
                  : AppTheme.accentColor.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSuccess
                    ? AppTheme.secondaryColor.withOpacity(0.2)
                    : AppTheme.accentColor.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              // Icône
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: isSuccess
                      ? AppTheme.successGradient
                      : AppTheme.dangerGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess
                      ? Icons.check_rounded
                      : (isDuplicate
                          ? Icons.warning_rounded
                          : Icons.error_rounded),
                  color: Colors.white,
                  size: 44,
                ),
              ),

              const SizedBox(height: 20),

              // Titre
              Text(
                isSuccess
                    ? '✅ ${AppStrings.scanSuccess}'
                    : (isDuplicate
                        ? '⚠️ Déjà enregistré'
                        : '❌ ${AppStrings.scanError}'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              // Message détaillé
              if (state.message != null)
                Text(
                  state.message!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget coin du cadre de scan
class _Corner extends StatelessWidget {
  final double size;
  final double thickness;
  final Color color;
  final BorderRadius borderRadius;

  const _Corner({
    required this.size,
    required this.thickness,
    required this.color,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: thickness),
        borderRadius: borderRadius,
      ),
    );
  }
}
