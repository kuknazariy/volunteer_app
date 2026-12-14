import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'state/auth_notifier.dart';
import 'forgot_password_page.dart';

/// Вхід і реєстрація. Після успіху AuthGate сам відкриє головний екран.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>(); // створюється один раз, не в build()
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _register = false;
  bool _hide = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggleMode() {
    _form.currentState?.reset();
    context.read<AuthNotifier>().clearError();
    setState(() => _register = !_register);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthNotifier>(); // стан: завантаження, помилка, користувач
    // Після успіху AuthGate сам відкриє головний екран
    if (_register) {
      await auth.signUp(name: _name.text, email: _email.text, password: _password.text);
    } else {
      await auth.signIn(email: _email.text, password: _password.text);
    }
  }

  Widget _label(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 16),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, color: kDark)));

  @override
  Widget build(BuildContext context) {
    final reg = _register;
    final auth = context.watch<AuthNotifier>();
    final loading = auth.loading;
    final error = auth.error;
    final form = Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.favorite_border, color: Colors.white, size: 20)),
          const SizedBox(width: 10),
          const Text('Volunteer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: kDark)),
        ]),
        const SizedBox(height: 32),
        H1(reg ? 'Create your account' : 'Welcome back'),
        gap8,
        Muted(reg ? 'Join your community and start organizing events.' : 'Sign in to manage your community events.'),
        if (reg) ...[
          _label('Full name'),
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            enabled: !loading,
            decoration: const InputDecoration(hintText: 'Maya Chen', suffixIcon: Icon(Icons.person_outline)),
            validator: Validators.name,
          ),
        ],
        _label('Email address'),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !loading,
          decoration: const InputDecoration(hintText: 'maya@community.org', suffixIcon: Icon(Icons.mail_outline)),
          validator: Validators.email,
        ),
        _label('Password'),
        TextFormField(
          controller: _password,
          obscureText: _hide,
          enabled: !loading,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: reg ? 'At least 8 characters' : 'Your password',
            suffixIcon: IconButton(
              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
          validator: reg ? Validators.newPassword : Validators.loginPassword,
        ),
        if (!reg)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: loading
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          settings: const RouteSettings(name: 'forgot_password'),
                          builder: (_) => ForgotPasswordPage(initialEmail: _email.text))),
              child: const Text('Forgot password?', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        if (error != null) ...[
          gap8,
          AppCard(
              color: const Color(0xFFFDECEC),
              pad: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(Icons.error_outline, color: Color(0xFFB3261E), size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(error, style: const TextStyle(color: Color(0xFFB3261E)))),
              ])),
        ],
        const SizedBox(height: 12),
        SizedBox(
            width: double.infinity,
            height: 52,
            child: GreenButton(reg ? 'Create account' : 'Sign in', icon: Icons.arrow_forward, loading: loading, onTap: _submit)),
        gap16,
        Center(
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          Muted(reg ? 'Already have an account? ' : "Don't have an account? "),
          GestureDetector(
              onTap: loading ? null : _toggleMode,
              child: Text(reg ? 'Sign in' : 'Create one', style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800))),
        ])),
      ]),
    );

    final quote = AppCard(
        color: kTag,
        child: Text(
            reg
                ? '“The best way to find yourself is to lose yourself in the service of others.”'
                : '“Small acts of service create ripples that change entire communities.”',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kDark)));

    if (isWide(context)) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(children: [
          Expanded(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: form)))),
          Expanded(
              child: Container(
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFF2F6B4F), Color(0xFF0F3D33)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.bottomCenter,
                  child: Opacity(opacity: 0.95, child: quote))),
        ]),
      );
    }
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const Photo(h: 140, icon: Icons.groups),
                gap24,
                form,
                gap24,
                quote,
              ]))),
    );
  }
}
