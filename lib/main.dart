import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'core/app_log.dart';
import 'core/hid_channel.dart';
import 'core/pointer_engine.dart';
import 'core/sender.dart';
import 'core/settings.dart';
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
  final link = LinkState(hid: hid, log: log, settings: settings, engine: engine);

  log.add(LogKind.sys, 'App 启动，恢复设置：灵敏度 ${settings.sensitivity} / ${settings.axisSummary}');

  await hid.setAutoReconnect(settings.autoReconnect);
  settings.addListener(() {
    unawaited(hid.setAutoReconnect(settings.autoReconnect));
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

class TetherApp extends StatelessWidget {
  const TetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tether',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      // 系统组件（文本选择菜单、日期选择器等）的中文来自这里。
      // 不注册 delegates 时 Flutter 只内置英文，所以"复制/粘贴"会显示英文。
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
      locale: const Locale('zh', 'CN'),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(),
      ),
      home: const AppShell(),
    );
  }
}
