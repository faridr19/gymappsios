import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/routes.dart';
import '../widgets/adaptive_button.dart';
import '../widgets/responsive_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController(text: 'test@example.com');
  final _passC = TextEditingController(text: '123456');

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return ResponsiveAuthScaffold(
      title: 'Masuk',
      subtitle: 'Gunakan akun Anda untuk melanjutkan',
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailC,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passC,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) => (v == null || v.length < 4) ? 'Min 4 karakter' : null,
            ),
            const SizedBox(height: 16),
            AdaptiveButton(
              label: 'Login',
              loading: auth.isLoading,
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final ok = await auth.login(_emailC.text.trim(), _passC.text);
                if (!mounted) return;
                if (ok) {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                } else {
                  showDialog(context: context, builder: (_) => const AlertDialog(title: Text('Gagal'), content: Text('Email atau password salah')));
                }
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
              child: const Text('Belum punya akun? Register'),
            ),
          ],
        ),
      ),
    );
  }
}
