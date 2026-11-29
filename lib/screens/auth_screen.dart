import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'student';
  bool _registering = false;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (_registering) {
        await _auth.registerStudent(name: _name.text, email: _email.text, password: _password.text);
      } else {
        await _auth.login(email: _email.text, password: _password.text, expectedRole: _role);
      }
      // SessionGate routes authenticated users to the correct dashboard.
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final message = switch (e.code) {
        'email-already-in-use' => 'An account already exists with this email. Please log in.',
        'invalid-email' => 'Please enter a valid email address.',
        'weak-password' => 'Use a stronger password (at least 6 characters).',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
        'wrong-role' => e.message ?? 'Please choose the correct login page.',
        'profile-missing' => e.message ?? 'Profile not found.',
        _ => e.message ?? 'Could not complete your request. Please try again.',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _forgotPassword() async {
    if (_email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email address first.'))); return;
    }
    try {
      await _auth.resetPassword(_email.text);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('If the account exists, a password reset email has been sent.')));
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Could not send reset email.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role == 'admin';
    return Scaffold(
      body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Card(child: Padding(padding: const EdgeInsets.all(24), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.school_rounded, size: 56, color: Color(0xFF1769AA)),
        const SizedBox(height: 12),
        const Text('Career Guidance Portal', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Explore pathways. Plan your future.', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        SegmentedButton<String>(segments: const [ButtonSegment(value: 'student', label: Text('Student Login'), icon: Icon(Icons.person_outline)), ButtonSegment(value: 'admin', label: Text('Admin Login'), icon: Icon(Icons.admin_panel_settings_outlined))], selected: {_role}, onSelectionChanged: (s) => setState(() { _role = s.first; _registering = false; })),
        const SizedBox(height: 20),
        Text(isAdmin ? 'Administrator access' : _registering ? 'Create your student account' : 'Welcome back', textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        if (_registering) ...[
          const SizedBox(height: 16),
          TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null),
        ],
        const SizedBox(height: 14),
        TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder()), validator: (v) => (v == null || !v.contains('@') || !v.contains('.')) ? 'Enter a valid email' : null),
        const SizedBox(height: 14),
        TextFormField(controller: _password, obscureText: _obscure, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), border: const OutlineInputBorder(), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscure = !_obscure))), validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null),
        if (!_registering && !isAdmin) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _forgotPassword, child: const Text('Forgot password?'))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _busy ? null : _submit, icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(_registering ? Icons.person_add_alt_1 : Icons.login), label: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(_registering ? 'Create Account' : isAdmin ? 'Admin Login' : 'Student Login'))),
        if (!isAdmin) TextButton(onPressed: _busy ? null : () => setState(() => _registering = !_registering), child: Text(_registering ? 'Already registered? Log in' : 'New student? Create an account')),
        if (isAdmin) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Admin accounts must be authorized by the system administrator.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54))),
      ])))))))),
    );
  }
}
