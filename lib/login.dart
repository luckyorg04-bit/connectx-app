import 'package:connectx/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'services/notification_service.dart';
import 'services/database_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({Key? key}) : super(key: key);

  @override
  AuthPageState createState() => AuthPageState();
}

class AuthPageState extends State<AuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget fieldLabel(String value) => Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(value, style: TextStyle(
        color: colors.onSurfaceVariant,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      )),
    );

    InputDecoration inputDecoration(String hint, IconData icon, {Widget? suffix}) {
      return InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: isDark ? const Color(0xFF1D2A31) : const Color(0xFFF4F7F8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.outlineVariant.withOpacity(.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101B21) : const Color(0xFFF1F6F6),
      body: Stack(
        children: [
          Positioned(
            top: -110,
            left: -70,
            right: -70,
            child: Container(
              height: 330,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF087F83), Color(0xFF12A6A0)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(54)),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 34, 20, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.16),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.white.withOpacity(.28)),
                          ),
                          child: const Icon(Icons.forum_rounded, color: Colors.white, size: 39),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'ConnectX',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: .2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Messages. Moments. Connections.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white.withOpacity(.88), fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 30),
                      Card(
                        elevation: isDark ? 0 : 8,
                        shadowColor: const Color(0xFF0B5557).withOpacity(.12),
                        color: isDark ? const Color(0xFF17252C) : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                          side: BorderSide(color: colors.outlineVariant.withOpacity(.22)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  _isLogin ? 'Welcome back' : 'Create your account',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  _isLogin
                                      ? 'Sign in to continue your conversations.'
                                      : 'Join ConnectX and stay close to your people.',
                                  style: TextStyle(color: colors.onSurfaceVariant, height: 1.4),
                                ),
                                const SizedBox(height: 24),
                                if (!_isLogin) ...[
                                  fieldLabel('FULL NAME'),
                                  TextFormField(
                                    controller: _nameController,
                                    textCapitalization: TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    decoration: inputDecoration('Enter your name', Icons.person_outline_rounded),
                                    validator: (value) => value == null || value.trim().isEmpty ? 'Please enter your name' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  fieldLabel('USERNAME'),
                                  TextFormField(
                                    controller: _usernameController,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    decoration: inputDecoration('Choose a username', Icons.alternate_email_rounded),
                                    validator: validateUsername,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                fieldLabel('EMAIL ADDRESS'),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  decoration: inputDecoration('name@example.com', Icons.mail_outline_rounded),
                                  validator: validateEmail,
                                ),
                                const SizedBox(height: 16),
                                fieldLabel('PASSWORD'),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  decoration: inputDecoration(
                                    'Enter your password',
                                    Icons.lock_outline_rounded,
                                    suffix: IconButton(
                                      tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return 'Please enter your password';
                                    if (!_isLogin && value.length < 6) return 'Password must be at least 6 characters';
                                    return null;
                                  },
                                  onFieldSubmitted: (_) => _submitEmailPassword(),
                                ),
                                if (_isLogin)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _isLoading || _isGoogleLoading ? null : _resetPassword,
                                      child: const Text('Forgot password?'),
                                    ),
                                  )
                                else
                                  const SizedBox(height: 18),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 54,
                                  child: FilledButton(
                                    onPressed: _isLoading || _isGoogleLoading ? null : _submitEmailPassword,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF087F83),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                        : Text(_isLogin ? 'Sign in' : 'Create account', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(children: [
                                  Expanded(child: Divider(color: colors.outlineVariant)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 13),
                                    child: Text('OR CONTINUE WITH', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .8)),
                                  ),
                                  Expanded(child: Divider(color: colors.outlineVariant)),
                                ]),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 52,
                                  child: OutlinedButton.icon(
                                    onPressed: _isLoading || _isGoogleLoading ? null : _continueWithGoogle,
                                    icon: _isGoogleLoading
                                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                        : const Text('G', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
                                    label: const Text('Continue with Google', style: TextStyle(fontWeight: FontWeight.w600)),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      side: BorderSide(color: colors.outlineVariant),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(child: Text(
                                      _isLogin ? "New to ConnectX? " : 'Already have an account? ',
                                      style: TextStyle(color: colors.onSurfaceVariant),
                                    )),
                                    TextButton(
                                      onPressed: _isLoading || _isGoogleLoading
                                          ? null
                                          : () => setState(() {
                                                _isLogin = !_isLogin;
                                                _formKey.currentState?.reset();
                                              }),
                                      child: Text(_isLogin ? 'Sign up' : 'Sign in', style: const TextStyle(fontWeight: FontWeight.w800)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Your conversations, all in one place.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF63777B), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEmailPassword() async {
    if (_isLoading || _isGoogleLoading) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      UserCredential credential;
      if (_isLogin) {
        credential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      } else {
        credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
        await credential.user?.updateDisplayName(_nameController.text.trim());
      }
      await _ensureUserProfile(
        credential.user!,
        preferredName: _isLogin ? null : _nameController.text.trim(),
        preferredUsername: _isLogin ? null : _usernameController.text.trim(),
      );
      await _openMain();
    } on FirebaseAuthException catch (error) {
      _showError(_authError(error));
    } catch (error) {
      _showError('Unable to sign in right now. Please try again. $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _continueWithGoogle() async {
    if (_isLoading || _isGoogleLoading) return;
    setState(() => _isGoogleLoading = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      await _ensureUserProfile(userCredential.user!);
      await _openMain();
    } on FirebaseAuthException catch (error) {
      _showError(_authError(error));
    } catch (error) {
      _showError('Google sign-in failed. Check your internet and try again. $error');
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  Future<void> _ensureUserProfile(User user, {String? preferredName, String? preferredUsername}) async {
    final ref = ConnectXDatabase.instance.ref('PublicUsers').child(user.uid);
    final existing = await ref.get();
    if (existing.exists) {
      final currentData = existing.value is Map
          ? Map<dynamic, dynamic>.from(existing.value as Map)
          : <dynamic, dynamic>{};
      if (currentData['bio'] == null || currentData.containsKey('about')) {
        await ref.update({
          'bio': currentData['bio']?.toString() ??
              currentData['about']?.toString() ?? 'Hey there! I am using ConnectX',
          'about': null,
        });
      }
      return;
    }

    final emailPrefix = (user.email ?? 'connectx_user')
        .split('@')
        .first
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
    final safePrefix = emailPrefix.isEmpty ? 'connectx' : emailPrefix;
    final username = (preferredUsername?.trim().isNotEmpty ?? false)
        ? preferredUsername!.trim().toLowerCase()
        : '${safePrefix}_${user.uid.substring(0, 4)}';
    final name = (preferredName?.trim().isNotEmpty ?? false)
        ? preferredName!.trim()
        : (user.displayName?.trim().isNotEmpty ?? false)
            ? user.displayName!.trim()
            : safePrefix;

    await ref.set({
      'name': name,
      'username': username,
      'key': user.uid,
      'online': true,
      'lastSeen': ServerValue.timestamp,
      'bio': 'Hey there! I am using ConnectX',
      'photoUrl': user.photoURL ?? '',
    });
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!isEmailValid(email)) {
      _showError('Enter your email address first to reset your password.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showError('Password reset email sent. Check your inbox.');
    } on FirebaseAuthException catch (error) {
      _showError(_authError(error));
    }
  }

  Future<void> _openMain() async {
    await NotificationService.initialize();
    currentRoute = '/main';
    if (!mounted) return;
    await Navigator.of(context).pushNamedAndRemoveUntil('/main', (route) => false);
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String _authError(FirebaseAuthException error) {
    switch (error.code) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'account-exists-with-different-credential':
        return 'This email already uses another sign-in method. Sign in with that method first.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}

bool isEmailValid(String email) {
  final emailRegExp = RegExp(
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$');
  return emailRegExp.hasMatch(email);
}

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Please enter your email';
  if (!isEmailValid(value.trim())) return 'Please enter a valid email';
  return null;
}

String? validateUsername(String? value) {
  final username = value?.trim() ?? '';
  final regex = RegExp(r'^[a-zA-Z][a-zA-Z0-9_.]{2,19}$');
  if (username.isEmpty) return 'Please enter a username';
  if (username.contains('..') || username.contains('__')) {
    return 'Username cannot contain consecutive periods or underscores';
  }
  if (!regex.hasMatch(username)) {
    return 'Use 3–20 characters: letters, numbers, periods or underscores. Start with a letter.';
  }
  return null;
}
