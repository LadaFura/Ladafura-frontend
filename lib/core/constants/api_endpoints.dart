import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Constantes officielles des URLs et routes REST du backend Spring Boot LADAFURA.
///
/// L'application Flutter mobile communique avec l'API REST exposée sur le préfixe `/api/v1`.
/// Les routes sont réparties strictement selon les deux acteurs mobiles du projet :
/// 1. Population (Citoyens, Chercheurs, Visiteurs - US-01 à US-06)
/// 2. Agent de Collecte Terrain (Botanistes, Enquêteurs - US-13 à US-17)
class ApiEndpoints {
  ApiEndpoints._();

  // ===========================================================================
  // 🌐 CONFIGURATION DE BASE
  // ===========================================================================

  static const String _envHost = String.fromEnvironment('API_HOST');
  static const String _envBaseUrl = String.fromEnvironment('API_URL');

  /// Adresse IPv4 de la machine de développement sur le réseau Wi-Fi local.
  /// Peut être remplacée au lancement avec --dart-define=API_HOST=<adresse>.
  static const String devMachineIp = 'https://ladafura-bakcend.onrender.com';

  /// Hôte par défaut pour simulateur iOS et Web
  static const String defaultHost = 'https://ladafura-bakcend.onrender.com';

  /// Hôte pour émulateur Android
  static const String androidEmulatorHost =
      'https://ladafura-bakcend.onrender.com';

  /// Préfixe global des routes REST version 1
  static const String apiVersion = '/api/v1';

