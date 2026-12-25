import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validation.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/preserva_brand.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  static const String routeName = '/forgot-password';

  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isProcessing = false;
  bool _emailVerified = false;
  bool _resetComplete = false;
  String? _verifiedEmail;
  String? _errorMessage;
  String? _successMessage;
  int _passwordStrength = 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _clearMessages() {
    if (_errorMessage != null || _successMessage != null) {
      setState(() {
        _errorMessage = null;
        _successMessage = null;
      });
    }
  }

  Future<void> _requestReset() async {
    if (_isProcessing) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (!_emailFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final String verifiedEmail = await context
          .read<AuthProvider>()
          .requestPasswordReset(_emailController.text.trim());
      if (!mounted) {
        return;
      }
      setState(() {
        _emailVerified = true;
        _verifiedEmail = verifiedEmail;
        _successMessage =
            'Reset request approved for $verifiedEmail. Enter a new password below to finish updating your account.';
      });
      _showSnackBar('Reset request verified.');
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
      _showSnackBar(error.message, isError: true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      const String message =
          'Could not process your request right now. Please try again.';
      setState(() {
        _errorMessage = message;
      });
      _showSnackBar(message, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _updatePassword() async {
    if (_isProcessing || _verifiedEmail == null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
    });

    if (!_resetFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      await context.read<AuthProvider>().resetPassword(
            email: _verifiedEmail!,
            newPassword: _newPasswordController.text,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _resetComplete = true;
        _successMessage =
            'Your password has been updated. You can now sign in with your new password.';
      });
      _showSnackBar('Password updated successfully.');
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
      _showSnackBar(error.message, isError: true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      const String message =
          'Could not update your password right now. Please try again.';
      setState(() {
        _errorMessage = message;
      });
      _showSnackBar(message, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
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

  void _backToLogin() {
    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
  }

  Widget _buildBanner({
    required String message,
    required Color color,
    required IconData icon,
    required ThemeData theme,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator(ThemeData theme) {
    if (_newPasswordController.text.isEmpty) {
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
        title: const Text('Forgot Password'),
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
                        emblemSize: 72,
                        fontSize: 21,
                        inverted: isDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ArchivalKicker(
                      text: _resetComplete
                          ? 'Access Restored'
                          : _emailVerified
                              ? 'Step 2 of 2'
                              : 'Account Recovery',
                      color: AppColors.terracotta,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _resetComplete
                          ? 'Password updated'
                          : _emailVerified
                              ? 'Set a new password'
                              : 'Reset your password',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _resetComplete
                          ? 'Your local Preserva credentials have been securely updated.'
                          : _emailVerified
                              ? 'Choose a new password for ${_verifiedEmail ?? 'your account'}.'
                              : 'Enter your registered email address to request a password reset.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ArchivalRule(color: AppColors.antiqueGold),
                    const SizedBox(height: AppSpacing.xl),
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
                      child: _resetComplete
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                const Center(
                                  child: CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppColors.forestGreen,
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 32,
                                      color: AppColors.antiqueGold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (_successMessage != null)
                                  Text(
                                    _successMessage!,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                const SizedBox(height: AppSpacing.lg),
                                AppButton(
                                  label: 'Back to Sign In',
                                  onPressed: _backToLogin,
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (_errorMessage != null)
                                  _buildBanner(
                                    message: _errorMessage!,
                                    color: colors.error,
                                    icon: Icons.error_outline,
                                    theme: theme,
                                  ),
                                if (_successMessage != null)
                                  _buildBanner(
                                    message: _successMessage!,
                                    color: isDark
                                        ? AppColors.antiqueGold
                                        : AppColors.forestGreen,
                                    icon: Icons.check_circle_outline,
                                    theme: theme,
                                  ),
                                if (!_emailVerified)
                                  Form(
                                    key: _emailFormKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        AppTextField(
                                          label: 'Registered Email',
                                          controller: _emailController,
                                          hint: 'you@example.com',
                                          icon: Icons.email_outlined,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.done,
                                          validator: Validation.email,
                                          onChanged: (_) => _clearMessages(),
                                          onFieldSubmitted: (_) =>
                                              _requestReset(),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        AppButton(
                                          label: _isProcessing
                                              ? 'Sending request...'
                                              : 'Request Reset',
                                          onPressed: _isProcessing
                                              ? null
                                              : _requestReset,
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Form(
                                    key: _resetFormKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        AppTextField(
                                          label: 'New Password',
                                          controller: _newPasswordController,
                                          hint: 'At least 6 characters',
                                          icon: Icons.lock_outline,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.next,
                                          validator: Validation.password,
                                          onChanged: (String value) {
                                            final int strength =
                                                Validation.passwordStrength(
                                              value,
                                            );
                                            if (strength != _passwordStrength ||
                                                _errorMessage != null) {
                                              setState(() {
                                                _passwordStrength = strength;
                                                _errorMessage = null;
                                              });
                                            }
                                          },
                                          suffixIcon: IconButton(
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                          ),
                                        ),
                                        _buildPasswordStrengthIndicator(theme),
                                        const SizedBox(height: AppSpacing.md),
                                        AppTextField(
                                          label: 'Confirm New Password',
                                          controller:
                                              _confirmPasswordController,
                                          hint: 'Re-enter your new password',
                                          icon: Icons.lock_outline,
                                          obscureText: _obscureConfirm,
                                          textInputAction: TextInputAction.done,
                                          validator: (String? value) =>
                                              Validation.passwordsMatch(
                                            value,
                                            _newPasswordController.text,
                                          ),
                                          onChanged: (_) => _clearMessages(),
                                          onFieldSubmitted: (_) =>
                                              _updatePassword(),
                                          suffixIcon: IconButton(
                                            tooltip: _obscureConfirm
                                                ? 'Show password'
                                                : 'Hide password',
                                            icon: Icon(
                                              _obscureConfirm
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _obscureConfirm =
                                                    !_obscureConfirm;
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        AppButton(
                                          label: _isProcessing
                                              ? 'Updating...'
                                              : 'Update Password',
                                          onPressed: _isProcessing
                                              ? null
                                              : _updatePassword,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (!_resetComplete)
                      AppButton(
                        label: 'Back to Sign In',
                        variant: AppButtonVariant.text,
                        onPressed: _backToLogin,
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
