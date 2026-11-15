import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/routing/route_names.dart';
import '../../models/commande_model.dart';

/// État de la vérification d'un paiement Mobile Money par la pharmacopée.
/// Après un rejet, permet au client de corriger sa déclaration.
class CommandePaiementVerificationCard extends StatelessWidget {
  final CommandeDetailModel commande;

  const CommandePaiementVerificationCard({super.key, required this.commande});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rejete = commande.statutPaiement == 'ECHOUE';
    final couleur = rejete
        ? (isDark ? AppColors.darkDanger : AppColors.danger)
        : AppColors.warning;
    final style = isDark ? AppTextStyles.bodyDark : AppTextStyles.body;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.space16),
      decoration: BoxDecoration(
        color: couleur.withAlpha(25),
        borderRadius: BorderRadius.circular(AppDimensions.radiusModal),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rejete
                ? 'Paiement non reconnu'
                : 'Paiement en cours de vérification',
            style: style.copyWith(fontWeight: FontWeight.bold, color: couleur),
          ),
          const SizedBox(height: 6),
          Text(
            rejete
                ? (commande.motifRejetPaiement ??
                    'La pharmacopée n\'a pas retrouvé votre paiement.')
                : 'La pharmacopée vérifie la réception de votre paiement avant de confirmer la commande.',
            style: style.copyWith(fontSize: 14),
          ),
          if (rejete) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Corriger mon paiement'),
              onPressed: () => context.push(
                RouteNames.citizenCommandePaiementPath,
                extra: commande,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
