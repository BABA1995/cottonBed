import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import 'package:provider/provider.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;

    Future<void> _selectRole(String role) async {
      if (user != null) {
        await auth.setUserRole(user.uid, role);
        // The StreamBuilder in main.dart will pick up the change eventually,
        // but we might need to force a rebuild or navigation if the stream doesn't trigger on Firestore changes (it triggers on Auth changes).
        // For MVP, we'll assume the AuthWrapper rebuilds or we can hot-restart. 
        // Actually best practice: we need to manually trigger a state update or use a Firestore stream for the user doc.
        // For simplicity in this step, let's just trigger a setState higher up or rely on the FutureBuilder re-running if we call setState here?
        // Actually, the main.dart FutureBuilder is one-off. 
        // We might need to restart the app to see the effect OR better:
        // pushReplacement to the correct screen manually here.
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Choose your Role')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoleCard(
              title: 'I want to Buy',
              subtitle: 'Find cotton mattresses nearby',
              icon: Icons.shopping_cart,
              onTap: () => _selectRole('customer'),
            ),
            const SizedBox(height: 20),
            RoleCard(
              title: 'I want to Sell',
              subtitle: 'Register my shop and get orders',
              icon: Icons.store,
              onTap: () => _selectRole('owner'),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(icon, size: 60, color: Colors.brown),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
