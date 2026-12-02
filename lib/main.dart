import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'core/app_log.dart';
import 'core/hid_channel.dart';
import 'core/pointer_engine.dart';
import 'core/sender.dart';
import 'core/settings.dart';
import 'l10n/app_localizations.dart';
import 'state/link_state.dart';
import 'ui/app_shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsState(prefs);
  await settings.load();

  final log = LogStore();
  final hid = HidChannel()..init();
  final engine = PointerEngine(hid: hid, settings: settings, log: log);
  final sender = KeySender(hid: hid, settings: settings, log: log);
  final link = LinkState(hid: hid, settings: settings, log: log, engine: engine);

  log.add(
    LogKind.sys,
    'app start: gain ${settings.sensitivity}, axes swap=${settings.swapXY} '
        'invX=${settings.invertX} invY=${settings.invertY}',
  );

  await hid.setAutoReconnect(settings.autoReconnect);
  await hid.setLocale(_effectiveLanguage(settings));

  settings.addListener(() {
    unawaited(hid.setAutoReconnect(settings.autoReconnect));
    unawaited(hid.setLocale(_effectiveLanguage(settings)));
    if (settings.wakeLock) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  });
  if (settings.wakeLock) WakelockPlus.enable();

  link.bind();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: log),
        Provider.value(value: hid),
        Provider.value(value: engine),
        Provider.value(value: sender),
        ChangeNotifierProvider.value(value: link),
      ],
      child: const TetherApp(),
    ),
  );
}

/// Resolves the language actually used by the UI, so the foreground service can
/// localize its notification with the same choice.
String _effectiveLanguage(SettingsState s) {
  if (s.language == 'en' || s.language == 'zh') return s.language;
  final sys = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return sys == 'en' ? 'en' : 'zh';
}

class TetherApp extends StatelessWidget {
  const TetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    return MaterialApp(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      // Generated delegates: Material, Cupertino and Widgets localizations for
      // both locales, so system widgets (text selection menu, dialogs) follow
      // the selected language.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settings.localeOverride,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(),
      ),
      home: const AppShell(),
    );
  }
}
