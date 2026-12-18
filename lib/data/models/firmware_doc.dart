import 'package:flutter/foundation.dart';

/// A run of the firmware introduction, either plain text or inline code.
@immutable
class FirmwareSpan {
  const FirmwareSpan({required this.value, required this.isCode});

  factory FirmwareSpan.fromJson(Map<String, dynamic> json) {
    return FirmwareSpan(
      value: json['value'] as String,
      isCode: json['type'] == 'code',
    );
  }

  final String value;
  final bool isCode;
}

@immutable
class FirmwareDoc {
  const FirmwareDoc({
    required this.title,
    required this.intro,
    required this.code,
    required this.nextSteps,
  });

  factory FirmwareDoc.fromJson(Map<String, dynamic> json) {
    return FirmwareDoc(
      title: json['title'] as String,
      intro: (json['intro'] as List<dynamic>)
          .map((dynamic e) => FirmwareSpan.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      code: json['code'] as String,
      nextSteps: json['nextSteps'] as String,
    );
  }

  final String title;
  final List<FirmwareSpan> intro;
  final String code;
  final String nextSteps;
}
