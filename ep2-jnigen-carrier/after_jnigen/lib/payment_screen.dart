import 'package:material_ui/material_ui.dart';

import 'carrier.dart';

/// Écran de paiement : le service Mobile Money de l'opérateur détecté passe en premier.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, required this.carrier, required this.mode});

  final Carrier carrier;

  /// « MethodChannel » ou « JNIgen », affiché pour la démo.
  final String mode;

  @override
  Widget build(BuildContext context) {
    // Le moyen de paiement de l'opérateur détecté en tête de liste
    final options = ['Mixx by Yas', 'Flooz', 'Carte bancaire']
      ..sort(
        (a, b) =>
            (b == carrier.mobileMoney ? 1 : 0) -
            (a == carrier.mobileMoney ? 1 : 0),
      );
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.sim_card),
              title: Text(carrier.label, style: theme.textTheme.titleLarge),
              subtitle: Text('Détecté via $mode'),
            ),
          ),
          const SizedBox(height: 24),
          Text('Payer avec', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final option in options)
            Card(
              color: option == carrier.mobileMoney
                  ? theme.colorScheme.primaryContainer
                  : null,
              child: ListTile(
                leading: Icon(
                  option == 'Carte bancaire'
                      ? Icons.credit_card
                      : Icons.phone_android,
                ),
                title: Text(option),
                trailing: option == carrier.mobileMoney
                    ? const Chip(label: Text('Recommandé'))
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
