import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import 'state/auth_notifier.dart';

class ForgotPasswordPage extends StatefulWidget {
  final String initialEmail;
  const ForgotPasswordPage({super.key, this.initialEmail = ''});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AuthNotifier>().clearError());
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<AuthNotifier>().resetPassword(_email.text);
    if (mounted && ok) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, surfaceTintColor: Colors.white),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const H1('Forgot password?'),
                gap8,
                const Muted("Enter your email and we'll send you a link to reset your password."),
                gap24,
                TextFormField(
                  controller: _email,
                  enabled: !auth.loading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'maya@community.org', suffixIcon: Icon(Icons.mail_outline)),
                  validator: Validators.email,
                ),
                gap16,
                SizedBox(width: double.infinity, height: 52, child: GreenButton('Send reset link', icon: Icons.send, loading: auth.loading, onTap: _send)),
                if (_sent) ...[
                  gap16,
                  const AppCard(color: kTag, child: Text('If an account exists for this email, a reset link has been sent. Check your inbox.')),
                ],
                if (auth.error != null) ...[
                  gap16,
                  Text(auth.error!, style: const TextStyle(color: Color(0xFFB3261E))),
                ],
                gap16,
                Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to sign in'))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
