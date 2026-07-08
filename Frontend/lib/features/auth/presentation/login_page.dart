import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/nexus_button.dart';
import '../../../shared/widgets/nexus_input.dart';
import '../providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  Offset _mousePosition = Offset.zero;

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
    _emailController.dispose();
    _passwordController.dispose();
    _scanlineController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authProvider.notifier).login(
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
      body: MouseRegion(
        onHover: (event) {
          setState(() => _mousePosition = event.localPosition);
        },
        child: Stack(
          children: [
            // Grid background
            CustomPaint(
              size: size,
              painter: _GridPainter(),
            ),
            // Mouse-follow glow
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(
                        (_mousePosition.dx / size.width) * 2 - 1,
                        (_mousePosition.dy / size.height) * 2 - 1,
                      ),
                      radius: 0.5,
                      colors: [
                        AppColors.primaryAction.withValues(alpha: 0.06),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Scanline animation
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
            // Login card
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Brand header
                        _buildBrandHeader(),
                        const SizedBox(height: 40),
                        // Login card
                        Container(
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
                                'Initialize Connection',
                                style: AppTypography.headlineSm.copyWith(
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Enter credentials to access the terminal',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Error message
                              if (authState.status == AuthStatus.error)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorContainer.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: AppColors.error.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Text(
                                    authState.error ?? 'Authentication failed',
                                    style: AppTypography.monoSm.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                              NexusInput(
                                label: 'Identifier Name',
                                hint: 'operator@nexus.ai',
                                controller: _emailController,
                                prefixIcon: Icons.alternate_email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Required';
                                  if (!v.contains('@')) return 'Invalid email';
                                  return null;
                                },
                                onSubmitted: (_) => _handleLogin(),
                              ),
                              const SizedBox(height: 20),
                              NexusInput(
                                label: 'Access Key',
                                hint: '••••••••••',
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                prefixIcon: Icons.key,
                                suffixIcon: _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                onSuffixTap: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Required';
                                  if (v.length < 6) return 'Min 6 characters';
                                  return null;
                                },
                                onSubmitted: (_) => _handleLogin(),
                              ),
                              const SizedBox(height: 28),
                              NexusButton(
                                label: 'Initialize Access',
                                icon: Icons.bolt,
                                onPressed: _handleLogin,
                                isLoading:
                                    authState.status == AuthStatus.loading,
                                fullWidth: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Register link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'First-time operator? ',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.go('/register'),
                              child: Text(
                                'Create Account',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.primaryAction,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        // System footer
                        _buildSystemFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
            Icons.bolt,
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
          'ORCHESTRATION TERMINAL',
          style: AppTypography.label.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildSystemFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'SYS_OK',
          style: AppTypography.monoSm.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
        _dot(),
        Text(
          'NODE_04',
          style: AppTypography.monoSm.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
        _dot(),
        Text(
          'V4.2.0-STABLE',
          style: AppTypography.monoSm.copyWith(
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _dot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        '·',
        style: TextStyle(
          color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.3)
      ..strokeWidth = 0.5;

    const gridSize = 40.0;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Radial fade mask
    final maskPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          AppColors.background.withValues(alpha: 0.8),
          AppColors.background,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: size.width,
          height: size.height,
        ),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      maskPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
