import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/services/biometric_auth_service.dart';
import '../widgets/liquid_glass.dart';

/// iOS 27 Liquid Glass Fingerprint Lock Screen shown on app launch or resume.
class VaultLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const VaultLockScreen({super.key, required this.onUnlocked});

  @override
  State<VaultLockScreen> createState() => _VaultLockScreenState();
}

class _VaultLockScreenState extends State<VaultLockScreen> {
  bool _authenticating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _triggerAuth());
  }

  Future<void> _triggerAuth() async {
    if (_authenticating) return;
    setState(() {
      _authenticating = true;
      _errorMessage = null;
    });

    final result = await BiometricAuthService.authenticate(
      reason: 'Verify your fingerprint to unlock WarrantyVault',
    );

    if (!mounted) return;
    setState(() => _authenticating = false);

    if (result.authenticated) {
      widget.onUnlocked();
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Subtle ambient glow behind the lock emblem
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.25),
                    radius: 0.95,
                    colors: [
                      accent.withValues(alpha: isDark ? 0.14 : 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/app_icon.png',
                      width: 84,
                      height: 84,
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'WarrantyVault Locked',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Use your fingerprint or device lock to view your receipts and warranties.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.5, color: muted, height: 1.38),
                    ),
                    const SizedBox(height: 36),

                    // Interactive Liquid Glass Fingerprint Button
                    IosBouncyTap(
                      onTap: _authenticating ? null : _triggerAuth,
                      pressedScale: 0.90,
                      child: ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  accent.withValues(alpha: 0.24),
                                  accent.withValues(alpha: 0.08),
                                ],
                              ),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.55),
                                width: 1.2,
                              ),
                            ),
                            child: _authenticating
                                ? const CupertinoActivityIndicator(radius: 13)
                                : Icon(
                                    Icons.fingerprint_rounded,
                                    size: 42,
                                    color: accent,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: _authenticating ? null : _triggerAuth,
                      icon: const Icon(Icons.fingerprint_rounded, size: 20),
                      label: Text(_authenticating ? 'Verifying...' : 'Unlock with Fingerprint'),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFFF453A),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
