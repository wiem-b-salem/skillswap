import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Identifiant de TEST fourni par Google (aucune vraie publicité).
const String kInterstitialTestId = 'ca-app-pub-3940256099942544/1033173712';

class InterstitialAdService {
  InterstitialAdService._();

  static final InterstitialAdService instance = InterstitialAdService._();

  InterstitialAd? _ad;

  /// Charge une publicité à l'avance (appelée au démarrage et après chaque affichage).
  void load() {
    InterstitialAd.load(
      adUnitId: kInterstitialTestId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Publicité interstitielle : $error');
          _ad = null;
        },
      ),
    );
  }

  /// Affiche la publicité si elle est prête (sinon, la prépare pour la prochaine fois).
  void show() {
    final ad = _ad;
    if (ad == null) {
      load();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        load();
      },
    );
    ad.show();
    _ad = null;
  }
}
