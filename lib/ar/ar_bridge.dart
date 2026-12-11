import 'dart:convert';

import 'package:flutter_embed_unity/flutter_embed_unity.dart';

import '../models/product.dart';

/// The contract between Flutter and the Unity AR project
/// (`FlutterARBridge.cs` in the Unity project).
///
/// FLUTTER -> UNITY  (via `sendToUnity`)
///   GameObject : [unityObject]   ("FlutterBridge", created automatically)
///   ShowProduct: [showMethod]    payload {"arModel": "Chair", "id": "walnut_curve_armchair"}
///                                Unity matches `arModel` to a prefab name.
///   Clear      : [clearMethod]   closes AR and removes the placed product.
///
/// UNITY -> FLUTTER  (via `SendToFlutter.Send`)
///   {"event": "ready" | "loaded" | "placed" | "closed" | "error",
///    "message": "optional text"}
///   "ready"  - Unity has started and can take ShowProduct (sent once).
///   "loaded" - the product was found and the AR scan started.
///   "placed" - the user placed the product.
///   "closed" - the user pressed Unity's Back button (Flutter pops the screen).
///   "error"  - `message` explains; Flutter shows it.
class ArBridge {
  ArBridge._();

  static const unityObject = 'FlutterBridge';
  static const showMethod = 'ShowProduct';
  static const clearMethod = 'Clear';

  /// Unity stays loaded after the first AR screen, and only announces "ready"
  /// once, so remember it for later screens.
  static bool unityReady = false;

  static void showProduct(Product p) {
    sendToUnity(
      unityObject,
      showMethod,
      jsonEncode({if (p.arModel != null) 'arModel': p.arModel, 'id': p.id}),
    );
  }

  static void clear() => sendToUnity(unityObject, clearMethod, '');

  /// Parses a message from Unity. Plain strings (e.g. "ready") are accepted
  /// too.
  static ArEvent parse(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is Map) {
        return ArEvent(
          '${data['event'] ?? ''}'.toLowerCase(),
          data['message'] as String?,
        );
      }
    } on FormatException {
      // Not JSON: treat the whole string as the event name.
    }
    return ArEvent(raw.trim().toLowerCase(), null);
  }
}

class ArEvent {
  const ArEvent(this.name, this.message);

  final String name;
  final String? message;
}
