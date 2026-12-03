import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tether'**
  String get appTitle;

  /// No description provided for @navTouchpad.
  ///
  /// In en, this message translates to:
  /// **'Touchpad'**
  String get navTouchpad;

  /// No description provided for @navKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get navKeyboard;

  /// No description provided for @navDevice.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get navDevice;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String connectedTo(String name);

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @notConnectedMac.
  ///
  /// In en, this message translates to:
  /// **'Mac not connected'**
  String get notConnectedMac;

  /// No description provided for @recovering.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get recovering;

  /// No description provided for @sendFailedOffline.
  ///
  /// In en, this message translates to:
  /// **'Send failed: not connected to a Mac'**
  String get sendFailedOffline;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @tpHintConnected.
  ///
  /// In en, this message translates to:
  /// **'Single-finger move · tap to click · two-finger scroll · two-finger tap for right click · double tap to open'**
  String get tpHintConnected;

  /// No description provided for @tpHintDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Open Devices and enable pairing mode, then select Tether in the Bluetooth list on your Mac'**
  String get tpHintDisconnected;

  /// No description provided for @tpPadHintConnected.
  ///
  /// In en, this message translates to:
  /// **'Drag here to control the Mac pointer'**
  String get tpPadHintConnected;

  /// No description provided for @tpPadHintDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get tpPadHintDisconnected;

  /// No description provided for @tpPadLegendConnected.
  ///
  /// In en, this message translates to:
  /// **'Tap: left click · Two-finger tap: right click · Two-finger drag: scroll'**
  String get tpPadLegendConnected;

  /// No description provided for @tpPadLegendDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Available once a Mac is connected'**
  String get tpPadLegendDisconnected;

  /// No description provided for @tpWarnNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a Mac. Enable pairing mode under Devices first.'**
  String get tpWarnNotConnected;

  /// No description provided for @tpHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Gestures'**
  String get tpHelpTitle;

  /// No description provided for @tpHelpMoveName.
  ///
  /// In en, this message translates to:
  /// **'Single-finger drag'**
  String get tpHelpMoveName;

  /// No description provided for @tpHelpMoveDesc.
  ///
  /// In en, this message translates to:
  /// **'Move the pointer'**
  String get tpHelpMoveDesc;

  /// No description provided for @tpHelpTapName.
  ///
  /// In en, this message translates to:
  /// **'Single-finger tap'**
  String get tpHelpTapName;

  /// No description provided for @tpHelpTapDesc.
  ///
  /// In en, this message translates to:
  /// **'Left click; tap twice to double click'**
  String get tpHelpTapDesc;

  /// No description provided for @tpHelpTwoTapName.
  ///
  /// In en, this message translates to:
  /// **'Two-finger tap'**
  String get tpHelpTwoTapName;

  /// No description provided for @tpHelpTwoTapDesc.
  ///
  /// In en, this message translates to:
  /// **'Right click'**
  String get tpHelpTwoTapDesc;

  /// No description provided for @tpHelpScrollName.
  ///
  /// In en, this message translates to:
  /// **'Two-finger drag'**
  String get tpHelpScrollName;

  /// No description provided for @tpHelpScrollDesc.
  ///
  /// In en, this message translates to:
  /// **'Scroll the page'**
  String get tpHelpScrollDesc;

  /// No description provided for @tpHelpDragName.
  ///
  /// In en, this message translates to:
  /// **'Press and drag'**
  String get tpHelpDragName;

  /// No description provided for @tpHelpDragDesc.
  ///
  /// In en, this message translates to:
  /// **'Move a window or select text'**
  String get tpHelpDragDesc;

  /// No description provided for @mediaVolumeDown.
  ///
  /// In en, this message translates to:
  /// **'Volume −'**
  String get mediaVolumeDown;

  /// No description provided for @mediaPlayPause.
  ///
  /// In en, this message translates to:
  /// **'Play/Pause'**
  String get mediaPlayPause;

  /// No description provided for @mediaVolumeUp.
  ///
  /// In en, this message translates to:
  /// **'Volume +'**
  String get mediaVolumeUp;

  /// No description provided for @mediaMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mediaMute;

  /// No description provided for @mediaFallbackNote.
  ///
  /// In en, this message translates to:
  /// **'Media keys use the compatibility mode: F10/F11/F12/F14'**
  String get mediaFallbackNote;

  /// No description provided for @kbTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get kbTitle;

  /// No description provided for @kbImeHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Chinese input'**
  String get kbImeHelpTooltip;

  /// No description provided for @kbWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Chinese input requires the Unicode Hex input source'**
  String get kbWarnTitle;

  /// No description provided for @kbWarnBody.
  ///
  /// In en, this message translates to:
  /// **'On the Mac: System Settings → Keyboard → Input Sources → Edit → add “Unicode Hex Input”, then enable the switch below. Without it, only Latin letters and symbols can be sent.'**
  String get kbWarnBody;

  /// No description provided for @kbUnicodeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Unicode Hex mode enabled'**
  String get kbUnicodeSwitch;

  /// No description provided for @kbHintZh.
  ///
  /// In en, this message translates to:
  /// **'Enter text to send (Chinese supported)'**
  String get kbHintZh;

  /// No description provided for @kbHintAscii.
  ///
  /// In en, this message translates to:
  /// **'Enter text to send (ASCII only)'**
  String get kbHintAscii;

  /// No description provided for @kbClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get kbClear;

  /// No description provided for @kbCjkWarning.
  ///
  /// In en, this message translates to:
  /// **'Chinese text detected, but Unicode Hex mode is disabled. Nothing will be typed. Enable the switch above first.'**
  String get kbCjkWarning;

  /// No description provided for @kbPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get kbPreparing;

  /// No description provided for @kbSending.
  ///
  /// In en, this message translates to:
  /// **'Sending {done}/{total}'**
  String kbSending(int done, int total);

  /// No description provided for @kbSend.
  ///
  /// In en, this message translates to:
  /// **'Send to Mac'**
  String get kbSend;

  /// No description provided for @kbSendOffline.
  ///
  /// In en, this message translates to:
  /// **'Send (not connected)'**
  String get kbSendOffline;

  /// No description provided for @kbEnter.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get kbEnter;

  /// No description provided for @kbShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get kbShortcutsTitle;

  /// No description provided for @kbShortcutsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to send to the Mac'**
  String get kbShortcutsHint;

  /// No description provided for @kbSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sent 1 character} other{Sent {count} characters}}'**
  String kbSent(int count);

  /// No description provided for @kbSentShortcut.
  ///
  /// In en, this message translates to:
  /// **'Sent {combo}'**
  String kbSentShortcut(String combo);

  /// No description provided for @kbSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Send failed: not connected'**
  String get kbSendFailed;

  /// No description provided for @kbEmptyInput.
  ///
  /// In en, this message translates to:
  /// **'Enter the text to send first'**
  String get kbEmptyInput;

  /// No description provided for @kbNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a Mac. Complete pairing first.'**
  String get kbNotPaired;

  /// No description provided for @kbImeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Typing Chinese on the Mac'**
  String get kbImeSheetTitle;

  /// No description provided for @kbImeStep1.
  ///
  /// In en, this message translates to:
  /// **'1. On the Mac, open System Settings → Keyboard → Input Sources → Edit'**
  String get kbImeStep1;

  /// No description provided for @kbImeStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Click +, search for Unicode, then add “Unicode Hex Input”'**
  String get kbImeStep2;

  /// No description provided for @kbImeStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Switch to that input source from the menu bar'**
  String get kbImeStep3;

  /// No description provided for @kbImeStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Return to this page and enable Unicode Hex mode'**
  String get kbImeStep4;

  /// No description provided for @kbImeStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Type Chinese text and send (about 0.2 s per character)'**
  String get kbImeStep5;

  /// No description provided for @kbImeNote.
  ///
  /// In en, this message translates to:
  /// **'This method relies on the macOS input source converting four hexadecimal digits into a character, so that input source must be active. Characters outside the Basic Multilingual Plane, such as most emoji, are not supported.'**
  String get kbImeNote;

  /// No description provided for @scCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get scCopy;

  /// No description provided for @scPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get scPaste;

  /// No description provided for @scCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get scCut;

  /// No description provided for @scSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get scSelectAll;

  /// No description provided for @scUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get scUndo;

  /// No description provided for @scRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get scRedo;

  /// No description provided for @scSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get scSave;

  /// No description provided for @scFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get scFind;

  /// No description provided for @scCloseWindow.
  ///
  /// In en, this message translates to:
  /// **'Close window'**
  String get scCloseWindow;

  /// No description provided for @scQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit app'**
  String get scQuit;

  /// No description provided for @scHide.
  ///
  /// In en, this message translates to:
  /// **'Hide app'**
  String get scHide;

  /// No description provided for @scAppSwitcher.
  ///
  /// In en, this message translates to:
  /// **'App switcher'**
  String get scAppSwitcher;

  /// No description provided for @scWindowSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Window switcher'**
  String get scWindowSwitcher;

  /// No description provided for @scSpotlight.
  ///
  /// In en, this message translates to:
  /// **'Spotlight'**
  String get scSpotlight;

  /// No description provided for @scInputSource.
  ///
  /// In en, this message translates to:
  /// **'Input source'**
  String get scInputSource;

  /// No description provided for @scLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get scLockScreen;

  /// No description provided for @scForceQuit.
  ///
  /// In en, this message translates to:
  /// **'Force quit'**
  String get scForceQuit;

  /// No description provided for @scScreenshotFull.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get scScreenshotFull;

  /// No description provided for @scScreenshotArea.
  ///
  /// In en, this message translates to:
  /// **'Screenshot area'**
  String get scScreenshotArea;

  /// No description provided for @scLineStart.
  ///
  /// In en, this message translates to:
  /// **'Line start'**
  String get scLineStart;

  /// No description provided for @scLineEnd.
  ///
  /// In en, this message translates to:
  /// **'Line end'**
  String get scLineEnd;

  /// No description provided for @dvTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get dvTitle;

  /// No description provided for @dvRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get dvRefreshTooltip;

  /// No description provided for @dvRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Status refreshed'**
  String get dvRefreshed;

  /// No description provided for @dvRecoveringHint.
  ///
  /// In en, this message translates to:
  /// **'HID is still advertised; the Mac reconnects automatically after waking'**
  String get dvRecoveringHint;

  /// No description provided for @dvRegisteredHint.
  ///
  /// In en, this message translates to:
  /// **'HID registered, waiting for the Mac'**
  String get dvRegisteredHint;

  /// No description provided for @dvUnregisteredHint.
  ///
  /// In en, this message translates to:
  /// **'HID not registered. Tap the button below.'**
  String get dvUnregisteredHint;

  /// No description provided for @dvLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log (last 100 entries)'**
  String get dvLogTitle;

  /// No description provided for @dvLogHint.
  ///
  /// In en, this message translates to:
  /// **'If the pointer or keys stop responding, tap Copy and submit the log'**
  String get dvLogHint;

  /// No description provided for @dvLocalInfo.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get dvLocalInfo;

  /// No description provided for @dvDeviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get dvDeviceName;

  /// No description provided for @dvBtAddress.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth address'**
  String get dvBtAddress;

  /// No description provided for @dvNeedPermission.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission required'**
  String get dvNeedPermission;

  /// No description provided for @dvSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get dvSystem;

  /// No description provided for @dvDiscoverable.
  ///
  /// In en, this message translates to:
  /// **'Discoverable'**
  String get dvDiscoverable;

  /// No description provided for @dvYes.
  ///
  /// In en, this message translates to:
  /// **'Yes (for 5 minutes)'**
  String get dvYes;

  /// No description provided for @dvNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get dvNo;

  /// No description provided for @dvEnablePairing.
  ///
  /// In en, this message translates to:
  /// **'Enable pairing mode'**
  String get dvEnablePairing;

  /// No description provided for @dvReenablePairing.
  ///
  /// In en, this message translates to:
  /// **'Enable pairing mode again'**
  String get dvReenablePairing;

  /// No description provided for @dvPairingOn.
  ///
  /// In en, this message translates to:
  /// **'Discoverable. Select Tether on your Mac.'**
  String get dvPairingOn;

  /// No description provided for @dvPairingFail.
  ///
  /// In en, this message translates to:
  /// **'Could not enable discovery. Check that Bluetooth is on and permissions are granted.'**
  String get dvPairingFail;

  /// No description provided for @dvOpenBtSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Bluetooth settings'**
  String get dvOpenBtSettings;

  /// No description provided for @dvRebroadcast.
  ///
  /// In en, this message translates to:
  /// **'Re-advertise HID (no re-pairing needed)'**
  String get dvRebroadcast;

  /// No description provided for @dvRebroadcastDone.
  ///
  /// In en, this message translates to:
  /// **'Re-advertised. Select Tether in the Bluetooth list on your Mac.'**
  String get dvRebroadcastDone;

  /// No description provided for @dvPairStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing steps'**
  String get dvPairStepsTitle;

  /// No description provided for @dvPairStepsSub.
  ///
  /// In en, this message translates to:
  /// **'About 30 seconds for the first connection'**
  String get dvPairStepsSub;

  /// No description provided for @dvStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Tap Enable pairing mode above'**
  String get dvStep1Title;

  /// No description provided for @dvStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Choose Allow when the system asks to make this device discoverable'**
  String get dvStep1Desc;

  /// No description provided for @dvStep2Title.
  ///
  /// In en, this message translates to:
  /// **'On the Mac: System Settings → Bluetooth'**
  String get dvStep2Title;

  /// No description provided for @dvStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'No need to search from the phone; the Mac initiates the connection'**
  String get dvStep2Desc;

  /// No description provided for @dvStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Select Tether in the device list'**
  String get dvStep3Title;

  /// No description provided for @dvStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'If it is not listed, wait 10 seconds and reopen the list'**
  String get dvStep3Desc;

  /// No description provided for @dvStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Accept the pairing request on the Mac'**
  String get dvStep4Title;

  /// No description provided for @dvStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'If a pairing request also appears on the phone, allow it as well'**
  String get dvStep4Desc;

  /// No description provided for @dvStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Return here once it shows Connected'**
  String get dvStep5Title;

  /// No description provided for @dvStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'macOS treats it as a standard Bluetooth keyboard and mouse'**
  String get dvStep5Desc;

  /// No description provided for @dvFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection troubleshooting'**
  String get dvFaqTitle;

  /// No description provided for @dvFaq1Title.
  ///
  /// In en, this message translates to:
  /// **'① System version'**
  String get dvFaq1Title;

  /// No description provided for @dvFaq1Body.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth HID requires Android 9 or later. Devices below that version cannot support this feature.'**
  String get dvFaq1Body;

  /// No description provided for @dvFaq2Title.
  ///
  /// In en, this message translates to:
  /// **'② Permissions'**
  String get dvFaq2Title;

  /// No description provided for @dvFaq2Body.
  ///
  /// In en, this message translates to:
  /// **'On MIUI, EMUI, ColorOS and similar: Settings → Apps → Tether → Permissions, allow Nearby devices, and set battery optimisation to Unrestricted.'**
  String get dvFaq2Body;

  /// No description provided for @dvFaq3Title.
  ///
  /// In en, this message translates to:
  /// **'③ Connection direction'**
  String get dvFaq3Title;

  /// No description provided for @dvFaq3Body.
  ///
  /// In en, this message translates to:
  /// **'The Mac initiates the connection. The phone only needs to be discoverable; it does not search for the Mac.'**
  String get dvFaq3Body;

  /// No description provided for @dvFaq4Title.
  ///
  /// In en, this message translates to:
  /// **'④ Remove stale entries'**
  String get dvFaq4Title;

  /// No description provided for @dvFaq4Body.
  ///
  /// In en, this message translates to:
  /// **'If Tether is already listed on the Mac, remove the device before pairing again. A stale entry leaves the connection at Paired, not connected.'**
  String get dvFaq4Body;

  /// No description provided for @dvFaq5Title.
  ///
  /// In en, this message translates to:
  /// **'⑤ System prompts'**
  String get dvFaq5Title;

  /// No description provided for @dvFaq5Body.
  ///
  /// In en, this message translates to:
  /// **'A Bluetooth pairing request in the notification shade must be allowed. This step is the most commonly missed.'**
  String get dvFaq5Body;

  /// No description provided for @dvFaq6Title.
  ///
  /// In en, this message translates to:
  /// **'⑥ Interference'**
  String get dvFaq6Title;

  /// No description provided for @dvFaq6Body.
  ///
  /// In en, this message translates to:
  /// **'Keep the phone within 3 metres of the Mac and avoid walls. Occasional instability is expected when 2.4 GHz Wi-Fi and Bluetooth are both active.'**
  String get dvFaq6Body;

  /// No description provided for @dvFaq7Title.
  ///
  /// In en, this message translates to:
  /// **'⑦ Connected but unresponsive'**
  String get dvFaq7Title;

  /// No description provided for @dvFaq7Body.
  ///
  /// In en, this message translates to:
  /// **'Check the log below. No SEND entries while dragging means touch events are not arriving; SEND entries with no response on the Mac indicate a report-level problem. Copy the log for further analysis.'**
  String get dvFaq7Body;

  /// No description provided for @dvKeepAwakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on while connected'**
  String get dvKeepAwakeTitle;

  /// No description provided for @dvKeepAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'Prevents Bluetooth throttling when the phone sleeps'**
  String get dvKeepAwakeSub;

  /// No description provided for @dvUptime.
  ///
  /// In en, this message translates to:
  /// **'Connected for'**
  String get dvUptime;

  /// No description provided for @dvHidState.
  ///
  /// In en, this message translates to:
  /// **'HID state'**
  String get dvHidState;

  /// No description provided for @dvRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get dvRegistered;

  /// No description provided for @dvUnregistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get dvUnregistered;

  /// No description provided for @dvDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get dvDisconnect;

  /// No description provided for @dvDisconnectedToast.
  ///
  /// In en, this message translates to:
  /// **'Disconnected. Automatic reconnection is disabled.'**
  String get dvDisconnectedToast;

  /// No description provided for @dvManualDisconnectHint.
  ///
  /// In en, this message translates to:
  /// **'After a manual disconnect the app will not reconnect on its own. Use the button below to restore it.'**
  String get dvManualDisconnectHint;

  /// No description provided for @dvReconnectPairing.
  ///
  /// In en, this message translates to:
  /// **'Reconnect / enable pairing mode'**
  String get dvReconnectPairing;

  /// No description provided for @dvReconnectedToast.
  ///
  /// In en, this message translates to:
  /// **'Pairing mode enabled. Connect from the Mac.'**
  String get dvReconnectedToast;

  /// No description provided for @stTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get stTitle;

  /// No description provided for @stPointerSection.
  ///
  /// In en, this message translates to:
  /// **'Pointer'**
  String get stPointerSection;

  /// No description provided for @stPointerSub.
  ///
  /// In en, this message translates to:
  /// **'Adjust pointer and scrolling response'**
  String get stPointerSub;

  /// No description provided for @stSpeed.
  ///
  /// In en, this message translates to:
  /// **'Pointer speed'**
  String get stSpeed;

  /// No description provided for @stSpeedHint1.
  ///
  /// In en, this message translates to:
  /// **'The slider is exponential: fine adjustment on the left, up to 8× on the right.'**
  String get stSpeedHint1;

  /// No description provided for @stSpeedHint2.
  ///
  /// In en, this message translates to:
  /// **'A 27-inch display typically lands between 2.5× and 4×. If 3× still feels slow, move further right.'**
  String get stSpeedHint2;

  /// No description provided for @stAccel.
  ///
  /// In en, this message translates to:
  /// **'Pointer acceleration'**
  String get stAccel;

  /// No description provided for @stScrollSpeed.
  ///
  /// In en, this message translates to:
  /// **'Scroll speed'**
  String get stScrollSpeed;

  /// No description provided for @stScrollHint.
  ///
  /// In en, this message translates to:
  /// **'Scroll distance per unit of two-finger movement'**
  String get stScrollHint;

  /// No description provided for @stInvertScroll.
  ///
  /// In en, this message translates to:
  /// **'Invert scroll direction'**
  String get stInvertScroll;

  /// No description provided for @stInvertScrollSub.
  ///
  /// In en, this message translates to:
  /// **'Enable when scrolling moves opposite to the fingers'**
  String get stInvertScrollSub;

  /// No description provided for @stCalibSection.
  ///
  /// In en, this message translates to:
  /// **'Axis calibration'**
  String get stCalibSection;

  /// No description provided for @stConnectedChip.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get stConnectedChip;

  /// No description provided for @stCalibButton.
  ///
  /// In en, this message translates to:
  /// **'Start calibration wizard'**
  String get stCalibButton;

  /// No description provided for @stCalibHint.
  ///
  /// In en, this message translates to:
  /// **'If unsure, run the wizard: confirm four directions and the switches below are corrected automatically.'**
  String get stCalibHint;

  /// No description provided for @stSwapXY.
  ///
  /// In en, this message translates to:
  /// **'Swap X / Y axes'**
  String get stSwapXY;

  /// No description provided for @stSwapXYSub.
  ///
  /// In en, this message translates to:
  /// **'Enable when vertical movement moves the pointer horizontally'**
  String get stSwapXYSub;

  /// No description provided for @stInvertX.
  ///
  /// In en, this message translates to:
  /// **'Invert X axis'**
  String get stInvertX;

  /// No description provided for @stInvertXSub.
  ///
  /// In en, this message translates to:
  /// **'Enable when horizontal movement is reversed'**
  String get stInvertXSub;

  /// No description provided for @stInvertY.
  ///
  /// In en, this message translates to:
  /// **'Invert Y axis'**
  String get stInvertY;

  /// No description provided for @stInvertYSub.
  ///
  /// In en, this message translates to:
  /// **'Enable when vertical movement is reversed'**
  String get stInvertYSub;

  /// No description provided for @stReset.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get stReset;

  /// No description provided for @stResetDone.
  ///
  /// In en, this message translates to:
  /// **'Axis settings and sensitivity restored to defaults'**
  String get stResetDone;

  /// No description provided for @stInputSection.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get stInputSection;

  /// No description provided for @stUnicode.
  ///
  /// In en, this message translates to:
  /// **'Unicode Hex mode (Chinese input)'**
  String get stUnicode;

  /// No description provided for @stUnicodeSub.
  ///
  /// In en, this message translates to:
  /// **'Requires the Unicode Hex Input source on the Mac, with that source active'**
  String get stUnicodeSub;

  /// No description provided for @stMediaFallback.
  ///
  /// In en, this message translates to:
  /// **'Media keys use F-keys'**
  String get stMediaFallback;

  /// No description provided for @stMediaFallbackSub.
  ///
  /// In en, this message translates to:
  /// **'Compatibility mode: sends F10/F11/F12/F14 when media keys do not respond'**
  String get stMediaFallbackSub;

  /// No description provided for @stSystemSection.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get stSystemSection;

  /// No description provided for @stLockKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep connection while locked'**
  String get stLockKeep;

  /// No description provided for @stLockKeepSub.
  ///
  /// In en, this message translates to:
  /// **'A foreground service and wake lock keep the link alive across screen lock and Mac sleep, without re-pairing'**
  String get stLockKeepSub;

  /// No description provided for @stLockKeepSubEnd.
  ///
  /// In en, this message translates to:
  /// **'(slightly higher battery use; recommended)'**
  String get stLockKeepSubEnd;

  /// No description provided for @stLockKeepOn.
  ///
  /// In en, this message translates to:
  /// **'Enabled: the connection is maintained while the screen is locked'**
  String get stLockKeepOn;

  /// No description provided for @stLockKeepOff.
  ///
  /// In en, this message translates to:
  /// **'Disabled: the connection may drop while the screen is locked'**
  String get stLockKeepOff;

  /// No description provided for @stKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get stKeepAwake;

  /// No description provided for @stKeepAwakeSub.
  ///
  /// In en, this message translates to:
  /// **'Prevent the display from sleeping during use'**
  String get stKeepAwakeSub;

  /// No description provided for @stAutoReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect on launch'**
  String get stAutoReconnect;

  /// No description provided for @stAutoReconnectSub.
  ///
  /// In en, this message translates to:
  /// **'Applies to cold start only; manually disconnected sessions are never restored'**
  String get stAutoReconnectSub;

  /// No description provided for @stAutoReconnectOn.
  ///
  /// In en, this message translates to:
  /// **'The next launch will attempt to reconnect'**
  String get stAutoReconnectOn;

  /// No description provided for @stAutoReconnectOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic reconnection disabled'**
  String get stAutoReconnectOff;

  /// No description provided for @stAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Tether'**
  String get stAboutTitle;

  /// No description provided for @stGainLevel1.
  ///
  /// In en, this message translates to:
  /// **'Fine: precise pixel selection on small screens'**
  String get stGainLevel1;

  /// No description provided for @stGainLevel2.
  ///
  /// In en, this message translates to:
  /// **'Standard: close to a Mac trackpad'**
  String get stGainLevel2;

  /// No description provided for @stGainLevel3.
  ///
  /// In en, this message translates to:
  /// **'Fast: typical for large displays'**
  String get stGainLevel3;

  /// No description provided for @stGainLevel4.
  ///
  /// In en, this message translates to:
  /// **'Very fast: 27-inch and multi-monitor setups'**
  String get stGainLevel4;

  /// No description provided for @stGainLevel5.
  ///
  /// In en, this message translates to:
  /// **'Maximum: 4K displays'**
  String get stGainLevel5;

  /// No description provided for @stAccelLevel1.
  ///
  /// In en, this message translates to:
  /// **'Off: identical response at any speed, most predictable'**
  String get stAccelLevel1;

  /// No description provided for @stAccelLevel2.
  ///
  /// In en, this message translates to:
  /// **'Light: precise at low speed, slight boost when flicking'**
  String get stAccelLevel2;

  /// No description provided for @stAccelLevel3.
  ///
  /// In en, this message translates to:
  /// **'Standard: similar to a macOS trackpad'**
  String get stAccelLevel3;

  /// No description provided for @stAccelLevel4.
  ///
  /// In en, this message translates to:
  /// **'Strong: a light flick crosses half the screen'**
  String get stAccelLevel4;

  /// No description provided for @stAxisDefault.
  ///
  /// In en, this message translates to:
  /// **'Default orientation'**
  String get stAxisDefault;

  /// No description provided for @stAxisSwap.
  ///
  /// In en, this message translates to:
  /// **'X/Y swapped'**
  String get stAxisSwap;

  /// No description provided for @stAxisInvX.
  ///
  /// In en, this message translates to:
  /// **'X inverted'**
  String get stAxisInvX;

  /// No description provided for @stAxisInvY.
  ///
  /// In en, this message translates to:
  /// **'Y inverted'**
  String get stAxisInvY;

  /// No description provided for @calTitle.
  ///
  /// In en, this message translates to:
  /// **'Pointer calibration'**
  String get calTitle;

  /// No description provided for @calStep.
  ///
  /// In en, this message translates to:
  /// **'Step {index} of 4'**
  String calStep(int index);

  /// No description provided for @calFixedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 automatic correction applied} other{{count} automatic corrections applied}}'**
  String calFixedTimes(int count);

  /// No description provided for @calMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving the pointer {dir}…'**
  String calMoving(String dir);

  /// No description provided for @calWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch the pointer on the Mac screen'**
  String get calWatch;

  /// No description provided for @calQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which direction did the pointer actually move?'**
  String get calQuestion;

  /// No description provided for @calHowTo.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below. The app moves the pointer a fixed 40 pixels; answer after observing it.'**
  String get calHowTo;

  /// No description provided for @calTest.
  ///
  /// In en, this message translates to:
  /// **'Test {dir}'**
  String calTest(String dir);

  /// No description provided for @calWhereNow.
  ///
  /// In en, this message translates to:
  /// **'Which way did the pointer move?'**
  String get calWhereNow;

  /// No description provided for @calNoMovement.
  ///
  /// In en, this message translates to:
  /// **'Did not move'**
  String get calNoMovement;

  /// No description provided for @calManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic correction did not take effect. Adjust manually.'**
  String get calManualTitle;

  /// No description provided for @calSwapSub.
  ///
  /// In en, this message translates to:
  /// **'Vertical movement produces horizontal motion'**
  String get calSwapSub;

  /// No description provided for @calInvXSub.
  ///
  /// In en, this message translates to:
  /// **'Horizontal direction is reversed'**
  String get calInvXSub;

  /// No description provided for @calInvYSub.
  ///
  /// In en, this message translates to:
  /// **'Vertical direction is reversed'**
  String get calInvYSub;

  /// No description provided for @calRetest.
  ///
  /// In en, this message translates to:
  /// **'Retest'**
  String get calRetest;

  /// No description provided for @calSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this step'**
  String get calSkip;

  /// No description provided for @calNeedConnection.
  ///
  /// In en, this message translates to:
  /// **'Calibration requires a connected Mac'**
  String get calNeedConnection;

  /// No description provided for @calNeedConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Calibration relies on real pointer feedback to determine direction. Complete pairing under Devices first.'**
  String get calNeedConnectionBody;

  /// No description provided for @calDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Calibration complete and saved'**
  String get calDoneTitle;

  /// No description provided for @calDoneBody.
  ///
  /// In en, this message translates to:
  /// **'All four directions matched. Re-run the wizard after changing phones or reinstalling.'**
  String get calDoneBody;

  /// No description provided for @calFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get calFinish;

  /// No description provided for @calAgain.
  ///
  /// In en, this message translates to:
  /// **'Recalibrate'**
  String get calAgain;

  /// No description provided for @calNoMovementToast.
  ///
  /// In en, this message translates to:
  /// **'Pointer did not move. Check that Devices shows a connection; if it does, copy the log for analysis.'**
  String get calNoMovementToast;

  /// No description provided for @calCorrectToast.
  ///
  /// In en, this message translates to:
  /// **'{dir}: direction is correct'**
  String calCorrectToast(String dir);

  /// No description provided for @calManualFallbackToast.
  ///
  /// In en, this message translates to:
  /// **'Automatic correction failed twice. Adjust the switches manually.'**
  String get calManualFallbackToast;

  /// No description provided for @calFixInvX.
  ///
  /// In en, this message translates to:
  /// **'Horizontal direction was reversed. Invert X axis has been enabled.'**
  String get calFixInvX;

  /// No description provided for @calFixInvY.
  ///
  /// In en, this message translates to:
  /// **'Vertical direction was reversed. Invert Y axis has been enabled.'**
  String get calFixInvY;

  /// No description provided for @calFixSwap.
  ///
  /// In en, this message translates to:
  /// **'Axis order was transposed. X/Y axes have been swapped.'**
  String get calFixSwap;

  /// No description provided for @dirRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get dirRight;

  /// No description provided for @dirLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get dirLeft;

  /// No description provided for @dirUp.
  ///
  /// In en, this message translates to:
  /// **'up'**
  String get dirUp;

  /// No description provided for @dirDown.
  ///
  /// In en, this message translates to:
  /// **'down'**
  String get dirDown;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get logTitle;

  /// No description provided for @logCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get logCopyAll;

  /// No description provided for @logCopied.
  ///
  /// In en, this message translates to:
  /// **'Log copied to the clipboard'**
  String get logCopied;

  /// No description provided for @logEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get logEmpty;

  /// No description provided for @durHours.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durHours(int h, int m);

  /// No description provided for @durMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} min {s} s'**
  String durMinutes(int m, int s);

  /// No description provided for @durSeconds.
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String durSeconds(int s);

  /// No description provided for @stHelpSection.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get stHelpSection;

  /// No description provided for @stReplayGuide.
  ///
  /// In en, this message translates to:
  /// **'Replay setup guide'**
  String get stReplayGuide;

  /// No description provided for @stReplayGuideSub.
  ///
  /// In en, this message translates to:
  /// **'Walk through pairing and the available options again'**
  String get stReplayGuideSub;

  /// No description provided for @stAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.2.0'**
  String get stAboutVersion;

  /// No description provided for @stSectionPointer.
  ///
  /// In en, this message translates to:
  /// **'Pointer'**
  String get stSectionPointer;

  /// No description provided for @stSectionCalibration.
  ///
  /// In en, this message translates to:
  /// **'Calibration'**
  String get stSectionCalibration;

  /// No description provided for @stSectionInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get stSectionInput;

  /// No description provided for @stSectionConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get stSectionConnection;

  /// No description provided for @stSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get stSectionAbout;

  /// No description provided for @obSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get obSkip;

  /// No description provided for @obNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get obNext;

  /// No description provided for @obStart.
  ///
  /// In en, this message translates to:
  /// **'Start using Tether'**
  String get obStart;

  /// No description provided for @obStep.
  ///
  /// In en, this message translates to:
  /// **'Step {i} of {n}'**
  String obStep(int i, int n);

  /// No description provided for @obWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone becomes the Mac\'s keyboard'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Tether exposes the phone as a standard Bluetooth keyboard and trackpad. No software is required on the Mac, and no data leaves the device.'**
  String get obWelcomeBody;

  /// No description provided for @obPoint1Title.
  ///
  /// In en, this message translates to:
  /// **'Touchpad and keyboard'**
  String get obPoint1Title;

  /// No description provided for @obPoint1Body.
  ///
  /// In en, this message translates to:
  /// **'Gestures, 21 macOS shortcuts, free text input and a dedicated Return key.'**
  String get obPoint1Body;

  /// No description provided for @obPoint2Title.
  ///
  /// In en, this message translates to:
  /// **'Chinese input'**
  String get obPoint2Title;

  /// No description provided for @obPoint2Body.
  ///
  /// In en, this message translates to:
  /// **'Available through the macOS Unicode Hex Input source, with setup guidance in the app.'**
  String get obPoint2Body;

  /// No description provided for @obPoint3Title.
  ///
  /// In en, this message translates to:
  /// **'Stable connection'**
  String get obPoint3Title;

  /// No description provided for @obPoint3Body.
  ///
  /// In en, this message translates to:
  /// **'The connection survives screen lock and recovers automatically after a drop.'**
  String get obPoint3Body;

  /// No description provided for @obPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with your Mac'**
  String get obPairTitle;

  /// No description provided for @obPairBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the button and allow the system prompt. Then select Tether under System Settings → Bluetooth on the Mac.'**
  String get obPairBody;

  /// No description provided for @obPairAction.
  ///
  /// In en, this message translates to:
  /// **'Enable pairing mode'**
  String get obPairAction;

  /// No description provided for @obPairWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the Mac to connect…'**
  String get obPairWaiting;

  /// No description provided for @obPairDone.
  ///
  /// In en, this message translates to:
  /// **'The Mac is connected.'**
  String get obPairDone;

  /// No description provided for @obPairTip.
  ///
  /// In en, this message translates to:
  /// **'The Mac initiates the connection; the phone only advertises itself.'**
  String get obPairTip;

  /// No description provided for @obDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup complete'**
  String get obDoneTitle;

  /// No description provided for @obDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Pointer speed, scrolling, axis calibration and input options can be adjusted at any time in Settings.'**
  String get obDoneBody;

  /// No description provided for @obDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Help to run this guide again.'**
  String get obDoneHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
