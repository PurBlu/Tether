import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/pointer_engine.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

enum _Dir { right, left, up, down }

const _steps = [_Dir.right, _Dir.left, _Dir.up, _Dir.down];

String _dirLabel(AppLocalizations l, _Dir d) => switch (d) {
      _Dir.right => l.dirRight,
      _Dir.left => l.dirLeft,
      _Dir.up => l.dirUp,
      _Dir.down => l.dirDown,
    };

IconData _icon(_Dir d) => switch (d) {
      _Dir.right => Icons.arrow_forward,
      _Dir.left => Icons.arrow_back,
      _Dir.up => Icons.arrow_upward,
      _Dir.down => Icons.arrow_downward,
    };

/// Guided calibration: the only question asked is which way the pointer moved.
/// Mismatches are corrected automatically and then re-tested.
class CalibrationPage extends StatefulWidget {
  const CalibrationPage({super.key});

  @override
  State<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends State<CalibrationPage> {
  int _index = 0;
  int _attempt = 0;
  bool _testing = false;
  bool _asking = false;
  bool _manual = false;
  bool _finished = false;

  _Dir get _current => _steps[_index];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final link = context.watch<LinkState>();
    final settings = context.watch<SettingsState>();

    return Scaffold(
      appBar: AppBar(title: Text(l.calTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (!link.connected)
              _notConnected(context, l)
            else if (_finished)
              _doneView(context, l)
            else ...[
              Row(
                children: [
                  Text(l.calStep(_index + 1),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.primary)),
                  const Spacer(),
                  if (_attempt > 0)
                    Text(l.calFixedTimes(_attempt),
                        style: TextStyle(
                            fontSize: 11, color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_index + (_asking ? 0.6 : 0.2)) / 4,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 18),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Icon(_testing ? Icons.sync : _icon(_current),
                          size: 44, color: scheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        _testing
                            ? l.calMoving(_dirLabel(l, _current))
                            : l.calWatch,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _asking ? l.calQuestion : l.calHowTo,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      if (!_asking)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: _testing ? null : _startTest,
                            icon: Icon(_icon(_current), size: 22),
                            label: Text(l.calTest(_dirLabel(l, _current)),
                                style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              if (_asking) ...[
                const SizedBox(height: 14),
                Text(l.calWhereNow,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in _Dir.values)
                      SizedBox(
                        width: (MediaQuery.of(context).size.width - 40) / 2,
                        height: 50,
                        child: OutlinedButton.icon(
                          icon: Icon(_icon(d), size: 18),
                          label: Text(_dirLabel(l, d)),
                          onPressed: () => _answer(d),
                        ),
                      ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width - 40,
                      height: 48,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.block, size: 18),
                        label: Text(l.calNoMovement),
                        onPressed: () => _answer(null),
                      ),
                    ),
                  ],
                ),
              ],

              if (_manual) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.calManualTitle,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        LabeledSwitch(
                          title: l.stSwapXY,
                          subtitle: l.calSwapSub,
                          value: settings.swapXY,
                          onChanged: settings.setSwapXY,
                        ),
                        LabeledSwitch(
                          title: l.stInvertX,
                          subtitle: l.calInvXSub,
                          value: settings.invertX,
                          onChanged: settings.setInvertX,
                        ),
                        LabeledSwitch(
                          title: l.stInvertY,
                          subtitle: l.calInvYSub,
                          value: settings.invertY,
                          onChanged: settings.setInvertY,
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _manual = false;
                                _asking = false;
                                _attempt = 0;
                              });
                            },
                            child: Text(l.calRetest),
                          ),
                        ),
                        TextButton(onPressed: _next, child: Text(l.calSkip)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _notConnected(BuildContext context, AppLocalizations l) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 40),
            const SizedBox(height: 12),
            Text(l.calNeedConnection,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(l.calNeedConnectionBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.back),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _doneView(BuildContext context, AppLocalizations l) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.check_circle, size: 48, color: scheme.primary),
            const SizedBox(height: 12),
            Text(l.calDoneTitle,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(l.calDoneBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.calFinish),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _index = 0;
                _attempt = 0;
                _asking = false;
                _manual = false;
                _finished = false;
              }),
              child: Text(l.calAgain),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startTest() async {
    final engine = context.read<PointerEngine>();
    setState(() {
      _testing = true;
      _asking = false;
      _manual = false;
    });
    final (dx, dy) = switch (_current) {
      _Dir.right => (40.0, 0.0),
      _Dir.left => (-40.0, 0.0),
      _Dir.up => (0.0, -40.0),
      _Dir.down => (0.0, 40.0),
    };
    await engine.testSwipe(dx, dy);
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    setState(() {
      _testing = false;
      _asking = true;
    });
  }

  void _answer(_Dir? actual) {
    final l = AppLocalizations.of(context);
    if (actual == null) {
      showToast(context, l.calNoMovementToast, error: true);
      setState(() {
        _asking = false;
        _manual = true;
      });
      return;
    }

    if (actual == _current) {
      showToast(context, l.calCorrectToast(_dirLabel(l, _current)));
      _next();
      return;
    }

    if (_attempt >= 2) {
      setState(() => _manual = true);
      showToast(context, l.calManualFallbackToast, error: true);
      return;
    }

    final note = _autoFix(_current, actual, l);
    _attempt++;
    setState(() {
      _asking = false;
      _manual = false;
    });
    showToast(context, note);
    // Re-run the identical movement so the correction is visible immediately.
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _startTest();
    });
  }

  String _autoFix(_Dir expected, _Dir actual, AppLocalizations l) {
    final s = context.read<SettingsState>();
    final expectedHorizontal = expected == _Dir.right || expected == _Dir.left;
    final actualHorizontal = actual == _Dir.right || actual == _Dir.left;

    if (expectedHorizontal == actualHorizontal) {
      if (expectedHorizontal) {
        s.setInvertX(!s.invertX);
        return l.calFixInvX;
      }
      s.setInvertY(!s.invertY);
      return l.calFixInvY;
    }
    s.setSwapXY(!s.swapXY);
    return l.calFixSwap;
  }

  void _next() {
    if (_index >= _steps.length - 1) {
      setState(() {
        _finished = true;
        _asking = false;
        _manual = false;
      });
      return;
    }
    setState(() {
      _index++;
      _attempt = 0;
      _asking = false;
      _manual = false;
      _testing = false;
    });
  }
}
