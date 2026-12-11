import 'package:flutter/material.dart';

import '../../shared/widgets/focus_panel.dart';
import '../../shared/widgets/pill_button.dart';
import 'auth_controller.dart';

/// Perkenalan singkat yang hanya tampil sebelum penggunaan pertama.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.auth, super.key});

  final AuthController auth;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _continue() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.completeOnboarding();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Pengaturan awal gagal disimpan: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                FocusPanel(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FOCUS TIME',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: FocusPanel.ink,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: FocusPanel.softInk,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox.square(
                              dimension: 144,
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Image.asset(
                                  'assets/images/tomato.png',
                                  fit: BoxFit.contain,
                                  excludeFromSemantics: true,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.timer_outlined,
                                    size: 80,
                                    color:
                                        theme.colorScheme.brightness ==
                                            Brightness.dark
                                        ? const Color(0xFF9E2A22)
                                        : theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Belajar lebih fokus,\nsatu sesi setiap kali.',
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  'Atur waktu belajar dan istirahatmu dengan Pomodoro. '
                  'Progres disimpan secara lokal di perangkat ini.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 18),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 28),
                PillButton(
                  label: 'Mulai',
                  icon: Icons.arrow_forward_rounded,
                  busy: _busy,
                  onPressed: _continue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
