import 'dart:async';

import 'package:longyunvpn/enum/enum.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:longyunvpn/views/captcha_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpPage extends ConsumerStatefulWidget {
  final VoidCallback onBack;

  const SignUpPage({super.key, required this.onBack});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _inviteCodeController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToPolicies = false;
  String? _submitError;

  XboardCommConfig? _config;
  bool _isLoadingConfig = true;
  String? _configError;

  bool _isSendingCode = false;
  bool _submitting = false;
  String? _sendCodeError;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final config = await xboardApi.getCommConfig();
      // Backing out of signup while this is in flight disposes the state, and
      // setState on a disposed State throws.
      if (!mounted) return;
      setState(() {
        _config = config;
        _isLoadingConfig = false;
      });
    } catch (e) {
      // Log it as well as showing it. Without the config the form does not know
      // whether a verification code is required, so a failure here is the
      // difference between a registration that can succeed and one the panel
      // will refuse — worth a line in the log, not just a banner that is gone
      // as soon as the screen is.
      commonPrint.log(
        'signup config failed to load: $e',
        logLevel: LogLevel.error,
      );
      if (!mounted) return;
      setState(() {
        _configError = e.toString();
        _isLoadingConfig = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailCodeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _inviteCodeController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final l = context.appLocalizations;
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l.emailRequired;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) return l.emailInvalid;
    final whitelist = _config?.emailWhitelistSuffix ?? const [];
    if (whitelist.isNotEmpty) {
      final domain = email.split('@').last.toLowerCase();
      final allowed = whitelist.any((w) => w.trim().toLowerCase() == domain);
      if (!allowed) {
        return l.emailDomainNotAllowed(whitelist.join(', '));
      }
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final l = context.appLocalizations;
    if (value == null || value.isEmpty) return l.passwordRequired;
    if (value.length < 8) return l.passwordTooShort;
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) {
      return context.appLocalizations.passwordsDoNotMatch;
    }
    return null;
  }

  String? _validateEmailCode(String? value) {
    if (_config?.isEmailVerify != true) return null;
    if (value == null || value.trim().isEmpty) {
      return context.appLocalizations.verificationCodeRequired;
    }
    return null;
  }

  Future<void> _handleSendCode() async {
    if (_isSendingCode || _cooldownSeconds > 0) return;
    final emailError = _validateEmail(_emailController.text);
    if (emailError != null) {
      setState(() => _sendCodeError = emailError);
      return;
    }
    String? captchaToken;
    var captchaField = 'recaptcha_data';
    if (_config?.isCaptcha == true) {
      captchaField = _config!.captchaRequestField;
      captchaToken = await showCaptchaChallengeDialog(
        context,
        config: _config!,
      );
      if (captchaToken == null || !mounted) return;
    }
    setState(() {
      _isSendingCode = true;
      _sendCodeError = null;
    });
    try {
      await xboardApi.sendEmailVerifyCode(
        _emailController.text.trim(),
        captchaField: captchaField,
        captchaToken: captchaToken,
      );
      // Backing out while the code is being sent disposes this state, and
      // setState on a disposed State throws.
      if (mounted) _startCooldown();
    } catch (e) {
      commonPrint.log(
        'send verification code failed: $e',
        logLevel: LogLevel.warning,
      );
      if (mounted) setState(() => _sendCodeError = e.toString());
    } finally {
      if (mounted) setState(() => _isSendingCode = false);
    }
  }

  void _startCooldown() {
    setState(() => _cooldownSeconds = 60);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  Future<void> _handleSignUp() async {
    if (_submitting || ref.read(authProvider).isLoading) return;
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreedToPolicies) {
      setState(() {
        _submitError = context.appLocalizations.pleaseAgreeToPolicies;
      });
      return;
    }

    _submitting = true;
    try {
      String? captchaToken;
      var captchaField = 'recaptcha_data';
      if (_config?.isCaptcha == true) {
        captchaField = _config!.captchaRequestField;
        captchaToken = await showCaptchaChallengeDialog(
          context,
          config: _config!,
        );
        if (captchaToken == null || !mounted) return;
      }

      // On success, AuthGate reacts to the auth state change and swaps to
      // HomePage automatically — no navigation needed here.
      await ref
          .read(authProvider.notifier)
          .register(
            _emailController.text.trim(),
            _passwordController.text,
            emailCode: _emailCodeController.text.trim(),
            inviteCode: _inviteCodeController.text.trim(),
            captchaField: captchaField,
            captchaToken: captchaToken,
          );
    } finally {
      if (mounted) {
        _submitting = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final authState = ref.watch(authProvider);
    final showInviteCode = _config != null;
    final requiresInviteCode = _config?.isInviteForce == true;
    final requiresEmailCode = _config?.isEmailVerify == true;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        flexibleSpace: hasInlineWindowControls
            ? const WindowDragArea(child: SizedBox.expand())
            : null,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: _isLoadingConfig
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Image.asset(
                              'assets/images/icon.png',
                              width: 68,
                              height: 68,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            appName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            context.appLocalizations.signUp,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (_configError != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    context.appLocalizations.signupConfigError(
                                      _configError!,
                                    ),
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _configError = null;
                                      _isLoadingConfig = true;
                                    });
                                    _loadConfig();
                                  },
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: Text(context.appLocalizations.retry),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                            decoration: InputDecoration(
                              labelText: context.appLocalizations.email,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          if (requiresEmailCode) ...[
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _emailCodeController,
                                    keyboardType: TextInputType.number,
                                    validator: _validateEmailCode,
                                    decoration: InputDecoration(
                                      labelText: context
                                          .appLocalizations
                                          .verificationCode,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 56,
                                  child: OutlinedButton(
                                    onPressed:
                                        (_isSendingCode || _cooldownSeconds > 0)
                                        ? null
                                        : _handleSendCode,
                                    child: _isSendingCode
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            _cooldownSeconds > 0
                                                ? '${_cooldownSeconds}s'
                                                : context
                                                      .appLocalizations
                                                      .sendCode,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            if (_sendCodeError != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                _sendCodeError!,
                                style: TextStyle(
                                  color: colorScheme.error,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            validator: _validatePassword,
                            decoration: InputDecoration(
                              labelText: context.appLocalizations.password,
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            validator: _validateConfirmPassword,
                            decoration: InputDecoration(
                              labelText:
                                  context.appLocalizations.confirmPassword,
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(
                                    () => _obscureConfirmPassword =
                                        !_obscureConfirmPassword,
                                  );
                                },
                              ),
                            ),
                          ),
                          if (showInviteCode) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _inviteCodeController,
                              onFieldSubmitted: (_) => _handleSignUp(),
                              validator: requiresInviteCode
                                  ? (value) => (value == null || value.isEmpty)
                                        ? context
                                              .appLocalizations
                                              .invitationCodeRequired
                                        : null
                                  : null,
                              decoration: InputDecoration(
                                labelText: requiresInviteCode
                                    ? context.appLocalizations.invitationCode
                                    : context
                                          .appLocalizations
                                          .invitationCodeOptional,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          _PolicyAgreementRow(
                            agreed: _agreedToPolicies,
                            onChanged: (value) {
                              setState(() {
                                _agreedToPolicies = value;
                                if (_agreedToPolicies &&
                                    _submitError ==
                                        context
                                            .appLocalizations
                                            .pleaseAgreeToPolicies) {
                                  _submitError = null;
                                }
                              });
                            },
                          ),
                          if (_submitError != null ||
                              authState.error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _submitError ?? authState.error!,
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: authState.isLoading
                                ? null
                                : _handleSignUp,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: authState.isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(context.appLocalizations.signUp),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: widget.onBack,
                            child: Text(
                              context.appLocalizations.alreadyHaveAccountSignIn,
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

class _PolicyAgreementRow extends StatelessWidget {
  final bool agreed;
  final ValueChanged<bool> onChanged;

  const _PolicyAgreementRow({
    required this.agreed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final theme = Theme.of(context);
    final linkStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
    );
    final plainStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: agreed,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: (value) => onChanged(value ?? false),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 2,
            children: [
              GestureDetector(
                onTap: () => onChanged(!agreed),
                child: Text(l.agreeToPoliciesLabel, style: plainStyle),
              ),
              InkWell(
                onTap: () => globalState.openUrl(appTermsOfServiceUrl),
                child: Text(l.termsOfService, style: linkStyle),
              ),
              Text(l.andWord, style: plainStyle),
              InkWell(
                onTap: () => globalState.openUrl(appPrivacyPolicyUrl),
                child: Text(l.privacyPolicy, style: linkStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
