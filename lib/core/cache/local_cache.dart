import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'connection_status.dart';

/// Copie locale (Hive) des listes Firestore, pour les consulter hors ligne.
/// Chaque liste est enregistrée en JSON sous une clé.
abstract final class LocalCache {
  static Box<String>? _box;

  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<String>('firestore_cache');
    } catch (e) {
      // Sans cache, l'application fonctionne normalement en ligne.
      debugPrint('ERREUR CACHE : $e');
    }
  }

  /// Renvoie d'abord la copie locale, puis les données de Firestore, en
  /// mettant la copie à jour à chaque réponse du serveur.
  static Stream<List<T>> watch<T>({
    required String key,
    required Query<Map<String, dynamic>> query,
    required T Function(Map<String, dynamic> map, String id) fromMap,
  }) {
    return Stream.multi((controller) {
      final saved = _read(key);
      if (saved != null) {
        controller.add([for (final doc in saved) fromMap(doc.$2, doc.$1)]);
      }

      // includeMetadataChanges signale aussi les pertes de connexion.
      final subscription = query
          .snapshots(includeMetadataChanges: true)
          .listen(
            (snapshot) {
              final fromCache = snapshot.metadata.isFromCache;
              ConnectionStatus.report(fromCache: fromCache);

              // Hors ligne, une réponse vide ne remplace pas la copie locale.
              final hasCopy = saved != null && saved.isNotEmpty;
              if (fromCache && snapshot.docs.isEmpty && hasCopy) return;

              if (!fromCache) {
                _write(key, {for (final d in snapshot.docs) d.id: d.data()});
              }
              controller.add([
                for (final d in snapshot.docs) fromMap(d.data(), d.id),
              ]);
            },
            onError: controller.addError,
            onDone: controller.close,
          );
      controller.onCancel = subscription.cancel;
    });
  }

  static List<(String, Map<String, dynamic>)>? _read(String key) {
    final text = _box?.get(key);
    if (text == null) return null;
    try {
      return decodeDocs(text);
    } catch (e) {
      debugPrint('ERREUR LECTURE CACHE : $e');
      return null;
    }
  }

  static void _write(String key, Map<String, Map<String, dynamic>> docs) {
    final box = _box;
    if (box == null) return;
    try {
      unawaited(
        box.put(key, encodeDocs(docs)).catchError((Object e) {
          debugPrint('ERREUR ECRITURE CACHE : $e');
        }),
      );
    } catch (e) {
      debugPrint('ERREUR ECRITURE CACHE : $e');
    }
  }
}

/// JSON ne connaît pas les dates Firestore : elles deviennent {"_ts": ...}.
String encodeDocs(Map<String, Map<String, dynamic>> docs) {
  return jsonEncode(
    docs,
    toEncodable: (value) =>
        value is Timestamp ? {'_ts': value.millisecondsSinceEpoch} : '$value',
  );
}

List<(String, Map<String, dynamic>)> decodeDocs(String text) {
  final docs = jsonDecode(text) as Map<String, dynamic>;
  return [
    for (final doc in docs.entries)
      (
        doc.key,
        {
          for (final field in (doc.value as Map<String, dynamic>).entries)
            field.key: _decodeValue(field.value),
        },
      ),
  ];
}

dynamic _decodeValue(dynamic value) {
  if (value is Map && value.containsKey('_ts')) {
    return Timestamp.fromMillisecondsSinceEpoch(value['_ts'] as int);
  }
  return value;
}
