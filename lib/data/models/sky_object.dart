import 'package:flutter/foundation.dart';

/// A target in the simulator: either a planet (computed from orbital elements)
/// or a fixed RA/Dec position.
@immutable
class SkyObject {
  const SkyObject({
    required this.name,
    this.planet,
    this.ra,
    this.dec,
    this.moon = false,
  });

  factory SkyObject.fromJson(Map<String, dynamic> json) {
    return SkyObject(
      name: json['name'] as String,
      planet: json['planet'] as String?,
      ra: (json['ra'] as num?)?.toDouble(),
      dec: (json['dec'] as num?)?.toDouble(),
      moon: json['moon'] as bool? ?? false,
    );
  }

  final String name;
  final String? planet;
  final double? ra;
  final double? dec;

  /// True for the Moon, whose position is computed for each instant instead of
  /// being a fixed right ascension and declination.
  final bool moon;

  bool get isPlanet => planet != null;
  bool get isMoon => moon;

  /// `o.n.split(' ')[0].toUpperCase()` from the original simulator.
  String get shortName => name.split(' ').first.toUpperCase();
}
