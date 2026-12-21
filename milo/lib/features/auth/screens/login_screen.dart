import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/features/auth/widgets/otp_field.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';

class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final error = context.select((AuthCubit cubit) => cubit.state.error);

    return Scaffold(
      body: Center(
        child: error == null
            ? const CircularProgressIndicator.adaptive()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: context.read<AuthCubit>().restoreSession,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpControllers = List.generate(
    OtpScreen.length,
    (_) => TextEditingController(),
  );
  final _otpFocusNodes = List.generate(OtpScreen.length, (_) => FocusNode());

  bool _otpSent = false;
  Timer? _resendTimer;
  int _resendSecondsRemaining = 0;

  String get _otp =>
      _otpControllers.map((controller) => controller.text).join();

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canResend = _resendSecondsRemaining == 0;
    final resendCountdown =
        '${(_resendSecondsRemaining ~/ 60).toString().padLeft(2, '0')}:'
        '${(_resendSecondsRemaining % 60).toString().padLeft(2, '0')}';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _otpSent ? 'Check your email' : 'Welcome to Milo',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        _otpSent
                            ? _emailController.text.trim()
                            : 'Sign in or create new account.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 32),

                      if (_otpSent) _buildOtpField() else _buildEmailField(),

                      if (auth.error != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          auth.error!,
                          style: TextStyle(color: colors.error),
                          textAlign: TextAlign.center,
                        ),
                      ],

                      const SizedBox(height: 24),

                      FilledButton(
                        onPressed: auth.isLoading ? null : _submit,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: auth.isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.onPrimary,
                                  ),
                                )
                              : Text(_otpSent ? 'Continue' : 'Send code'),
                        ),
                      ),

                      if (_otpSent) ...[
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: auth.isLoading || !canResend
                              ? null
                              : _resendOtp,
                          child: Text(
                            canResend
                                ? 'Send a new code'
                                : 'Send a new code in $resendCountdown',
                          ),
                        ),
                        TextButton(
                          onPressed: auth.isLoading ? null : _useDifferentEmail,
                          child: const Text('Change email'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      decoration: const InputDecoration(
        labelText: 'Email',
        hintText: 'name@example.com',
        border: UnderlineInputBorder(),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';

        if (email.isEmpty) {
          return 'Enter your email.';
        }

        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
          return 'Enter a valid email address.';
        }

        final localPart = email.split('@').first;
        if (localPart.contains('+')) {
          return 'Please use a valid email, not an alias.';
        }

        return null;
      },
      onFieldSubmitted: (_) => _submit(),
    );
  }

  Widget _buildOtpField() {
    return FormField<String>(
      validator: (_) =>
          _otp.length == OtpScreen.length ? null : 'Enter the 6-digit code.',
      builder: (field) => OtpScreen(
        controllers: _otpControllers,
        focusNodes: _otpFocusNodes,
        errorText: field.errorText,
        onChanged: (code) => field.didChange(code),
        onSubmitted: _submit,
      ),
    );
  }

  void _clearOtp() {
    for (final controller in _otpControllers) {
      controller.clear();
    }
  }

  Future<void> _submit() async {
    final auth = context.read<AuthCubit>();

    if (auth.state.isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_otpSent) {
      final sent = await auth.sendOtp(_emailController.text.trim());

      if (!mounted || !sent) return;

      setState(() => _otpSent = true);
      _startResendTimer();
      return;
    }

    final signedIn = await auth.verifyOtp(
      email: _emailController.text.trim(),
      otp: _otp,
    );

    if (signedIn) {
      TextInput.finishAutofillContext();
    }
  }

  Future<void> _resendOtp() async {
    final auth = context.read<AuthCubit>();

    if (auth.state.isLoading || _resendSecondsRemaining > 0) return;

    final sent = await auth.sendOtp(_emailController.text.trim());

    if (!mounted || !sent) return;

    _clearOtp();
    _startResendTimer();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('A new code is on its way.')));
  }

  void _useDifferentEmail() {
    _resendTimer?.cancel();
    context.read<AuthCubit>().clearError();
    _clearOtp();

    setState(() {
      _otpSent = false;
      _resendSecondsRemaining = 0;
    });
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsRemaining = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_resendSecondsRemaining <= 1) {
          _resendSecondsRemaining = 0;
          timer.cancel();
        } else {
          _resendSecondsRemaining--;
        }
      });
    });
  }
}
