import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../models/commande_model.dart';
import '../../models/paiement_model.dart';
import '../../providers/commande_provider.dart';
import '../../services/commande_service.dart';
import '../widgets/commande_cash_info_card.dart';
import '../widgets/commande_methode_paiement_tile.dart';
import '../widgets/commande_mobile_money_form.dart';
import '../widgets/commande_paiement_header.dart';

/// Choix du règlement d'une commande.
/// Mobile Money : le client paie sur le compte de la pharmacopée puis déclare son
/// numéro de transaction ; la pharmacopée confirme ensuite la réception.
class CommandePaiementScreen extends ConsumerStatefulWidget {
  final CommandeDetailModel? commande;

  const CommandePaiementScreen({super.key, this.commande});

  @override
  ConsumerState<CommandePaiementScreen> createState() =>
      _CommandePaiementScreenState();
}

class _CommandePaiementScreenState
    extends ConsumerState<CommandePaiementScreen> {
  MethodePaiementModel? _selectedMethode;
  int? _selectedCompteId;
  final _telephoneController = TextEditingController();
  final _referenceController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _telephoneController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _signaler(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.warning),
    );
  }

  void _onConfirmerPaiement() async {
    if (_selectedMethode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un moyen de règlement.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_selectedMethode!.isMobileMoney) {
      if (_telephoneController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez renseigner votre numéro Mobile Money.'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
      if (_selectedCompteId == null) {
        _signaler('Choisissez le compte sur lequel vous avez payé.');
        return;
      }
      if (_referenceController.text.trim().isEmpty) {
        _signaler('Saisissez le numéro de transaction reçu par SMS.');
        return;
      }
    }

    setState(() => _isProcessing = true);

    try {
      if (widget.commande != null) {
        // Commande déjà créée : nouvelle déclaration, par exemple après un rejet
        final service = ref.read(commandeServiceProvider);
        final paiement = await service.payerCommande(
          commandeId: widget.commande!.id,
          methode: _selectedMethode!.code,
          telephoneMobileMoney: _telephoneController.text.trim(),
          compteMobileMoneyId: _selectedCompteId,
          referenceTransaction: _referenceController.text.trim(),
        );

        setState(() => _isProcessing = false);

        if (mounted) {
          context.go(
            RouteNames.citizenCommandeConfirmationPath,
            extra: {
              'commande': widget.commande,
              'paiement': paiement,
            },
          );
        }
      } else {
        // Flux principal : enregistrement de la commande et de la déclaration
        final notifier = ref.read(checkoutProvider.notifier);
        final commandeCreee = await notifier.passerEtPayerCommande(
          methode: _selectedMethode!.code,
          telephoneMobileMoney: _telephoneController.text.trim(),
          compteMobileMoneyId: _selectedCompteId,
          referenceTransaction: _referenceController.text.trim(),
        );

        setState(() => _isProcessing = false);

        if (commandeCreee != null && mounted) {
          context.go(
            RouteNames.citizenCommandeConfirmationPath,
            extra: {
              'commande': commandeCreee,
              'paiement': commandeCreee.toPaiementResponse(),
            },
          );
        }
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        String message = e.toString();
        if (e is DioException) {
          final data = e.response?.data;
          if (data is Map && data['message'] != null) {
            message = data['message'].toString();
          } else if (e.message != null) {
            message = e.message!;
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec du règlement : $message'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checkout = ref.watch(checkoutProvider);
    final methodesAsync = ref.watch(methodesPaiementProvider);
    final pharmacopeeId =
        widget.commande?.pharmacopeeId ?? checkout.pharmacopeeId;
    final comptesAsync = pharmacopeeId == null
        ? const AsyncValue<List<CompteMobileMoneyModel>>.data([])
        : ref.watch(comptesMobileMoneyProvider(pharmacopeeId));

    // Si aucune commande passée et aucun checkout en cours
    if (widget.commande == null && checkout.pharmacopeeId == null) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(title: const Text('Règlement de la commande')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Aucun devis ou panier en cours de règlement.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Retourner à l\'accueil'),
              ),
            ],
          ),
        ),
      );
    }

    final String montantTotalFormate = widget.commande?.montantTotalFormate ??
        checkout.recapitulatif?.montantTotalFormate ??
        '0 FCFA';

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: Text(
          'Règlement de la commande',
          style: (isDark ? AppTextStyles.h3Dark : AppTextStyles.h3).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: methodesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text('Erreur lors du chargement des moyens de paiement : $err'),
        ),
        data: (toutesMethodes) {
          if (comptesAsync.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final comptes =
              comptesAsync.valueOrNull ?? const <CompteMobileMoneyModel>[];
          // Le Mobile Money suppose un compte renseigné par la pharmacopée.
          final methodes = toutesMethodes
              .where((m) =>
                  m.disponible && (!m.isMobileMoney || comptes.isNotEmpty))
              .toList();

          if (_selectedMethode == null && methodes.isNotEmpty) {
            _selectedMethode = methodes.first;
          }
          _selectedCompteId ??= comptes.isNotEmpty ? comptes.first.id : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. En-tête récapitulatif
                CommandePaiementHeader(
                  commande: widget.commande,
                  nomPharmacopee: checkout.nomPharmacopee,
                  modeRetrait: checkout.selectedModeRetrait?.libelle,
                  montantTotalFormate: montantTotalFormate,
                ),
                const SizedBox(height: AppDimensions.space20),

                // 2. Sélection du moyen de paiement
                Text(
                  'Choisissez votre moyen de paiement',
                  style: (isDark ? AppTextStyles.h3Dark : AppTextStyles.h3)
                      .copyWith(fontSize: 16),
                ),
                const SizedBox(height: 10),
                ...methodes.map((m) => CommandeMethodePaiementTile(
                      methode: m,
                      isSelected: _selectedMethode?.code == m.code,
                      onTap: () {
                        setState(() => _selectedMethode = m);
                      },
                    )),

                const SizedBox(height: AppDimensions.space16),

                // 3. Formulaire spécifique Mobile Money ou Cash
                if (_selectedMethode?.isMobileMoney ?? false) ...[
                  CommandeMobileMoneyForm(
                    comptes: comptes,
                    selectedCompteId: _selectedCompteId,
                    onCompteSelected: (id) {
                      setState(() => _selectedCompteId = id);
                    },
                    montantTotalFormate: montantTotalFormate,
                    telephoneController: _telephoneController,
                    referenceController: _referenceController,
                    instructions: _selectedMethode?.instructions,
                  ),
                  const SizedBox(height: AppDimensions.space20),
                ] else if (_selectedMethode?.isCash ?? false) ...[
                  CommandeCashInfoCard(
                    montantTotalFormate: montantTotalFormate,
                  ),
                  const SizedBox(height: AppDimensions.space20),
                ],

                // 4. Bouton de confirmation
                PrimaryButton(
                  label: _selectedMethode?.isCash ?? false
                      ? 'Confirmer le règlement en espèces'
                      : 'J\'ai payé : envoyer ma déclaration',
                  icon: Icons.check_rounded,
                  isLoading: _isProcessing,
                  onPressed: _onConfirmerPaiement,
                ),
                if (_selectedMethode?.isMobileMoney ?? false) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Votre commande sera confirmée après vérification par la pharmacopée.',
                    textAlign: TextAlign.center,
                    style: (isDark
                            ? AppTextStyles.captionDark
                            : AppTextStyles.caption)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
