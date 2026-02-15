import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error_parser.dart';
import '../../../core/network/connection_error_message.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_api.dart';

const String _logoAsset = 'assets/LOGO.png';

// Login screen brand colors (light/dark)
const Color _deepPurple = Color(0xFF6D28D9);
const Color _softViolet = Color(0xFF8B5CF6);
const Color _gradientStart = Color(0xFF7C3AED);
const Color _gradientEnd = Color(0xFF5B21B6);

const Color _lightBgStart = Color(0xFFF8FAFC);
const Color _lightBgEnd = Color(0xFFEDE9FE);
const Color _lightCard = Color(0xFFFFFFFF);
const Color _lightTextPrimary = Color(0xFF111827);
const Color _lightTextSecondary = Color(0xFF6B7280);

const Color _darkBg = Color(0xFF0F172A);
const Color _darkCard = Color(0xFF1E1B2E);
const Color _darkTextPrimary = Color(0xFFF3F4F6);
const Color _darkTextSecondary = Color(0xFF9CA3AF);

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.tokenStorage,
    required this.refreshListenable,
    this.showLoggedOutSnackBar = false,
  });

  final TokenStorage tokenStorage;
  final Listenable refreshListenable;
  final bool showLoggedOutSnackBar;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _error;
  bool _loading = false;
  bool _logoVisible = false;
  bool _cardVisible = false;
  bool _buttonVisible = false;

  late final AuthApi _authApi;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _authApi = AuthApi(tokenStorage: widget.tokenStorage);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    if (widget.showLoggedOutSnackBar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged out')),
          );
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _logoVisible = true);
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _cardVisible = true);
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _buttonVisible = true);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _error = null);
      _triggerShake();
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });

    try {
      final response = await _authApi.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await widget.tokenStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        tokenType: response.tokenType,
      );
      if (mounted) {
        (widget.refreshListenable as ValueNotifier<int>).value++;
        context.go('/home');
      }
    } on DioException catch (e) {
      if (mounted) {
        if (kDebugMode) debugPrint('Login DioException: $e');
        final isConnectionError = e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout;
        setState(() {
          _error = isConnectionError
              ? connectionErrorMessage()
              : ApiErrorParser.fromDioException(e);
          _loading = false;
        });
        _triggerShake();
      }
    } on Exception catch (e) {
      if (mounted) {
        if (kDebugMode) debugPrint('Login Exception: $e');
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
        _triggerShake();
      }
    } catch (e) {
      if (mounted) {
        if (kDebugMode) debugPrint('Login error: $e');
        setState(() {
          _error = e.toString();
          _loading = false;
        });
        _triggerShake();
      }
    }

    if (mounted && _loading) {
      setState(() => _loading = false);
    }
  }

  void _triggerShake() {
    _shakeController.forward(from: 0);
    _shakeController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final bgGradient = isDark
        ? null
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_lightBgStart, _lightBgEnd],
          );
    final bgColor = isDark ? _darkBg : null;
    final cardColor = isDark ? _darkCard : _lightCard;
    final textPrimary = isDark ? _darkTextPrimary : _lightTextPrimary;
    final textSecondary = isDark ? _darkTextSecondary : _lightTextSecondary;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          gradient: bgGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 32,
                bottom: MediaQuery.of(context).viewPadding.bottom + 32,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedOpacity(
                      opacity: _logoVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      child: AnimatedSlide(
                        offset: _logoVisible ? Offset.zero : const Offset(0, 0.12),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        child: AnimatedScale(
                          scale: _logoVisible ? 1.0 : 0.95,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          child: _LoginLogo(isDark: isDark),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Drive',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Premium Car Rental Experience',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),
                    AnimatedOpacity(
                      opacity: _cardVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      child: AnimatedSlide(
                        offset: _cardVisible ? Offset.zero : const Offset(0, 0.15),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        child: _LoginCard(
                          formKey: _formKey,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          error: _error,
                          loading: _loading,
                          cardColor: cardColor,
                          isDark: isDark,
                          colorScheme: colorScheme,
                          onLogin: _login,
                          shakeAnimation: _shakeController,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AnimatedOpacity(
                      opacity: _buttonVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Center(
                        child: TextButton(
                          onPressed: () => context.go('/register'),
                          child: Text(
                            'Create account',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginLogo extends StatelessWidget {
  const _LoginLogo({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    const width = 160.0;
    const height = 80.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _softViolet.withValues(alpha: isDark ? 0.2 : 0.12),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              _logoAsset,
              width: width,
              height: height,
              fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.directions_car_rounded,
              size: 64,
              color: _softViolet,
            ),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _softViolet.withValues(alpha: isDark ? 0.08 : 0.05),
                        Colors.transparent,
                        _deepPurple.withValues(alpha: isDark ? 0.06 : 0.04),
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
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.error,
    required this.loading,
    required this.cardColor,
    required this.isDark,
    required this.colorScheme,
    required this.onLogin,
    required this.shakeAnimation,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String? error;
  final bool loading;
  final Color cardColor;
  final bool isDark;
  final ColorScheme colorScheme;
  final VoidCallback onLogin;
  final AnimationController shakeAnimation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shakeAnimation,
      builder: (context, child) {
        final offset = _shakeCurve(shakeAnimation.value);
        return Transform.translate(
          offset: Offset(offset * 8, 0),
          child: child,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: _deepPurple.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: colorScheme.onErrorContainer,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'you@example.com',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      size: 22,
                      color: colorScheme.primary.withValues(alpha: 0.8),
                    ),
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.02),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: colorScheme.outline.withValues(alpha: 0.5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: colorScheme.error),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      size: 22,
                      color: colorScheme.primary.withValues(alpha: 0.8),
                    ),
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.02),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: colorScheme.outline.withValues(alpha: 0.5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: colorScheme.error),
                    ),
                  ),
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter password';
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                _LoginButton(
                  loading: loading,
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      onLogin();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static double _shakeCurve(double t) {
    if (t < 0.2) return 1 - (t / 0.2) * 2;
    if (t < 0.4) return -1 + ((t - 0.2) / 0.2) * 2;
    if (t < 0.6) return 1 - ((t - 0.4) / 0.2) * 2;
    if (t < 0.8) return -1 + ((t - 0.6) / 0.2) * 2;
    return (t - 0.8) / 0.2;
  }
}

class _LoginButton extends StatefulWidget {
  const _LoginButton({
    required this.loading,
    required this.onPressed,
  });

  final bool loading;
  final VoidCallback onPressed;

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_gradientStart, _gradientEnd],
            ),
            boxShadow: [
              BoxShadow(
                color: _gradientStart.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.loading ? null : () => widget.onPressed(),
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: widget.loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Login',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
