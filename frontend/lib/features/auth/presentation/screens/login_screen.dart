import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../../../core/widgets/neon_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/utils/vibe_snackbar.dart';
import '../../../../core/utils/responsive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLogin = true;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _switchMode(bool toLogin) {
    if (_isLogin == toLogin) return;
    HapticFeedback.lightImpact();
    setState(() => _isLogin = toLogin);
  }

  void _submit() {
    final state = context.read<AuthBloc>().state;
    if (state is AuthLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final phone = _phoneController.text.trim();

    if (email.isEmpty) {
      VibeSnackbar.show(context, message: 'Email is required! 📧', type: SnackBarType.error);
      return;
    }
    if (password.isEmpty) {
      VibeSnackbar.show(context, message: 'Password is required! 🔑', type: SnackBarType.error);
      return;
    }

    if (_isLogin) {
      context.read<AuthBloc>().add(LoginRequested(email, password));
    } else {
      if (phone.isEmpty) {
        VibeSnackbar.show(context, message: 'Phone number is required! 📱', type: SnackBarType.error);
        return;
      }
      context.read<AuthBloc>().add(RegisterRequested(email, password, phone));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return Scaffold(
      body: AnimatedGradientBg(
        child: Stack(
          children: [
            const FloatingFoodParticles(),

            Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 32 : 64,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader()
                          .animate()
                          .scale(
                            begin: const Offset(0.8, 0.8),
                            curve: Curves.easeOutBack,
                            duration: 800.ms,
                          )
                          .fadeIn(duration: 600.ms),

                      SizedBox(height: isMobile ? 24 : 40),
                      GlassContainer(
                            padding: EdgeInsets.all(isMobile ? 20 : 32),
                            child: BlocConsumer<AuthBloc, AuthState>(
                              listener: (context, state) {
                                if (state is AuthSuccess) {
                                  HapticFeedback.heavyImpact();
                                  context.go('/planner');
                                } else if (state is AuthRegistered) {
                                  HapticFeedback.mediumImpact();
                                  VibeSnackbar.show(
                                    context,
                                    message: '🎉 Vibe check passed! Account created.',
                                    type: SnackBarType.success,
                                  );
                                  _switchMode(true);
                                } else if (state is AuthError) {
                                  HapticFeedback.vibrate();
                                  VibeSnackbar.show(
                                    context,
                                    message: '💀 Oops: ${state.message}',
                                    type: SnackBarType.error,
                                  );
                                }
                              },
                              builder: (context, state) {
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildTabSwitcher(),
                                    const SizedBox(height: 32),

                                    _AnimatedField(
                                          controller: _emailController,
                                          label: 'Email',
                                          hint: 'you@vibe.com',
                                          prefixEmoji: '✉️',
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          onSubmitted: (_) => _submit(),
                                        )
                                        .animate()
                                        .fadeIn(delay: 100.ms, duration: 400.ms)
                                        .slideX(
                                          begin: -0.05,
                                          end: 0,
                                          curve: Curves.easeOutBack,
                                        ),

                                    const SizedBox(height: 20),

                                    _AnimatedField(
                                          controller: _passwordController,
                                          label: 'Password',
                                          hint: 'Super secret...',
                                          prefixEmoji: '🔑',
                                          obscureText: !_passwordVisible,
                                          textInputAction: _isLogin ? TextInputAction.done : TextInputAction.next,
                                          onSubmitted: (_) => _submit(),
                                          suffix: IconButton(
                                            splashRadius: 20,
                                            icon: Icon(
                                              _passwordVisible
                                                  ? Icons.visibility_off_rounded
                                                  : Icons.visibility_rounded,
                                              color: AppTheme.textSecondary,
                                              size: 22,
                                            ),
                                            onPressed: () {
                                              HapticFeedback.selectionClick();
                                              setState(
                                                () => _passwordVisible =
                                                    !_passwordVisible,
                                              );
                                            },
                                          ),
                                        )
                                        .animate()
                                        .fadeIn(delay: 200.ms, duration: 400.ms)
                                        .slideX(
                                          begin: -0.05,
                                          end: 0,
                                          curve: Curves.easeOutBack,
                                        ),

                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 400,
                                      ),
                                      curve: Curves.easeOutCubic, // FIXED curve
                                      child: !_isLogin
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                top: 20,
                                              ),
                                              child: _AnimatedField(
                                                controller: _phoneController,
                                                label: 'Phone Number',
                                                hint: 'Hit my line 📱',
                                                prefixEmoji: '💬',
                                                keyboardType:
                                                    TextInputType.phone,
                                                textInputAction: TextInputAction.done,
                                                onSubmitted: (_) => _submit(),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),

                                    const SizedBox(height: 40),

                                    NeonButton(
                                          label: _isLogin
                                              ? 'Let\'s Eat 🚀'
                                              : 'Join the Club ✨',
                                          isLoading: state is AuthLoading,
                                          width: double.infinity,
                                          gradient: _isLogin
                                              ? AppTheme.primaryGradient
                                              : AppTheme.energeticGradient,
                                          onPressed: state is AuthLoading
                                              ? null
                                              : _submit,
                                        )
                                        .animate()
                                        .fadeIn(delay: 300.ms, duration: 400.ms)
                                        .slideY(begin: 0.1),
                                  ],
                                );
                              },
                            ),
                          )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(begin: 0, end: -8, duration: 3.seconds, curve: Curves.easeInOutSine)
                          .animate()
                          .fadeIn(duration: 600.ms, delay: 100.ms)
                          .slideY(
                            begin: 0.1,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutCirc,
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const _InteractiveHeaderEmoji()
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(
              begin: 0,
              end: -12,
              duration: 1500.ms,
              curve: Curves.easeInOutSine,
            )
            .rotate(begin: -0.05, end: 0.05, duration: 2.seconds),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.liquidGradient.createShader(bounds),
          child: Text(
            'GrubPlan',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: Colors.white),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, color: Colors.white.withValues(alpha: 0.3)),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.highlight.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.highlight.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            'Stop asking "What\'s for dinner?" 🍕',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.highlight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: _isLogin ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack, // Align overshoot is safe!
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _switchMode(true),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: _isLogin
                            ? AppTheme.accent
                            : AppTheme.textSecondary,
                        fontWeight: _isLogin
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                      child: const Text('Log In'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _switchMode(false),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: !_isLogin
                            ? AppTheme.accentAlt
                            : AppTheme.textSecondary,
                        fontWeight: !_isLogin
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                      child: const Text('Sign Up'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String prefixEmoji;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _AnimatedField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixEmoji,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  State<_AnimatedField> createState() => _AnimatedFieldState();
}

class _AnimatedFieldState extends State<_AnimatedField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()
      ..addListener(() {
        setState(() => _isFocused = _focusNode.hasFocus);
      });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic, // FIXED curve for shadow safety
      transform: Matrix4.diagonal3Values(_isFocused ? 1.02 : 1.0, _isFocused ? 1.02 : 1.0, 1.0),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AppTheme.highlight.withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              widget.prefixEmoji,
              style: TextStyle(
                fontSize: 20,
                color: _isFocused
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 60),
          suffixIcon: widget.suffix,
        ),
      ),
    );
  }
}

