import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/common.dart';
import 'auth_scaffold.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_username, _displayName, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final ok = await ref.read(authStateProvider.notifier).register(
          username: _username.text,
          password: _password.text,
          email: _optional(_email),
          displayName: _optional(_displayName),
        );
    if (!mounted || ok) return;
    showToast(
      context,
      ref.read(authStateProvider).errorMessage ?? '註冊失敗',
      error: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateProvider.select((s) => s.isLoading));

    return AuthScaffold(
      showBack: true,
      title: '建立帳號',
      subtitle: '只需要帳號和密碼，其他之後都能補',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _username,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: '帳號',
                helperText: '3–50 個字元',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.length < 3) return '帳號至少 3 個字元';
                if (t.length > 50) return '帳號最多 50 個字元';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _displayName,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: '顯示名稱（選填）',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email（選填）',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isNotEmpty && !t.contains('@')) return 'Email 格式不正確';
                return null;
              },
            ),
            const SizedBox(height: 14),
            PasswordField(
              controller: _password,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.length < 6) ? '密碼至少 6 個字元' : null,
            ),
            const SizedBox(height: 14),
            PasswordField(
              controller: _confirm,
              label: '再次輸入密碼',
              onSubmitted: _submit,
              validator: (v) => v != _password.text ? '兩次密碼不一致' : null,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: isLoading ? null : _submit,
              child: BusyLabel(busy: isLoading, label: '註冊並登入'),
            ),
          ],
        ),
      ),
    );
  }
}
