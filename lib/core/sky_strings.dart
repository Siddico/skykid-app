/// Every user-visible string that is not part of the fetched content.
///
/// The copy is taken verbatim from the project site. Two runtime messages are
/// adapted for a native client: the browser-only wording ("in this browser")
/// becomes "on this device".
///
/// The app is called Thuraya; the site and the repository keep the Skykid name.
abstract final class SkyStrings {
  /// The name on the launcher, the title bar and the splash.
  static const String brandName = 'Thuraya';

  /// The Arabic name the brand comes from: الثريا, the Pleiades.
  static const String brandNameArabic = 'ثريا';

  /// The app's title, written here once: the header, the task switcher and the
  /// page title all read this value, so the final wording is a one-line change.
  static const String appTitle = 'Thuraya Smart';

  static const String appDescription =
      'A two-axis alt-azimuth telescope on a tripod, driven by two geared '
      'stepper motors and an ESP32. Pick an object on your phone, and the '
      'mount slews to it and keeps it centered. The simulator below runs the '
      'real pointing math.';

  // Simulator.
  static const String simulatorHint =
      'Tap the Bluetooth icon to connect, pick an object, then tap the button '
      'on the phone. The tube and base dot move as the motors would.';
  static const String simulatorNote =
      'Planet positions use low-precision orbital elements (about 1° accuracy). '
      'The Sun is left out on purpose: never point a telescope at it without a '
      'certified solar filter.';
  static const String connect = 'Connect';
  static const String connected = 'Connected';
  static const String go = 'Go';
  static const String keepTracking = 'Keep tracking';
  static const String clock = 'Clock';
  static const String latitude = 'Lat';
  static const String longitude = 'Lon';
  static const String useMyLocation = 'Use my location';
  static const String clockRealTime = 'real time';
  static const String clock60 = '×60';
  static const String clock600 = '×600';
  static const String belowHorizonShort = 'down';
  static const String goOn = 'GO ON';
  // The label the sketch has on its phone screen, in its two weights. It is
  // part of the client's drawing, so it stays exactly as drawn.
  static const String stageLogoLight = 'SKY';
  static const String stageLogoDark = 'KID.';
  static const String readoutAzimuth = 'AZIMUTH';
  static const String readoutAltitude = 'ALTITUDE';
  static const String readoutTarget = 'TARGET';
  static const String targetNone = 'NONE';
  static const String stageLabel =
      'Interactive design sketch of the Thuraya telescope, mount and phone app';
  static const String bluetoothToggle = 'Toggle Bluetooth connection';
  static const String goToSelected = 'Go to selected object';
  static const String readoutUnknown = '–';

  // Simulator status line.
  static const String statusConnect = 'Connect your telescope to begin.';
  static String statusBelowHorizon(String name) =>
      '$name is below the horizon right now.';
  static String statusReady(String name) => 'Ready. Go on $name.';
  static String statusSlewing(String name) => 'Slewing to $name…';
  static String statusTracking(String name) => 'Tracking $name';
  static String statusPointed(String name) =>
      'Pointed at $name. Tracking is off.';
  static String statusHasSet(String name) =>
      '$name has set. Choose another object.';

  // Location. Every failure names the way out, and the action beside it opens
  // the screen that fixes it, so the user is never left on a dead end.
  static const String statusLocationUnavailable =
      'Location is not available on this device. Type latitude and longitude.';
  static const String statusLocationDenied =
      'Location permission was declined. Try again, or type latitude and '
      'longitude.';
  static const String statusLocationDeniedForever =
      'Location permission is off for this app. Open the app settings to turn '
      'it on, or type latitude and longitude.';
  static const String statusLocationServiceOff =
      'Location is turned off on this device. Open the location settings to '
      'turn it on, or type latitude and longitude.';
  static const String statusLocationNoFix =
      'No location came back in time. Try again, or type latitude and '
      'longitude.';
  static const String openAppSettings = 'Open app settings';
  static const String openLocationSettings = 'Open location settings';
  static const String tryAgain = 'Try again';
}
