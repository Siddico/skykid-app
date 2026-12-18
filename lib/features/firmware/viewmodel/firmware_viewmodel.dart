import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Holds the firmware listing and the short-lived "copied" feedback.
class FirmwareViewModel extends ChangeNotifier {
  FirmwareViewModel({required this.code});

  final String code;
  bool _copied = false;
  bool _disposed = false;

  bool get copied => _copied;

  Future<void> copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: code));
    if (_disposed) {
      return;
    }
    _copied = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (_disposed) {
      return;
    }
    _copied = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
