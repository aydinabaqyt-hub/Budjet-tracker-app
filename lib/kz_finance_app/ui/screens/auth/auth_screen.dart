import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/auth_service.dart';
import '../../../providers/finance_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _signInKey = GlobalKey<FormState>();
  final _signUpKey = GlobalKey<FormState>();

  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();

  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpConfirmPasswordController = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (_loading) {
      return;
    }
    if (!(_signInKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref
          .read(settingsProvider.notifier)
          .signInAccount(
            email: _signInEmailController.text.trim(),
            password: _signInPasswordController.text,
          );
    } on AuthFailure catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Кіру орындалмады. Қайта көріңіз.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _onSignUp() async {
    if (_loading) {
      return;
    }
    if (!(_signUpKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref
          .read(settingsProvider.notifier)
          .registerAccount(
            name: _signUpNameController.text.trim(),
            email: _signUpEmailController.text.trim(),
            password: _signUpPasswordController.text,
          );
    } on AuthFailure catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Тіркелу орындалмады. Қайта көріңіз.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    margin: const EdgeInsets.symmetric(horizontal: 120),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5A63E8),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Qamqor',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Budget Tracker',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF9EA5B3),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1D24),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: const Color(0xFF3E86FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: const Color(0xFF9BA2B0),
                      tabs: const [
                        Tab(text: 'Кіру'),
                        Tab(text: 'Тіркелу'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 410,
                    child: TabBarView(
                      controller: _tabController,
                      children: [_buildSignIn(), _buildSignUp()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignIn() {
    return Form(
      key: _signInKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 2),
          TextFormField(
            controller: _signInEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: _validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signInPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Құпиясөз'),
            validator: _validatePassword,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading ? null : _onSignIn,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Кіру'),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUp() {
    return Form(
      key: _signUpKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _signUpNameController,
            decoration: const InputDecoration(labelText: 'Аты-жөні'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Аты-жөніңізді енгізіңіз.';
              }
              if (value.trim().length < 2) {
                return 'Аты кемі 2 таңбадан тұруы керек.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: _validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Құпиясөз'),
            validator: _validatePassword,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpConfirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Құпиясөзді қайталау'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Құпиясөзді қайталаңыз.';
              }
              if (value != _signUpPasswordController.text) {
                return 'Құпиясөздер сәйкес емес.';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading ? null : _onSignUp,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Тіркелу'),
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    final safe = value?.trim() ?? '';
    if (safe.isEmpty) {
      return 'Email енгізіңіз.';
    }
    const regex = r'^[^@\s]+@[^@\s]+\.[^@\s]+$';
    if (!RegExp(regex).hasMatch(safe)) {
      return 'Email форматы дұрыс емес.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final safe = value ?? '';
    if (safe.isEmpty) {
      return 'Құпиясөз енгізіңіз.';
    }
    if (safe.length < 6) {
      return 'Кемі 6 таңба болуы керек.';
    }
    return null;
  }
}
