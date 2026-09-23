import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../../listings/presentation/pages/owner_dashboard_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final name = TextEditingController(),
      phone = TextEditingController(),
      password = TextEditingController();
  bool register = false, busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (await ref.read(authRepositoryProvider).restore() && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OwnerDashboardPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(register ? 'Créer mon compte' : 'Espace propriétaire'),
    ),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            children: [
              const Icon(Icons.home_work_outlined, size: 64),
              const SizedBox(height: 16),
              Text(
                register
                    ? 'Publiez directement vos logements'
                    : 'Gérez vos annonces',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (register) ...[
                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nom complet'),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Numéro de téléphone',
                  prefixText: '+228 ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy ? null : _submit,
                  child: Text(
                    busy
                        ? 'Connexion…'
                        : register
                        ? 'Créer le compte'
                        : 'Se connecter',
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(
                  register
                      ? 'J’ai déjà un compte'
                      : 'Créer un compte propriétaire',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Future<void> _submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .authenticate(
            name: name.text.trim(),
            phone: phone.text.trim().startsWith('+')
                ? phone.text.trim()
                : '+228${phone.text.trim()}',
            password: password.text,
            register: register,
          );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OwnerDashboardPage()),
        );
      }
    } catch (_) {
      setState(() => error = 'Vérifiez vos informations et réessayez.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
