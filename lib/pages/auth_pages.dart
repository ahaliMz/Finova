import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../services/auth_service.dart';
import '../src/finova_shared.dart';

final _auth = AuthService();

bool _isValidEmail(String value) {
  final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  return regex.hasMatch(value);
}

void _goHome(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

// ══════════════════════════════════════════════════════════════════════
//  Google Sign-In Button (reused in Login + Register)
// ══════════════════════════════════════════════════════════════════════
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({super.key});

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _loading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _loading = true);
    try {
      await _auth.signInWithGoogle();
      if (!mounted) return;
      showFinovaMessage(context, 'Signed in with Google.');
      _goHome(context);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FinovaPressScale(
      onTap: _loading ? null : _handleGoogleSignIn,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: FinovaColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(painter: _GoogleLogoPainter()),
              ),
              const SizedBox(width: 12),
              const Flexible(
                child: Text(
                  'Continue with Google',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: FinovaColors.navy,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Official 4-color Google 'G' vector logo
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final paint = Paint()..style = PaintingStyle.fill;

    // Blue
    paint.color = const Color(0xFF4285F4);
    final blue = Path()
      ..moveTo(23.745, 12.27)
      ..cubicTo(23.745, 11.48, 23.675, 10.73, 23.555, 10.01)
      ..lineTo(12, 10.01)
      ..lineTo(12, 14.77)
      ..lineTo(18.59, 14.77)
      ..cubicTo(18.3, 16.31, 17.43, 17.61, 16.12, 18.49)
      ..lineTo(16.12, 21.59)
      ..lineTo(20.11, 21.59)
      ..cubicTo(22.45, 19.43, 23.745, 16.15, 23.745, 12.27)
      ..close();
    canvas.drawPath(blue, paint);

    // Green
    paint.color = const Color(0xFF34A853);
    final green = Path()
      ..moveTo(12, 24)
      ..cubicTo(15.24, 24, 17.96, 22.92, 19.98, 21.05)
      ..lineTo(16.12, 18.05)
      ..cubicTo(15.05, 18.77, 13.66, 19.23, 12, 19.23)
      ..cubicTo(8.87, 19.23, 6.22, 17.11, 5.27, 14.26)
      ..lineTo(1.14, 14.26)
      ..lineTo(1.14, 17.46)
      ..cubicTo(3.18, 21.52, 7.35, 24, 12, 24)
      ..close();
    canvas.drawPath(green, paint);

    // Yellow
    paint.color = const Color(0xFFFBBC05);
    final yellow = Path()
      ..moveTo(5.27, 14.26)
      ..cubicTo(5.03, 13.54, 4.9, 12.78, 4.9, 12)
      ..cubicTo(4.9, 11.22, 5.03, 10.46, 5.27, 9.74)
      ..lineTo(5.27, 6.54)
      ..lineTo(1.14, 6.54)
      ..cubicTo(0.41, 7.99, 0, 9.94, 0, 12)
      ..cubicTo(0, 14.06, 0.41, 16.01, 1.14, 17.46)
      ..lineTo(4.41, 14.92)
      ..lineTo(5.27, 14.26)
      ..close();
    canvas.drawPath(yellow, paint);

    // Red
    paint.color = const Color(0xFFEA4335);
    final red = Path()
      ..moveTo(12, 4.77)
      ..cubicTo(13.76, 4.77, 15.34, 5.38, 16.58, 6.57)
      ..lineTo(20.08, 3.07)
      ..cubicTo(17.96, 1.09, 15.24, 0, 12, 0)
      ..cubicTo(7.35, 0, 3.18, 2.48, 1.14, 6.54)
      ..lineTo(5.27, 9.74)
      ..cubicTo(6.22, 6.89, 8.87, 4.77, 12, 4.77)
      ..close();
    canvas.drawPath(red, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Divider ──
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: FinovaColors.border.withValues(alpha: 0.6))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text('OR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: FinovaColors.muted.withValues(alpha: 0.7))),
        ),
        Expanded(child: Divider(color: FinovaColors.border.withValues(alpha: 0.6))),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  Login Page
// ══════════════════════════════════════════════════════════════════════
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (!_isValidEmail(email)) {
      showFinovaMessage(context, 'Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      showFinovaMessage(context, 'Password must be at least 6 characters.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.signIn(email: email, password: password);
      if (!mounted) return;
      showFinovaMessage(context, 'Signed in successfully.');
      _goHome(context);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: 'Welcome back',
      subtitle: 'Access your premium financial dashboard',
      showLogo: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const FinovaFadeSlide(delayFactor: 0.0, child: GoogleSignInButton()),
          const SizedBox(height: 16),
          const FinovaFadeSlide(delayFactor: 0.08, child: _OrDivider()),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.14,
            child: FinovaInputField(
              label: 'Email Address',
              hintText: 'name@company.com',
              prefix: const Icon(Iconsax.sms),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
          ),
          const SizedBox(height: 16),
          FinovaFadeSlide(
            delayFactor: 0.20,
            child: FinovaInputField(
              label: 'Password',
              hintText: '••••••••',
              prefix: const Icon(Iconsax.lock_1),
              suffix: GestureDetector(
                onTap: () => setState(() => _obscure = !_obscure),
                child: Icon(_obscure ? Iconsax.eye : Iconsax.eye_slash),
              ),
              controller: _passwordController,
              obscureText: _obscure,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => openPage(context, const ForgotPasswordPage()),
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: 8),
          FinovaFadeSlide(
            delayFactor: 0.26,
            child: FinovaPrimaryButton(
              label: _loading ? 'Signing in...' : 'Sign In',
              icon: Iconsax.login,
              onPressed: _loading ? () {} : _signIn,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              onPressed: () => openPage(context, const RegisterPage()),
              child: const Text('New to Finova? Create an account'),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  Register Page
// ══════════════════════════════════════════════════════════════════════
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _acceptedTerms = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty) {
      showFinovaMessage(context, 'Please enter your full name.');
      return;
    }
    if (!_isValidEmail(email)) {
      showFinovaMessage(context, 'Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      showFinovaMessage(context, 'Password must be at least 6 characters.');
      return;
    }
    if (password != confirmPassword) {
      showFinovaMessage(context, 'Passwords do not match.');
      return;
    }
    if (!_acceptedTerms) {
      showFinovaMessage(context, 'Please accept Terms and Privacy Policy.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.register(name: name, email: email, password: password);
      if (!mounted) return;
      showFinovaMessage(context, 'Account created. A verification email has been sent.');
      _goHome(context);
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: 'Create your account',
      subtitle: 'Secure your financial future with Finova',
      showLogo: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const GoogleSignInButton(),
          const SizedBox(height: 16),
          const _OrDivider(),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Full Name',
            hintText: 'Alex Morgan',
            prefix: const Icon(Iconsax.user),
            controller: _nameController,
          ),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Email Address',
            hintText: 'alex@example.com',
            prefix: const Icon(Iconsax.sms),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Password',
            hintText: 'Create a strong password',
            prefix: const Icon(Iconsax.lock_1),
            suffix: GestureDetector(
              onTap: () => setState(() => _obscure = !_obscure),
              child: Icon(_obscure ? Iconsax.eye : Iconsax.eye_slash),
            ),
            controller: _passwordController,
            obscureText: _obscure,
          ),
          const SizedBox(height: 16),
          FinovaInputField(
            label: 'Confirm Password',
            hintText: 'Repeat your password',
            prefix: const Icon(Iconsax.lock_1),
            controller: _confirmPasswordController,
            obscureText: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _acceptedTerms,
                activeColor: FinovaColors.emerald,
                onChanged: (value) {
                  setState(() => _acceptedTerms = value ?? false);
                },
              ),
              Expanded(
                child: Text(
                  'I agree to the Terms of Service and Privacy Policy.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FinovaPrimaryButton(
            label: _loading ? 'Creating account...' : 'Sign Up',
            icon: Iconsax.user_add,
            onPressed: _loading ? () {} : _signUp,
          ),
          const SizedBox(height: 14),
          const SecurityCard(
            title: 'Your data is safe',
            subtitle: 'Cloud backup, encryption, and a secure authentication path built into the experience.',
            icon: Iconsax.verify,
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
//  Forgot Password Page
// ══════════════════════════════════════════════════════════════════════
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();

    if (!_isValidEmail(email)) {
      showFinovaMessage(context, 'Please enter a valid email address.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.sendPasswordReset(email);
      if (!mounted) return;
      showFinovaMessage(context, 'Password reset link sent to your email.');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showFinovaMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FinovaScaffold(
      title: 'Forgot password',
      subtitle: 'We will send a reset link to your email',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          FinovaInputField(
            label: 'Email Address',
            hintText: 'name@company.com',
            prefix: const Icon(Iconsax.sms),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          FinovaPrimaryButton(
            label: _loading ? 'Sending...' : 'Send Reset Link',
            icon: Iconsax.send_2,
            onPressed: _loading ? () {} : _sendResetLink,
          ),
          const SizedBox(height: 14),
          const SecurityCard(
            title: 'Protected reset flow',
            subtitle: 'Password recovery is routed through a secure verification step.',
            icon: Iconsax.lock_1,
          ),
        ],
      ),
    );
  }
}
