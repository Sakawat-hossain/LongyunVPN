import 'package:longyunvpn/common/common.dart';
import 'package:longyunvpn/manager/window_manager.dart';
import 'package:longyunvpn/providers/providers.dart';
import 'package:longyunvpn/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginPage extends ConsumerStatefulWidget {
  final VoidCallback onSignUp;
  final VoidCallback onForgotPassword;

  const LoginPage({
    super.key,
    required this.onSignUp,
    required this.onForgotPassword,
  });

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _emailError;

  /// Whether to keep the session after the app closes. On by default, which is
  /// what the app has always done - unchecking is opting out, not in.
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildRememberMe(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: _rememberMe,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: (value) => setState(() => _rememberMe = value ?? true),
        ),
        // The label is part of the control: a checkbox you can only hit on the
        // box itself is a small target and reads as decoration beside its own
        // text.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _rememberMe = !_rememberMe),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Text(
              context.appLocalizations.rememberMe,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForgotPassword(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: widget.onForgotPassword,
      child: Text(context.appLocalizations.forgotPassword),
    );
  }

  Future<void> _handleLogin() async {
    if (ref.read(authProvider).isLoading) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      return;
    }
    // Catch a malformed address before a round-trip to the panel (same rule as
    // the sign-up form).
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _emailError = context.appLocalizations.emailInvalid);
      return;
    }
    await ref
        .read(authProvider.notifier)
        .login(email, password, remember: _rememberMe);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: 88,
                      height: 88,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    context.appLocalizations.signIn,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: context.appLocalizations.email,
                      border: const OutlineInputBorder(),
                      errorText: _emailError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    onSubmitted: (_) => _handleLogin(),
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
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                  ),
                  // The option on the left, the escape hatch on the right.
                  //
                  // A Wrap, not a Row, and not a width threshold either. The
                  // first attempt put the label in a Flexible beside a Spacer -
                  // both flex, so they split the free space and the label was
                  // given less room than the word "Remember", which it broke in
                  // half. The second guessed a pixel width to stack at and
                  // overflowed by 78 at the widths it guessed wrong about.
                  //
                  // Wrap cannot overflow: the two sit side by side when they
                  // fit and the second drops to its own line when they do not,
                  // whatever the font, text size or translation. "Forgot
                  // password?" is a good deal longer in Russian.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 4,
                    children: [
                      _buildRememberMe(context),
                      _buildForgotPassword(context),
                    ],
                  ),
                  if (authState.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      authState.error!,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: authState.isLoading ? null : _handleLogin,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: authState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.appLocalizations.logIn),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: widget.onSignUp,
                    child: Text(context.appLocalizations.noAccountSignUp),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () =>
                            globalState.openUrl(appPrivacyPolicyUrl),
                        child: Text(
                          context.appLocalizations.privacyPolicy,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                              ),
                        ),
                      ),
                      Text(
                        '·',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () =>
                            globalState.openUrl(appTermsOfServiceUrl),
                        child: Text(
                          context.appLocalizations.termsOfService,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
          if (hasInlineWindowControls)
            const Positioned(
              top: 0,
              left: 0,
              right: kWindowControlsWidth,
              height: kWindowCaptionHeight,
              child: WindowDragArea(child: SizedBox.expand()),
            ),
        ],
      ),
    );
  }
}
