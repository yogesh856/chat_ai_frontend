import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/nexus_button.dart';
import '../../../shared/widgets/nexus_input.dart';
import '../providers/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  late AnimationController _scanlineController;

  @override
  void initState() {
    super.initState();
    _scanlineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _scanlineController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authProvider.notifier).register(
            _nameController.text.trim(),
            _emailController.text.trim(),
            _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;

    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.status == AuthStatus.authenticated) {
        context.go('/chat');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background orbs
          Positioned(
            top: size.height * 0.2,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryAction.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: size.height * 0.1,
            right: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.tertiary.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Scanline
          AnimatedBuilder(
            animation: _scanlineController,
            builder: (context, _) {
              return Positioned(
                top: _scanlineController.value * size.height,
                left: 0,
                right: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.primaryAction.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          // Register card
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Brand header
                      _buildBrandHeader(),
                      const SizedBox(height: 40),
                      // Corner accented card
                      Stack(
                        children: [
                          // Corner accents
                          Positioned(
                            top: 0,
                            left: 0,
                            child: _cornerAccent(
                              top: true,
                              left: true,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: _cornerAccent(
                              top: true,
                              left: false,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            child: _cornerAccent(
                              top: false,
                              left: true,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: _cornerAccent(
                              top: false,
                              left: false,
                            ),
                          ),
                          // Card content
                          Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Enlist Operator',
                                  style: AppTypography.headlineSm.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Initialization Protocol v4.0.1',
                                  style: AppTypography.monoSm.copyWith(
                                    color: AppColors.onSurfaceVariant
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                // Error
                                if (authState.status == AuthStatus.error)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    margin:
                                        const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorContainer
                                          .withValues(alpha: 0.3),
                                      borderRadius:
                                          BorderRadius.circular(4),
                                      border: Border.all(
                                        color: AppColors.error
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Text(
                                      authState.error ??
                                          'Registration failed',
                                      style:
                                          AppTypography.monoSm.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                NexusInput(
                                  label: 'Identifier Name',
                                  hint: 'John Doe',
                                  controller: _nameController,
                                  prefixIcon: Icons.person_outline,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),
                                NexusInput(
                                  label: 'Comm Channel Address',
                                  hint: 'operator@nexus.ai',
                                  controller: _emailController,
                                  prefixIcon: Icons.alternate_email,
                                  keyboardType:
                                      TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Required';
                                    }
                                    if (!v.contains('@')) {
                                      return 'Invalid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),
                                NexusInput(
                                  label: 'Security Access Key',
                                  hint: '••••••••••',
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  prefixIcon: Icons.lock_outline,
                                  suffixIcon: _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  onSuffixTap: () {
                                    setState(() => _obscurePassword =
                                        !_obscurePassword);
                                  },
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Required';
                                    }
                                    if (v.length < 6) {
                                      return 'Min 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Minimum 6 characters required',
                                  style: AppTypography.monoSm.copyWith(
                                    color: AppColors.onSurfaceVariant
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                NexusButton(
                                  label: 'Establish Identity',
                                  icon: Icons.bolt,
                                  onPressed: _handleRegister,
                                  isLoading: authState.status ==
                                      AuthStatus.loading,
                                  fullWidth: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Login link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already an operator? ',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/login'),
                            child: Text(
                              'Back to Login',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.primaryAction,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      // HUD footer
                      Text(
                        'SYSTEM STATUS: READY  //  ENCRYPTION: AES-256',
                        style: AppTypography.monoSm.copyWith(
                          color:
                              AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.person_add,
            color: AppColors.primaryAction,
            size: 28,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'NEXUS_AI',
          style: AppTypography.headlineMd.copyWith(
            color: AppColors.onSurface,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'REGISTER NEW ENTITY',
          style: AppTypography.label.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _cornerAccent({required bool top, required bool left}) {
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(
        painter: _CornerAccentPainter(
          top: top,
          left: left,
          color: AppColors.primaryAction.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}

class _CornerAccentPainter extends CustomPainter {
  final bool top;
  final bool left;
  final Color color;

  _CornerAccentPainter({
    required this.top,
    required this.left,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();

    if (top && left) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!top && left) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
