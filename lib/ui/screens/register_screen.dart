import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../widgets/adaptive_button.dart';
import '../widgets/responsive_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _ageC = TextEditingController();
  String? _gender; // 'M' / 'F'
  final _heightC = TextEditingController();
  final _weightC = TextEditingController();

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _ageC.dispose();
    _heightC.dispose();
    _weightC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameC,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            validator: (v) => (v == null || v.length < 3) ? 'Minimal 3 huruf' : null,
          ),
          const SizedBox(height: 12),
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
            validator: (v) => (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _ageC,
                decoration: const InputDecoration(labelText: 'Umur'),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const [
                  DropdownMenuItem(value: 'M', child: Text('Laki-laki')),
                  DropdownMenuItem(value: 'F', child: Text('Perempuan')),
                ],
                onChanged: (v) => setState(() => _gender = v),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _heightC,
                decoration: const InputDecoration(labelText: 'Tinggi (cm)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _weightC,
                decoration: const InputDecoration(labelText: 'Berat (kg)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          AdaptiveButton(
            label: 'Daftar',
            loading: auth.isLoading,
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              final ok = await auth.register(
                fullName: _nameC.text.trim(),
                email: _emailC.text.trim(),
                password: _passC.text,
                age: int.tryParse(_ageC.text),
                gender: _gender,
                heightCm: double.tryParse(_heightC.text),
                weightKg: double.tryParse(_weightC.text),
              );
              if (!mounted) return;
              if (ok) {
                showDialog(
                  context: context,
                  builder: (_) => const AlertDialog(title: Text('Sukses'), content: Text('Register berhasil! Silakan login.')),
                ).then((_) => Navigator.of(context).pop());
              } else {
                showDialog(context: context, builder: (_) => const AlertDialog(title: Text('Gagal'), content: Text('Email sudah terdaftar')));
              }
            },
          ),
        ],
      ),
    );

    return ResponsiveAuthScaffold(title: 'Register', subtitle: 'Isi biodata Anda', form: form);
  }
}
