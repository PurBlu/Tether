// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tether';

  @override
  String get navTouchpad => 'Touchpad';

  @override
  String get navKeyboard => 'Keyboard';

  @override
  String get navDevice => 'Devices';

  @override
  String get navSettings => 'Settings';

  @override
  String connectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String get notConnected => 'Not connected';

  @override
  String get notConnectedMac => 'Mac not connected';

  @override
  String get recovering => 'Reconnecting…';

  @override
  String get sendFailedOffline => 'Send failed: not connected to a Mac';

  @override
  String get refresh => 'Refresh';

  @override
  String get clear => 'Clear';

  @override
  String get copy => 'Copy';

  @override
  String get done => 'Done';

  @override
  String get back => 'Back';

  @override
  String get online => 'Online';

  @override
  String get tpHintConnected =>
      'Single-finger move · tap to click · two-finger scroll · two-finger tap for right click · double tap to open';

  @override
  String get tpHintDisconnected =>
      'Open Devices and enable pairing mode, then select Tether in the Bluetooth list on your Mac';

  @override
  String get tpPadHintConnected => 'Drag here to control the Mac pointer';

  @override
  String get tpPadHintDisconnected => 'Not connected';

  @override
  String get tpPadLegendConnected =>
      'Tap: left click · Two-finger tap: right click · Two-finger drag: scroll';

  @override
  String get tpPadLegendDisconnected => 'Available once a Mac is connected';

  @override
  String get tpWarnNotConnected =>
      'Not connected to a Mac. Enable pairing mode under Devices first.';

  @override
  String get tpHelpTitle => 'Gestures';

  @override
  String get tpHelpMoveName => 'Single-finger drag';

  @override
  String get tpHelpMoveDesc => 'Move the pointer';

  @override
  String get tpHelpTapName => 'Single-finger tap';

  @override
  String get tpHelpTapDesc => 'Left click; tap twice to double click';

  @override
  String get tpHelpTwoTapName => 'Two-finger tap';

  @override
  String get tpHelpTwoTapDesc => 'Right click';

  @override
  String get tpHelpScrollName => 'Two-finger drag';

  @override
  String get tpHelpScrollDesc => 'Scroll the page';

  @override
  String get tpHelpDragName => 'Press and drag';

  @override
  String get tpHelpDragDesc => 'Move a window or select text';

  @override
  String get mediaVolumeDown => 'Volume −';

  @override
  String get mediaPlayPause => 'Play/Pause';

  @override
  String get mediaVolumeUp => 'Volume +';

  @override
  String get mediaMute => 'Mute';

  @override
  String get mediaFallbackNote =>
      'Media keys use the compatibility mode: F10/F11/F12/F14';

  @override
  String get kbTitle => 'Keyboard';

  @override
  String get kbImeHelpTooltip => 'Chinese input';

  @override
  String get kbWarnTitle =>
      'Chinese input requires the Unicode Hex input source';

  @override
  String get kbWarnBody =>
      'On the Mac: System Settings → Keyboard → Input Sources → Edit → add “Unicode Hex Input”, then enable the switch below. Without it, only Latin letters and symbols can be sent.';

  @override
  String get kbUnicodeSwitch => 'Unicode Hex mode enabled';

  @override
  String get kbHintZh => 'Enter text to send (Chinese supported)';

  @override
  String get kbHintAscii => 'Enter text to send (ASCII only)';

  @override
  String get kbClear => 'Clear';

  @override
  String get kbCjkWarning =>
      'Chinese text detected, but Unicode Hex mode is disabled. Nothing will be typed. Enable the switch above first.';

  @override
  String get kbPreparing => 'Preparing…';

  @override
  String kbSending(int done, int total) {
    return 'Sending $done/$total';
  }

  @override
  String get kbSend => 'Send to Mac';

  @override
  String get kbSendOffline => 'Send (not connected)';

  @override
  String get kbEnter => 'Return';

  @override
  String get kbShortcutsTitle => 'Shortcuts';

  @override
  String get kbShortcutsHint => 'Tap to send to the Mac';

  @override
  String kbSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent $count characters',
      one: 'Sent 1 character',
    );
    return '$_temp0';
  }

  @override
  String kbSentShortcut(String combo) {
    return 'Sent $combo';
  }

  @override
  String get kbSendFailed => 'Send failed: not connected';

  @override
  String get kbEmptyInput => 'Enter the text to send first';

  @override
  String get kbNotPaired => 'Not connected to a Mac. Complete pairing first.';

  @override
  String get kbImeSheetTitle => 'Typing Chinese on the Mac';

  @override
  String get kbImeStep1 =>
      '1. On the Mac, open System Settings → Keyboard → Input Sources → Edit';

  @override
  String get kbImeStep2 =>
      '2. Click +, search for Unicode, then add “Unicode Hex Input”';

  @override
  String get kbImeStep3 => '3. Switch to that input source from the menu bar';

  @override
  String get kbImeStep4 => '4. Return to this page and enable Unicode Hex mode';

  @override
  String get kbImeStep5 =>
      '5. Type Chinese text and send (about 0.2 s per character)';

  @override
  String get kbImeNote =>
      'This method relies on the macOS input source converting four hexadecimal digits into a character, so that input source must be active. Characters outside the Basic Multilingual Plane, such as most emoji, are not supported.';

  @override
  String get scCopy => 'Copy';

  @override
  String get scPaste => 'Paste';

  @override
  String get scCut => 'Cut';

  @override
  String get scSelectAll => 'Select all';

  @override
  String get scUndo => 'Undo';

  @override
  String get scRedo => 'Redo';

  @override
  String get scSave => 'Save';

  @override
  String get scFind => 'Find';

  @override
  String get scCloseWindow => 'Close window';

  @override
  String get scQuit => 'Quit app';

  @override
  String get scHide => 'Hide app';

  @override
  String get scAppSwitcher => 'App switcher';

  @override
  String get scWindowSwitcher => 'Window switcher';

  @override
  String get scSpotlight => 'Spotlight';

  @override
  String get scInputSource => 'Input source';

  @override
  String get scLockScreen => 'Lock screen';

  @override
  String get scForceQuit => 'Force quit';

  @override
  String get scScreenshotFull => 'Screenshot';

  @override
  String get scScreenshotArea => 'Screenshot area';

  @override
  String get scLineStart => 'Line start';

  @override
  String get scLineEnd => 'Line end';

  @override
  String get dvTitle => 'Devices';

  @override
  String get dvRefreshTooltip => 'Refresh status';

  @override
  String get dvRefreshed => 'Status refreshed';

  @override
  String get dvRecoveringHint =>
      'HID is still advertised; the Mac reconnects automatically after waking';

  @override
  String get dvRegisteredHint => 'HID registered, waiting for the Mac';

  @override
  String get dvUnregisteredHint => 'HID not registered. Tap the button below.';

  @override
  String get dvLogTitle => 'Diagnostic log (last 100 entries)';

  @override
  String get dvLogHint =>
      'If the pointer or keys stop responding, tap Copy and submit the log';

  @override
  String get dvLocalInfo => 'This device';

  @override
  String get dvDeviceName => 'Device name';

  @override
  String get dvBtAddress => 'Bluetooth address';

  @override
  String get dvNeedPermission => 'Bluetooth permission required';

  @override
  String get dvSystem => 'System';

  @override
  String get dvDiscoverable => 'Discoverable';

  @override
  String get dvYes => 'Yes (for 5 minutes)';

  @override
  String get dvNo => 'No';

  @override
  String get dvEnablePairing => 'Enable pairing mode';

  @override
  String get dvReenablePairing => 'Enable pairing mode again';

  @override
  String get dvPairingOn => 'Discoverable. Select Tether on your Mac.';

  @override
  String get dvPairingFail =>
      'Could not enable discovery. Check that Bluetooth is on and permissions are granted.';

  @override
  String get dvOpenBtSettings => 'Open Bluetooth settings';

  @override
  String get dvRebroadcast => 'Re-advertise HID (no re-pairing needed)';

  @override
  String get dvRebroadcastDone =>
      'Re-advertised. Select Tether in the Bluetooth list on your Mac.';

  @override
  String get dvPairStepsTitle => 'Pairing steps';

  @override
  String get dvPairStepsSub => 'About 30 seconds for the first connection';

  @override
  String get dvStep1Title => 'Tap Enable pairing mode above';

  @override
  String get dvStep1Desc =>
      'Choose Allow when the system asks to make this device discoverable';

  @override
  String get dvStep2Title => 'On the Mac: System Settings → Bluetooth';

  @override
  String get dvStep2Desc =>
      'No need to search from the phone; the Mac initiates the connection';

  @override
  String get dvStep3Title => 'Select Tether in the device list';

  @override
  String get dvStep3Desc =>
      'If it is not listed, wait 10 seconds and reopen the list';

  @override
  String get dvStep4Title => 'Accept the pairing request on the Mac';

  @override
  String get dvStep4Desc =>
      'If a pairing request also appears on the phone, allow it as well';

  @override
  String get dvStep5Title => 'Return here once it shows Connected';

  @override
  String get dvStep5Desc =>
      'macOS treats it as a standard Bluetooth keyboard and mouse';

  @override
  String get dvFaqTitle => 'Connection troubleshooting';

  @override
  String get dvFaq1Title => '① System version';

  @override
  String get dvFaq1Body =>
      'Bluetooth HID requires Android 9 or later. Devices below that version cannot support this feature.';

  @override
  String get dvFaq2Title => '② Permissions';

  @override
  String get dvFaq2Body =>
      'On MIUI, EMUI, ColorOS and similar: Settings → Apps → Tether → Permissions, allow Nearby devices, and set battery optimisation to Unrestricted.';

  @override
  String get dvFaq3Title => '③ Connection direction';

  @override
  String get dvFaq3Body =>
      'The Mac initiates the connection. The phone only needs to be discoverable; it does not search for the Mac.';

  @override
  String get dvFaq4Title => '④ Remove stale entries';

  @override
  String get dvFaq4Body =>
      'If Tether is already listed on the Mac, remove the device before pairing again. A stale entry leaves the connection at Paired, not connected.';

  @override
  String get dvFaq5Title => '⑤ System prompts';

  @override
  String get dvFaq5Body =>
      'A Bluetooth pairing request in the notification shade must be allowed. This step is the most commonly missed.';

  @override
  String get dvFaq6Title => '⑥ Interference';

  @override
  String get dvFaq6Body =>
      'Keep the phone within 3 metres of the Mac and avoid walls. Occasional instability is expected when 2.4 GHz Wi-Fi and Bluetooth are both active.';

  @override
  String get dvFaq7Title => '⑦ Connected but unresponsive';

  @override
  String get dvFaq7Body =>
      'Check the log below. No SEND entries while dragging means touch events are not arriving; SEND entries with no response on the Mac indicate a report-level problem. Copy the log for further analysis.';

  @override
  String get dvKeepAwakeTitle => 'Keep the screen on while connected';

  @override
  String get dvKeepAwakeSub =>
      'Prevents Bluetooth throttling when the phone sleeps';

  @override
  String get dvUptime => 'Connected for';

  @override
  String get dvHidState => 'HID state';

  @override
  String get dvRegistered => 'Registered';

  @override
  String get dvUnregistered => 'Not registered';

  @override
  String get dvDisconnect => 'Disconnect';

  @override
  String get dvDisconnectedToast =>
      'Disconnected. Automatic reconnection is disabled.';

  @override
  String get dvManualDisconnectHint =>
      'After a manual disconnect the app will not reconnect on its own. Use the button below to restore it.';

  @override
  String get dvReconnectPairing => 'Reconnect / enable pairing mode';

  @override
  String get dvReconnectedToast =>
      'Pairing mode enabled. Connect from the Mac.';

  @override
  String get stTitle => 'Settings';

  @override
  String get stPointerSection => 'Pointer';

  @override
  String get stPointerSub => 'Adjust pointer and scrolling response';

  @override
  String get stSpeed => 'Pointer speed';

  @override
  String get stSpeedHint1 =>
      'The slider is exponential: fine adjustment on the left, up to 8× on the right.';

  @override
  String get stSpeedHint2 =>
      'A 27-inch display typically lands between 2.5× and 4×. If 3× still feels slow, move further right.';

  @override
  String get stAccel => 'Pointer acceleration';

  @override
  String get stScrollSpeed => 'Scroll speed';

  @override
  String get stScrollHint => 'Scroll distance per unit of two-finger movement';

  @override
  String get stInvertScroll => 'Invert scroll direction';

  @override
  String get stInvertScrollSub =>
      'Enable when scrolling moves opposite to the fingers';

  @override
  String get stCalibSection => 'Axis calibration';

  @override
  String get stConnectedChip => 'Connected';

  @override
  String get stCalibButton => 'Start calibration wizard';

  @override
  String get stCalibHint =>
      'If unsure, run the wizard: confirm four directions and the switches below are corrected automatically.';

  @override
  String get stSwapXY => 'Swap X / Y axes';

  @override
  String get stSwapXYSub =>
      'Enable when vertical movement moves the pointer horizontally';

  @override
  String get stInvertX => 'Invert X axis';

  @override
  String get stInvertXSub => 'Enable when horizontal movement is reversed';

  @override
  String get stInvertY => 'Invert Y axis';

  @override
  String get stInvertYSub => 'Enable when vertical movement is reversed';

  @override
  String get stReset => 'Restore defaults';

  @override
  String get stResetDone =>
      'Axis settings and sensitivity restored to defaults';

  @override
  String get stInputSection => 'Input';

  @override
  String get stUnicode => 'Unicode Hex mode (Chinese input)';

  @override
  String get stUnicodeSub =>
      'Requires the Unicode Hex Input source on the Mac, with that source active';

  @override
  String get stMediaFallback => 'Media keys use F-keys';

  @override
  String get stMediaFallbackSub =>
      'Compatibility mode: sends F10/F11/F12/F14 when media keys do not respond';

  @override
  String get stSystemSection => 'System';

  @override
  String get stLockKeep => 'Keep connection while locked';

  @override
  String get stLockKeepSub =>
      'A foreground service and wake lock keep the link alive across screen lock and Mac sleep, without re-pairing';

  @override
  String get stLockKeepSubEnd => '(slightly higher battery use; recommended)';

  @override
  String get stLockKeepOn =>
      'Enabled: the connection is maintained while the screen is locked';

  @override
  String get stLockKeepOff =>
      'Disabled: the connection may drop while the screen is locked';

  @override
  String get stKeepAwake => 'Keep the screen on';

  @override
  String get stKeepAwakeSub => 'Prevent the display from sleeping during use';

  @override
  String get stAutoReconnect => 'Reconnect on launch';

  @override
  String get stAutoReconnectSub =>
      'Applies to cold start only; manually disconnected sessions are never restored';

  @override
  String get stAutoReconnectOn => 'The next launch will attempt to reconnect';

  @override
  String get stAutoReconnectOff => 'Automatic reconnection disabled';

  @override
  String get stAboutTitle => 'About Tether';

  @override
  String get stGainLevel1 => 'Fine: precise pixel selection on small screens';

  @override
  String get stGainLevel2 => 'Standard: close to a Mac trackpad';

  @override
  String get stGainLevel3 => 'Fast: typical for large displays';

  @override
  String get stGainLevel4 => 'Very fast: 27-inch and multi-monitor setups';

  @override
  String get stGainLevel5 => 'Maximum: 4K displays';

  @override
  String get stAccelLevel1 =>
      'Off: identical response at any speed, most predictable';

  @override
  String get stAccelLevel2 =>
      'Light: precise at low speed, slight boost when flicking';

  @override
  String get stAccelLevel3 => 'Standard: similar to a macOS trackpad';

  @override
  String get stAccelLevel4 => 'Strong: a light flick crosses half the screen';

  @override
  String get stAxisDefault => 'Default orientation';

  @override
  String get stAxisSwap => 'X/Y swapped';

  @override
  String get stAxisInvX => 'X inverted';

  @override
  String get stAxisInvY => 'Y inverted';

  @override
  String get calTitle => 'Pointer calibration';

  @override
  String calStep(int index) {
    return 'Step $index of 4';
  }

  @override
  String calFixedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count automatic corrections applied',
      one: '1 automatic correction applied',
    );
    return '$_temp0';
  }

  @override
  String calMoving(String dir) {
    return 'Moving the pointer $dir…';
  }

  @override
  String get calWatch => 'Watch the pointer on the Mac screen';

  @override
  String get calQuestion => 'Which direction did the pointer actually move?';

  @override
  String get calHowTo =>
      'Tap the button below. The app moves the pointer a fixed 40 pixels; answer after observing it.';

  @override
  String calTest(String dir) {
    return 'Test $dir';
  }

  @override
  String get calWhereNow => 'Which way did the pointer move?';

  @override
  String get calNoMovement => 'Did not move';

  @override
  String get calManualTitle =>
      'Automatic correction did not take effect. Adjust manually.';

  @override
  String get calSwapSub => 'Vertical movement produces horizontal motion';

  @override
  String get calInvXSub => 'Horizontal direction is reversed';

  @override
  String get calInvYSub => 'Vertical direction is reversed';

  @override
  String get calRetest => 'Retest';

  @override
  String get calSkip => 'Skip this step';

  @override
  String get calNeedConnection => 'Calibration requires a connected Mac';

  @override
  String get calNeedConnectionBody =>
      'Calibration relies on real pointer feedback to determine direction. Complete pairing under Devices first.';

  @override
  String get calDoneTitle => 'Calibration complete and saved';

  @override
  String get calDoneBody =>
      'All four directions matched. Re-run the wizard after changing phones or reinstalling.';

  @override
  String get calFinish => 'Finish';

  @override
  String get calAgain => 'Recalibrate';

  @override
  String get calNoMovementToast =>
      'Pointer did not move. Check that Devices shows a connection; if it does, copy the log for analysis.';

  @override
  String calCorrectToast(String dir) {
    return '$dir: direction is correct';
  }

  @override
  String get calManualFallbackToast =>
      'Automatic correction failed twice. Adjust the switches manually.';

  @override
  String get calFixInvX =>
      'Horizontal direction was reversed. Invert X axis has been enabled.';

  @override
  String get calFixInvY =>
      'Vertical direction was reversed. Invert Y axis has been enabled.';

  @override
  String get calFixSwap =>
      'Axis order was transposed. X/Y axes have been swapped.';

  @override
  String get dirRight => 'right';

  @override
  String get dirLeft => 'left';

  @override
  String get dirUp => 'up';

  @override
  String get dirDown => 'down';

  @override
  String get logTitle => 'Activity log';

  @override
  String get logCopyAll => 'Copy all';

  @override
  String get logCopied => 'Log copied to the clipboard';

  @override
  String get logEmpty => 'No entries';

  @override
  String durHours(int h, int m) {
    return '$h h $m min';
  }

  @override
  String durMinutes(int m, int s) {
    return '$m min $s s';
  }

  @override
  String durSeconds(int s) {
    return '$s s';
  }

  @override
  String get stHelpSection => 'Help';

  @override
  String get stReplayGuide => 'Replay setup guide';

  @override
  String get stReplayGuideSub =>
      'Walk through pairing and the available options again';

  @override
  String get stAboutVersion => 'Version 1.2.0';

  @override
  String get stSectionPointer => 'Pointer';

  @override
  String get stSectionCalibration => 'Calibration';

  @override
  String get stSectionInput => 'Input';

  @override
  String get stSectionConnection => 'Connection';

  @override
  String get stSectionAbout => 'About';

  @override
  String get obSkip => 'Skip';

  @override
  String get obNext => 'Next';

  @override
  String get obStart => 'Start using Tether';

  @override
  String obStep(int i, int n) {
    return 'Step $i of $n';
  }

  @override
  String get obWelcomeTitle => 'Your phone becomes the Mac\'s keyboard';

  @override
  String get obWelcomeBody =>
      'Tether exposes the phone as a standard Bluetooth keyboard and trackpad. No software is required on the Mac, and no data leaves the device.';

  @override
  String get obPoint1Title => 'Touchpad and keyboard';

  @override
  String get obPoint1Body =>
      'Gestures, 21 macOS shortcuts, free text input and a dedicated Return key.';

  @override
  String get obPoint2Title => 'Chinese input';

  @override
  String get obPoint2Body =>
      'Available through the macOS Unicode Hex Input source, with setup guidance in the app.';

  @override
  String get obPoint3Title => 'Stable connection';

  @override
  String get obPoint3Body =>
      'The connection survives screen lock and recovers automatically after a drop.';

  @override
  String get obPairTitle => 'Pair with your Mac';

  @override
  String get obPairBody =>
      'Tap the button and allow the system prompt. Then select Tether under System Settings → Bluetooth on the Mac.';

  @override
  String get obPairAction => 'Enable pairing mode';

  @override
  String get obPairWaiting => 'Waiting for the Mac to connect…';

  @override
  String get obPairDone => 'The Mac is connected.';

  @override
  String get obPairTip =>
      'The Mac initiates the connection; the phone only advertises itself.';

  @override
  String get obDoneTitle => 'Setup complete';

  @override
  String get obDoneBody =>
      'Pointer speed, scrolling, axis calibration and input options can be adjusted at any time in Settings.';

  @override
  String get obDoneHint => 'Open Settings → Help to run this guide again.';
}