  /// Résolution dynamique du host selon la plateforme d'exécution
  static String get resolvedHost {
    if (_envHost.isNotEmpty) {
      return _envHost.startsWith('http') ? _envHost : 'http://$_envHost:8080';
    }
    if (kIsWeb) {
      return defaultHost;
    }
    // Sur simulateur iOS, localhost pointe directement vers le Mac (indépendant du Wi-Fi)
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        Platform.environment.containsKey('SIMULATOR_DEVICE_NAME')) {
      return defaultHost;
    }
    // Sur téléphone physique ou émulateur Android, utiliser l'IP réseau de la machine
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      return 'http://$devMachineIp:8080';
    }

    return defaultHost;
  }

  /// URL de base par défaut (configurable dynamiquement selon l'environnement)
  static String baseUrl =
      _envBaseUrl.isNotEmpty ? _envBaseUrl : '$resolvedHost$apiVersion';

  /// Convertit un chemin relatif (ex: `/uploads/collectes/audios/rec_finkolo_01.mp3`)
  /// ou une URL locale (`http://localhost:8080/...`) en URL HTTP absolue accessible.
  static String resolveMediaUrl(String? rawUrl) {
    if (rawUrl == null) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('assets/')) {
      return trimmed;
    }

    final host = baseUrl.endsWith(apiVersion)
        ? baseUrl.substring(0, baseUrl.length - apiVersion.length)
        : resolvedHost;

    // 1. Si l'URL contient un chemin d'upload (/uploads/...), on normalise avec le host courant
    final uploadsIndex = trimmed.indexOf('/uploads/');
    if (uploadsIndex != -1) {
      return '$host${trimmed.substring(uploadsIndex)}';
    }
    if (trimmed.startsWith('uploads/')) {
      return '$host/$trimmed';
    }

    // 2. Si l'URL commence par localhost / 127.0.0.1 / 10.0.2.2
    if (trimmed.startsWith('http://localhost:8080')) {
      return '$host${trimmed.substring('http://localhost:8080'.length)}';
    }
    if (trimmed.startsWith('http://127.0.0.1:8080')) {
      return '$host${trimmed.substring('http://127.0.0.1:8080'.length)}';
    }
    if (trimmed.startsWith('http://10.0.2.2:8080')) {
      return '$host${trimmed.substring('http://10.0.2.2:8080'.length)}';
    }

    // 3. URLs distantes absolues (CDN, Firebase, Unsplash, etc.)
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    // 4. Chemins relatifs
    if (trimmed.startsWith('/')) {
      return '$host$trimmed';
    }
    return '$host/$trimmed';
  }

  /// Délais d'expiration adaptés aux conditions réseau du Mali (15 secondes)
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // ===========================================================================
  // 🔐 AUTHENTIFICATION & SESSIONS
  // ===========================================================================

  // --- Citoyen / Population ---
  static const String populationAuthRegister = '/population/auth/register';
  static const String populationRegister = populationAuthRegister;
  static const String populationAuthSync = '/population/auth/sync';
  static const String populationSync = populationAuthSync;
  static const String populationAuthMe = '/population/auth/me';
  static const String populationMe = populationAuthMe;

  // --- Route neutre (résolution automatique du rôle) ---
  static const String authMe = '/auth/me';

  // --- Agent de Collecte ---
  static const String agentAuthMe = '/agent/auth/me';
  static const String agentMe = agentAuthMe;

  // ===========================================================================
  // 👥 MODULE POPULATION (Citoyens & Visiteurs)
  // ===========================================================================

  // --- Recherche & Découverte Flore ---
  static const String populationRecherche = '/population/recherche';
  static const String populationRecherchePharmacopees =
      '/population/recherche/pharmacopees';
  static const String populationRecherchePlantes =
      '/population/recherche/plantes';
  static const String populationRechercheVernaculaires =
      '/population/recherche/vernaculaires';
  static const String populationRechercheMaladies =
      '/population/recherche/maladies';
  static const String populationRechercheProduits =
      '/population/recherche/produits';

  // --- Carte & Proximité GPS ---
  static const String populationCartePharmacopees =
      '/population/carte/pharmacopees';
  static String populationCartePharmacopeeDetail(String id) =>
      '/population/carte/pharmacopees/$id';
  static const String populationCarteProduit = '/population/carte/produit';

  // --- Pharmacopées Traditionnelles Agréées ---
  static const String populationPharmacopees = '/population/pharmacopees';
  static String populationPharmacopeeDetail(String id) =>
      '/population/pharmacopees/$id';
  static String populationPharmacopeeProduits(String id) =>
      '/population/pharmacopees/$id/produits';
  static String populationPharmacopeeModesRetrait(String id) =>
      '/population/pharmacopees/$id/modes-retrait';
  static String populationPharmacopeeAvis(String id) =>
      '/population/avis/pharmacopee/$id';
  static const String populationAvis = '/population/avis';
  static String populationAvisDetail(String id) => '/population/avis/$id';
  static String populationAvisEligibilite(String pharmacopeeId) =>
      '/population/avis/eligibilite/$pharmacopeeId';

  // --- Produits & Remèdes Traditionnels (Fura) ---
  static const String populationProduits = '/population/produits';
  static String populationProduitDetail(String id) =>
      '/population/produits/$id';

  // --- Panier Citoyen ---
  static const String populationPanier = '/population/panier';
  static const String populationPanierLignes = '/population/panier/lignes';
  static String populationPanierLigneDetail(String id) =>
      '/population/panier/lignes/$id';

  // --- Commandes Citoyen & Retrait ---
  static const String populationCommandes = '/population/commandes';
  static const String populationCommandesRecapitulatif =
      '/population/commandes/recapitulatif';
  static String populationCommandeDetail(String id) =>
      '/population/commandes/$id';
  static String populationCommandeStatut(String id) =>
      '/population/commandes/$id/statut';
  static String populationCommandeAnnuler(String id) =>
      '/population/commandes/$id/annuler';

  // --- Modes de Retrait & Livraison ---
  static String populationRetraitPharmacopee(String pharmacopeeId) =>
      '/population/retrait/pharmacopees/$pharmacopeeId';
  static const String populationRetraitEstimer = '/population/retrait/estimer';

  // --- Paiements Citoyen ---
  static const String populationPaiements = '/population/paiements';
  static const String populationPaiementsMethodes =
      '/population/paiements/methodes';
  static String populationPaiementsComptesMobileMoney(String pharmacopeeId) =>
      '/population/paiements/comptes-mobile-money/$pharmacopeeId';
  static String populationPaiementCommande(String commandeId) =>
      '/population/paiements/commandes/$commandeId';

  // --- Plantes Médicinales Maliennes ---
  static const String populationPlantes = '/population/plantes';
  static String populationPlanteDetail(String id) => '/population/plantes/$id';
  static String populationPlanteConnaissances(String id) =>
      '/population/plantes/$id/connaissances';
  static String populationPlanteEtudes(String id) =>
      '/population/plantes/$id/etudes';
  static String populationPlanteProduits(String id) =>
      '/population/plantes/$id/produits';

  // --- Favoris (Bookmarks personnels) ---
  static const String populationFavoris = '/population/favoris';
  static const String populationFavorisToggle = '/population/favoris/toggle';
  static const String populationFavorisPlantes = '/population/favoris/plantes';
  static const String populationFavorisProduits = '/population/favoris/produits';
  static const String populationFavorisPharmacopees =
      '/population/favoris/pharmacopees';
  static String populationFavoriPlanteToggle(String planteId) =>
      '/population/favoris/plantes/$planteId';
  static String populationFavoriDelete(int favoriId) =>
      '/population/favoris/$favoriId';
  static const String populationFavorisCheck = '/population/favoris/check';
  static const String populationFavorisCount = '/population/favoris/count';

  // --- Profil Citoyen ---
  static const String populationProfile = '/population/profile';
  static const String populationProfileUpdate = '/population/profile/update';

  // --- Notifications & Historique ---
  static const String populationNotifications = '/population/notifications';
  static const String populationHistorique = '/population/historique';

  // ===========================================================================
  // 🌿 MODULE AGENT DE COLLECTE (Terrain - US-13 à US-17)
  // ===========================================================================

  // --- Tableau de bord & Activités ---
  static const String agentDashboard = '/agent/dashboard';
  static const String agentDashboardSummary = '/agent/dashboard/summary';

  // --- Collectes Botaniques ---
  static const String agentCollectes = '/agent/collectes';
  static String agentCollecteDetail(String id) => '/agent/collectes/$id';
  static const String agentCollectesDraft = '/agent/collectes/draft';
  static String agentCollecteRecapitulatif(String id) =>
      '/agent/collectes/$id/recapitulatif';
  static String agentCollecteSoumettre(String id) =>
      '/agent/collectes/$id/soumettre';

  // --- Médias Terrain & Enregistrement Audio des récits (US-15) ---
  static const String agentMediasUpload = '/agent/medias/upload';
  static String agentMediaDetail(String id) => '/agent/medias/$id';

  // --- Connaissances & Usages Traditionnels ---
  static const String agentConnaissances = '/agent/connaissances';

  // --- Sources & Informateurs (Tradipraticiens, Herboristes) ---
  static const String agentSources = '/agent/sources';
  static String agentSourceDetail(String id) => '/agent/sources/$id';

  // --- Noms Vernaculaires en langues locales du Mali ---
  static const String agentNomsVernaculaires = '/agent/noms-vernaculaires';

  // --- Localisation & Découpage Territorial Malien (Région, Cercle, Commune, GPS) ---
  static const String agentLocalisations = '/agent/localisations';
  static const String agentLocalisationsHierarchie =
      '/agent/localisations/hierarchie';

  // --- Référentiel des Plantes pour Agents ---
  static const String agentPlantes = '/agent/plantes';
  static const String agentMaladies = '/agent/maladies';
  static const String agentSuivi = '/agent/suivi';

  // --- Notifications & Profil Agent ---
  static const String agentNotifications = '/agent/notifications';
  static const String agentProfile = '/agent/profile';
}