class _InteractiveHeaderEmoji extends StatefulWidget {
  const _InteractiveHeaderEmoji();

  @override
  State<_InteractiveHeaderEmoji> createState() => _InteractiveHeaderEmojiState();
}

class _InteractiveHeaderEmojiState extends State<_InteractiveHeaderEmoji> {
  final List<String> _emojis = ['🍔', '🍕', '🌮', '🥗', '🍦', '🍩', '🍣', '🥞', '🥑', '🍗', '🍟', '🍜', '🍱', '🥐', '🍓', '🍉', '🥨'];
  late String _currentEmoji;
  double _scale = 1.0;
  double _rotation = 0.0;
  bool _hasShuffled = false;

  @override
  void initState() {
    super.initState();
    _currentEmoji = _emojis.first;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        // Calculate distance from center of the catch area (approx 150x150)
        final center = const Offset(75, 75);
        final distance = (event.localPosition - center).distance;
        final proximity = (1.0 - (distance / 100).clamp(0.0, 1.0));
        
        setState(() {
          _scale = 1.0 + (proximity * 0.4);
          _rotation = proximity * 0.1;
          
          if (proximity > 0.8 && !_hasShuffled) {
            _hasShuffled = true;
            _currentEmoji = (List.of(_emojis)..shuffle()).first;
            HapticFeedback.mediumImpact();
          } else if (proximity < 0.2) {
            _hasShuffled = false;
          }
        });
      },
      onExit: (_) => setState(() {
        _scale = 1.0;
        _rotation = 0.0;
      }),
      child: Container(
        width: 150,
        height: 150,
        alignment: Alignment.center,
        color: Colors.transparent, // Catch area
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedRotation(
            turns: _rotation,
            duration: const Duration(milliseconds: 150),
            child: Text(
              _currentEmoji,
              style: const TextStyle(fontSize: 72),
            ),
          ),
        ),
      ),
    );
  }
}
