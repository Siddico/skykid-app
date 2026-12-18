import 'package:flutter/foundation.dart';

/// A target in the simulator: either a planet (computed from orbital elements)
/// or a fixed RA/Dec position.
@immutable
class SkyObject {
  const SkyObject({required this.name, this.planet, this.ra, this.dec});

  factory SkyObject.fromJson(Map<String, dynamic> json) {
    return SkyObject(
      name: json['name'] as String,
      planet: json['planet'] as String?,
      ra: (json['ra'] as num?)?.toDouble(),
      dec: (json['dec'] as num?)?.toDouble(),
    );
  }

  final String name;
  final String? planet;
  final double? ra;
  final double? dec;

  bool get isPlanet => planet != null;

  /// `o.n.split(' ')[0].toUpperCase()` from the original simulator.
  String get shortName => name.split(' ').first.toUpperCase();
}
