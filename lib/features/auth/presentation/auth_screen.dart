import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/auth_controller.dart';

enum _AuthMode { signup, login }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _mode = _AuthMode.signup;
  var _selectedLanguage = 'en';
  var _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final validationMessage = _validateInput();
    if (validationMessage != null) {
      setState(() {
        _errorMessage = validationMessage;
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final controller = ref.read(authControllerProvider.notifier);
      if (_mode == _AuthMode.signup) {
        await controller.signup(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          preferredLanguage: _selectedLanguage,
        );
      } else {
        await controller.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      if (mounted) {
        context.go('/search');
      }
    } catch (error) {
      setState(() {
        _errorMessage = _localizedError(error.toString());
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String? _validateInput() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final isKo = _selectedLanguage == 'ko';

    if (email.isEmpty || !email.contains('@')) {
      return isKo
          ? '\uC720\uD6A8\uD55C \uC774\uBA54\uC77C\uC744 \uC785\uB825\uD574\uC8FC\uC138\uC694.'
          : 'Enter a valid email address.';
    }

    if (password.length < 8) {
      return isKo
          ? '\uBE44\uBC00\uBC88\uD638\uB294 8\uC790 \uC774\uC0C1\uC774\uC5B4\uC57C \uD569\uB2C8\uB2E4.'
          : 'Password must be at least 8 characters.';
    }

    return null;
  }

  String _localizedError(String message) {
    if (_selectedLanguage != 'ko') {
      return message;
    }
    if (message.contains('Password must be at least 8 characters')) {
      return '\uBE44\uBC00\uBC88\uD638\uB294 8\uC790 \uC774\uC0C1\uC774\uC5B4\uC57C \uD569\uB2C8\uB2E4.';
    }
    if (message.contains('Enter a valid email address')) {
      return '\uC720\uD6A8\uD55C \uC774\uBA54\uC77C\uC744 \uC785\uB825\uD574\uC8FC\uC138\uC694.';
    }
    if (message.contains('email already registered')) {
      return '\uC774\uBBF8 \uAC00\uC785\uB41C \uC774\uBA54\uC77C\uC785\uB2C8\uB2E4.';
    }
    if (message.contains('invalid email or password')) {
      return '\uC774\uBA54\uC77C \uB610\uB294 \uBE44\uBC00\uBC88\uD638\uAC00 \uC62C\uBC14\uB974\uC9C0 \uC54A\uC2B5\uB2C8\uB2E4.';
    }
    return message;
  }

  Future<void> _updateLanguage(String language) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).updateLanguage(language);
      setState(() {
        _selectedLanguage = language;
        _successMessage = language == 'ko'
            ? '\uC5B8\uC5B4 \uC124\uC815\uC774 \uD55C\uAD6D\uC5B4\uB85C \uC800\uC7A5\uB418\uC5C8\uC2B5\uB2C8\uB2E4.'
            : 'Language saved as English.';
      });
    } catch (error) {
      setState(() {
        _errorMessage = _localizedError(error.toString());
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final session = authState.session;

    if (session != null) {
      return _AccountSettingsView(
        email: session.user.email,
        language: authState.language,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        successMessage: _successMessage,
        onLanguageChanged: _updateLanguage,
        onLogout: () {
          ref.read(authControllerProvider.notifier).logout();
          setState(() {
            _errorMessage = null;
            _successMessage = null;
          });
        },
      );
    }

    return _AuthFormView(
      mode: _mode,
      selectedLanguage: _selectedLanguage,
      emailController: _emailController,
      passwordController: _passwordController,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onModeChanged: (mode) {
        setState(() {
          _mode = mode;
          _errorMessage = null;
          _successMessage = null;
        });
      },
      onLanguageChanged: (language) {
        setState(() {
          _selectedLanguage = language;
          _errorMessage = null;
          _successMessage = null;
        });
      },
      onSubmit: _submit,
      onContinueAsGuest: () {
        ref
            .read(authControllerProvider.notifier)
            .continueAsGuest(_selectedLanguage);
        context.go('/search');
      },
    );
  }
}

class _AuthFormView extends StatelessWidget {
  const _AuthFormView({
    required this.mode,
    required this.selectedLanguage,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.errorMessage,
    required this.onModeChanged,
    required this.onLanguageChanged,
    required this.onSubmit,
    required this.onContinueAsGuest,
  });

  final _AuthMode mode;
  final String selectedLanguage;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<_AuthMode> onModeChanged;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onSubmit;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSignup = mode == _AuthMode.signup;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BrandMark(),
              const SizedBox(height: 20),
              Text(
                'Hey Doctor',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create an account and save Korean or English as your app language.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              SegmentedButton<_AuthMode>(
                segments: const [
                  ButtonSegment(
                    value: _AuthMode.signup,
                    icon: Icon(Icons.person_add_alt_outlined),
                    label: Text('Sign up'),
                  ),
                  ButtonSegment(
                    value: _AuthMode.login,
                    icon: Icon(Icons.login_outlined),
                    label: Text('Log in'),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: isLoading
                    ? null
                    : (selection) => onModeChanged(selection.first),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSignup ? 'Create account' : 'Welcome back',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          helperText: selectedLanguage == 'ko'
                              ? '\uBE44\uBC00\uBC88\uD638\uB294 8\uC790 \uC774\uC0C1'
                              : 'At least 8 characters',
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                      ),
                      if (isSignup) ...[
                        const SizedBox(height: 12),
                        _LanguageDropdown(
                          value: selectedLanguage,
                          enabled: !isLoading,
                          onChanged: onLanguageChanged,
                        ),
                      ],
                      if (errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _StatusText(message: errorMessage!, isError: true),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: isLoading ? null : onSubmit,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(isSignup
                                  ? Icons.person_add_alt_outlined
                                  : Icons.login_outlined),
                          label: Text(isSignup ? 'Create account' : 'Log in'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: isLoading ? null : onContinueAsGuest,
                  icon: const Icon(Icons.arrow_forward_outlined),
                  label: const Text('Continue as guest'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountSettingsView extends StatelessWidget {
  const _AccountSettingsView({
    required this.email,
    required this.language,
    required this.isLoading,
    required this.errorMessage,
    required this.successMessage,
    required this.onLanguageChanged,
    required this.onLogout,
  });

  final String email;
  final String language;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/search'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BrandMark(),
              const SizedBox(height: 18),
              Text(
                email,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Language',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'en',
                            icon: Icon(Icons.language_outlined),
                            label: Text('English'),
                          ),
                          ButtonSegment(
                            value: 'ko',
                            icon: Icon(Icons.translate_outlined),
                            label: Text('\uD55C\uAD6D\uC5B4'),
                          ),
                        ],
                        selected: {language},
                        onSelectionChanged: isLoading
                            ? null
                            : (selection) => onLanguageChanged(selection.first),
                      ),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _StatusText(message: errorMessage!, isError: true),
                      ],
                      if (successMessage != null) ...[
                        const SizedBox(height: 12),
                        _StatusText(message: successMessage!, isError: false),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : onLogout,
                  icon: const Icon(Icons.logout_outlined),
                  label: const Text('Log out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: const [
        DropdownMenuItem(value: 'en', child: Text('English')),
        DropdownMenuItem(value: 'ko', child: Text('\uD55C\uAD6D\uC5B4')),
      ],
      onChanged: enabled
          ? (value) {
              if (value != null) {
                onChanged(value);
              }
            }
          : null,
      decoration: const InputDecoration(
        labelText: 'Language',
        prefixIcon: Icon(Icons.translate_outlined),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF00A896),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.local_hospital_outlined,
        color: Colors.white,
        size: 34,
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isError ? const Color(0xFFB42318) : const Color(0xFF027A48),
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
