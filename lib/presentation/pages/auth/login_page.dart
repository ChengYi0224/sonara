import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/common.dart';
import 'auth_scaffold.dart';
import 'google_sign_in_section.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final success = await ref.read(authStateProvider.notifier).login(
          _usernameController.text,
          _passwordController.text,
        );

    // 成功時 router 會自動導向，失敗才需要提示
    if (!mounted || success) return;
    showToast(
      context,
      ref.read(authStateProvider).errorMessage ?? '登入失敗',
      error: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateProvider.select((s) => s.isLoading));

    return AuthScaffold(
      title: '歡迎回來',
      subtitle: '登入後繼續整理你的人際記憶',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('還沒有帳號？'),
          TextButton(
            onPressed: () => context.push('/register'),
            child: const Text('建立帳號'),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  labelText: '帳號或 Email',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? '請輸入帳號' : null,
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _passwordController,
                onSubmitted: _handleLogin,
                validator: (val) =>
                    (val == null || val.isEmpty) ? '請輸入密碼' : null,
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: isLoading ? null : _handleLogin,
                child: BusyLabel(busy: isLoading, label: '登入'),
              ),
              if (googleSignInAvailable) const GoogleSignInSection(),
            ],
          ),
        ),
      ),
    );
  }
}
