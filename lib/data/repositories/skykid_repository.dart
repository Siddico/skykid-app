import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/sky_object.dart';
import '../models/skykid_content.dart';

/// Reads the bundled content assets.
///
/// Swapping these JSON files for a remote API later only means replacing this
/// class; nothing above it knows where the data comes from.
class SkykidRepository {
  const SkykidRepository();

  static const String _skyObjectsAsset = 'assets/data/sky_objects.json';

  Future<SkykidContent> loadContent() async {
    final String raw = await rootBundle.loadString(_skyObjectsAsset);
    final Map<String, dynamic> objects = jsonDecode(raw) as Map<String, dynamic>;

    return SkykidContent(
      skyObjects: (objects['objects'] as List<dynamic>)
          .map((dynamic e) => SkyObject.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
