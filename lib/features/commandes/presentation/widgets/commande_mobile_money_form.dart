import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../models/paiement_model.dart';

/// Marche à suivre du paiement Mobile Money : payer sur le compte de la
/// pharmacopée, puis déclarer le numéro de transaction reçu par SMS.
class CommandeMobileMoneyForm extends StatelessWidget {
  final List<CompteMobileMoneyModel> comptes;
  final int? selectedCompteId;
  final ValueChanged<int> onCompteSelected;
  final String montantTotalFormate;
  final TextEditingController telephoneController;
  final TextEditingController referenceController;
  final String? instructions;

  const CommandeMobileMoneyForm({
    super.key,
    required this.comptes,
    required this.selectedCompteId,
    required this.onCompteSelected,
    required this.montantTotalFormate,
    required this.telephoneController,
    required this.referenceController,
    this.instructions,
  });

  String? _logo(String nom) {
    final lower = nom.toLowerCase();
    if (lower.contains('orange')) {
      return 'assets/images/Orange_small_logo.png';
    }
    if (lower.contains('moov') || lower.contains('malitel')) {
      return 'assets/images/logo-malitel.png';
    }
    if (lower.contains('wave')) {
      return 'assets/images/logo-wave.jpeg';
    }
    return null;
  }

  Future<void> _copier(BuildContext context, String numero) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: numero));
    messenger.showSnackBar(const SnackBar(content: Text('Numéro copié.')));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final titre = (isDark ? AppTextStyles.captionDark : AppTextStyles.caption)
        .copyWith(fontWeight: FontWeight.bold, fontSize: 13);
    final selection = comptes.where((c) => c.id == selectedCompteId);
    final compte = selection.isEmpty ? null : selection.first;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.space16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusModal),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: AppDimensions.cardBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('1. Choisissez le compte à payer', style: titre),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: comptes.map((c) {
              final choisi = c.id == selectedCompteId;
              final logo = _logo(c.nom);
              return ChoiceChip(
                selected: choisi,
                onSelected: (_) => onCompteSelected(c.id),
                selectedColor: primaryColor.withAlpha(30),
                avatar: logo == null
                    ? null
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          logo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.phone_android_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                label: Text(c.nom),
              );
            }).toList(),
          ),
          if (compte != null) ...[
            const SizedBox(height: 16),
            Text('2. Envoyez le montant exact', style: titre),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: primaryColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          montantTotalFormate,
                          style:
                              (isDark ? AppTextStyles.h3Dark : AppTextStyles.h3)
                                  .copyWith(fontSize: 18),
                        ),
                        SelectableText(
                          'au ${compte.numero}',
                          style: isDark
                              ? AppTextStyles.bodyDark
                              : AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copier le numéro',
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () => _copier(context, compte.numero),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text('3. Déclarez votre paiement', style: titre),
          const SizedBox(height: 12),
          TextField(
            controller: referenceController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: 'Numéro de transaction reçu par SMS',
              hintText: 'Ex : PP260110.1234.A56789',
              prefixIcon: const Icon(Icons.receipt_long_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: telephoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Numéro depuis lequel vous avez payé',
              hintText: 'Ex : 70 11 22 33',
              prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          if (instructions != null && instructions!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              instructions!,
              style:
                  (isDark ? AppTextStyles.captionDark : AppTextStyles.caption)
                      .copyWith(fontSize: 11.5, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
