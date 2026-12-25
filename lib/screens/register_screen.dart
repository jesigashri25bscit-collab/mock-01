import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validation.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/preserva_brand.dart';
import 'login_screen.dart';
import 'main_shell_screen.dart';

class RegisterScreen extends StatefulWidget {
  static const String routeName = '/register';

  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  String? _formError;
  int _passwordStrength = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    final int strength = Validation.passwordStrength(value);
    if (strength != _passwordStrength || _formError != null) {
      setState(() {
        _passwordStrength = strength;
        _formError = null;
      });
    }
  }

  void _clearFormError() {
    if (_formError != null) {
      setState(() {
        _formError = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _formError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final AuthProvider auth = context.read<AuthProvider>();
    setState(() {
      _isSubmitting = true;
    });

    try {
      await auth.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      _showSnackBar('Account created! Welcome to Preserva.');
      Navigator.of(context).pushNamedAndRemoveUntil(
        MainShellScreen.routeName,
        (Route<dynamic> route) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _formError = error.message;
      });
      _showSnackBar(error.message, isError: true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      const String message =
          'Could not create your account right now. Please try again.';
      setState(() {
        _formError = message;
      });
      _showSnackBar(message, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colors.error : AppColors.forestGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
  }

  IconButton _passwordVisibilityButton({
    required bool obscureText,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: obscureText ? 'Show password' : 'Hide password',
      icon: Icon(
        obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
      onPressed: onPressed,
    );
  }

  Widget _buildPasswordStrengthIndicator(ThemeData theme) {
    if (_passwordController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final (String label, Color color) = switch (_passwordStrength) {
      >= 3 => ('Strong password', AppColors.forestGreen),
      2 => ('Good password', AppColors.antiqueGoldMuted),
      _ => ('Add more characters or numbers', AppColors.terracotta),
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (int i = 1; i <= 3; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i <= _passwordStrength
                          ? color
                          : AppColors.borderLight.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.brightness == Brightness.dark &&
                      color == AppColors.forestGreen
                  ? AppColors.antiqueGold
                  : color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.lg * 2)
                      .clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: PreservaLogo(
                        emblemSize: 68,
                        fontSize: 20,
                        inverted: isDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ArchivalKicker(
                      text: 'Begin Your Ledger',
                      color: AppColors.terracotta,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Create account',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Save heritage guides and record family techniques locally.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ArchivalRule(color: AppColors.antiqueGold),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.forestGreen
                            : AppColors.cream.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: isDark
                              ? AppColors.antiqueGold.withValues(alpha: 0.3)
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (_formError != null) ...<Widget>[
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: colors.error.withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                  border: Border.all(
                                    color: colors.error.withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.error_outline,
                                      size: 18,
                                      color: colors.error,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        _formError!,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: colors.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            AppTextField(
                              label: 'Full Name',
                              controller: _nameController,
                              hint: 'Your full name',
                              icon: Icons.person_outline,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              validator: Validation.name,
                              onChanged: (_) => _clearFormError(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: 'Email',
                              controller: _emailController,
                              hint: 'you@example.com',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: Validation.email,
                              onChanged: (_) => _clearFormError(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: 'Password',
                              controller: _passwordController,
                              hint: 'At least 6 characters',
                              icon: Icons.lock_outline,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.next,
                              obscureText: _obscurePassword,
                              onChanged: _onPasswordChanged,
                              suffixIcon: _passwordVisibilityButton(
                                obscureText: _obscurePassword,
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              validator: Validation.password,
                            ),
                            _buildPasswordStrengthIndicator(theme),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              label: 'Confirm Password',
                              controller: _confirmPasswordController,
                              hint: 'Re-enter your password',
                              icon: Icons.lock_outline,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.done,
                              obscureText: _obscureConfirmPassword,
                              onChanged: (_) => _clearFormError(),
                              onFieldSubmitted: (_) => _submit(),
                              suffixIcon: _passwordVisibilityButton(
                                obscureText: _obscureConfirmPassword,
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                              validator: (String? value) =>
                                  Validation.passwordsMatch(
                                value,
                                _passwordController.text,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: _isSubmitting
                                  ? 'Creating account...'
                                  : 'Sign Up',
                              onPressed: _isSubmitting ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Already have an account? Sign in',
                      variant: AppButtonVariant.text,
                      onPressed: _goToLogin,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
