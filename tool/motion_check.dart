// Plays the app by itself with made-up data and measures every frame.
//
//   flutter run --profile -t tool/motion_check.dart -d <phone>
//
// The results are printed as lines that begin with MOTION. The data lives in
// memory only, and test builds are a separate app, so the real app and its data
// are never touched.
import 'dart:developer';
import 'dart:math' as math;
import 'dart:ui';

import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/divide_look.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/data/log_line.dart';
import 'package:divide/main.dart';
import 'package:divide/update/app_updater.dart';
import 'package:divide/util/month.dart';
import 'package:divide/util/screen_speed.dart';
import 'package:divide/widgets/pressable.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final store = await _madeUpStore();
  runApp(DivideApp(store: store, updater: _NoUpdates()));
  // The first look at it asks Android.
  screenSpeed.addListener(() {});
  final timings = <FrameTiming>[];
  WidgetsBinding.instance.addTimingsCallback(timings.addAll);
  await _rest(2500);
  final speed = screenSpeed.value;
  _say('screen now ${speed?.now} Hz, highest ${speed?.highest} Hz');
  final player = _Player(store);
  // The first round also shows what is only slow once.
  for (final round in ['first', 'second']) {
    final steps = await player.play();
    // Timings arrive a little later.
    await _rest(1500);
    for (final (:name, :start, :end) in steps) {
      _report('$round | $name', [
        for (final frame in timings)
          if (frame.timestampInMicroseconds(FramePhase.vsyncStart) >= start &&
              frame.timestampInMicroseconds(FramePhase.vsyncStart) < end)
            frame,
      ], 1000 / (speed?.now ?? 60));
    }
  }
  _say('done');
}

// ignore: avoid_print
void _say(String text) => print('MOTION $text');

Future<void> _rest(int milliseconds) =>
    Future.delayed(Duration(milliseconds: milliseconds));

void _report(String name, List<FrameTiming> frames, double budget) {
  if (frames.isEmpty) return _say('$name | no frames');
  double ms(Duration time) => time.inMicroseconds / 1000;
  String line(List<double> times) {
    times.sort();
    final late = times.where((time) => time > budget).length;
    return 'middle ${times[times.length ~/ 2].toStringAsFixed(1)} '
        '90% ${times[times.length * 9 ~/ 10].toStringAsFixed(1)} '
        'worst ${times.last.toStringAsFixed(1)} late $late';
  }

  // Time between frames, counted in screen refreshes that showed nothing new.
  var skipped = 0;
  for (var i = 1; i < frames.length; i++) {
    final gap =
        (frames[i].timestampInMicroseconds(FramePhase.vsyncStart) -
            frames[i - 1].timestampInMicroseconds(FramePhase.vsyncStart)) /
        1000;
    // A longer gap is a rest between two animations.
    if (gap < 100) skipped += math.max(0, (gap / budget).round() - 1);
  }
  _say(
    '$name | frames ${frames.length} skipped $skipped'
    ' | build ${line([for (final f in frames) ms(f.buildDuration)])}'
    ' | raster ${line([for (final f in frames) ms(f.rasterDuration)])}',
  );
}

class _Player {
  _Player(this.store);

  final AppStore store;
  final _hands = LiveWidgetController(WidgetsBinding.instance);
  final _steps = <({String name, int start, int end})>[];

  Future<void> _step(String name, Future<void> Function() action) async {
    await _rest(250);
    final start = Timeline.now;
    try {
      await action();
      await _rest(450);
      _steps.add((name: name, start: start, end: Timeline.now));
    } on Object catch (error) {
      _say('$name | FAILED $error');
    }
  }

  Future<void> _tap(Finder finder) => _hands.tap(finder.hitTestable().last);
  Future<void> _tapText(String text) => _tap(find.text(text));
  Future<void> _tapLabel(String label) =>
      _tap(find.byWidgetPredicate((w) => w is Pressable && w.label == label));

  Future<void> _back() async {
    _hands.state<NavigatorState>(find.byType(Navigator)).pop();
  }

  Future<void> _fling(double dy) async {
    final size = _hands.getSize(find.byType(MaterialApp));
    await _hands.flingFrom(
      size.center(Offset.zero),
      Offset(0, dy),
      dy.abs() * 8,
      frameInterval: const Duration(milliseconds: 4),
    );
    await _rest(700);
  }

  Future<void> _drag(Offset from, Offset by, int milliseconds) =>
      _hands.timedDragFrom(
        from,
        by,
        Duration(milliseconds: milliseconds),
        frequency: 120,
      );

  Future<List<({String name, int start, int end})>> play() async {
    _steps.clear();
    final size = _hands.getSize(find.byType(MaterialApp));
    final middle = size.center(Offset.zero);

    await _step('month arrow', () => _tapLabel('Month before'));
    await _step('month arrow back', () => _tapLabel('Month after'));
    await _step('month swipe', () async {
      await _drag(middle, Offset(size.width * 0.5, 0), 200);
      await _rest(400);
      await _drag(middle, Offset(-size.width * 0.5, 0), 200);
      await _rest(300);
    });
    await _step('scroll Home', () async {
      await _fling(-250);
      await _fling(250);
    });
    await _step('open Report', () => _tapLabel('Report'));
    await _step('scroll Report', () async {
      await _fling(-450);
      await _fling(-450);
      await _fling(450);
      await _fling(450);
      await _fling(450);
    });
    await _step('chart weeks', () => _tapLabel('Weeks'));
    await _step('chart months', () => _tapLabel('Months'));
    await _step('Report month', () => _tapLabel('Month before'));
    await _step('Report month back', () => _tapLabel('Month after'));
    await _step('open Divides', () => _tapLabel('Divides'));
    await _step('scroll Divides', () async {
      await _fling(-400);
      await _fling(400);
    });
    await _step('Divides month', () => _tapLabel('Month before'));
    await _step('Divides month back', () => _tapLabel('Month after'));
    await _step('open a divide', () => _tapText('Transport'));
    await _step('close a divide', _back);
    await _step('open Settings', () => _tapLabel('Settings'));
    await _step('open Home', () => _tapLabel('Home'));
    await _step('open Add cost', () => _tapText('Add cost'));
    await _step('keypad', () async {
      for (final key in '123456'.split('')) {
        await _tap(find.widgetWithText(Pressable, key));
        await _rest(110);
      }
    });
    await _step('close Add cost', _back);
    await _step('open sheet', () => _tapText('Edit salary'));
    await _step('drag sheet', () async {
      await _drag(
        _hands.getCenter(find.text('Salary').hitTestable().last),
        const Offset(0, 90),
        500,
      );
      await _rest(300);
    });
    await _step(
      'throw sheet',
      () => _hands.fling(
        find.text('Salary').hitTestable().last,
        const Offset(0, 200),
        2000,
        frameInterval: const Duration(milliseconds: 4),
      ),
    );
    await _step('open Entries', () => _tapText('See all'));
    await _step('scroll Entries', () async {
      await _fling(-450);
      await _fling(-450);
      await _fling(450);
    });
    await _step('filter Entries', () => _tapText('Income'));
    await _step('filter Entries back', () => _tapText('All'));
    await _step('close Entries', _back);
    await _step('delete and undo', () async {
      final entry = store
          .record(store.selected)
          .lines
          .whereType<EntryLine>()
          .first
          .entry;
      await store.deleteEntry(entry.id);
      await _rest(500);
      await store.restoreEntry(entry);
    });
    return [..._steps];
  }
}

/// A year of a busy person.
Future<AppStore> _madeUpStore() async {
  final db = AppDatabase(NativeDatabase.memory());
  final store = AppStore(open: () => db);
  await store.load();
  final random = math.Random(1);
  const names = [
    ('Transport', DivideIcon.bus, 1200),
    ('Food', DivideIcon.food, 2500),
    ('Savings', DivideIcon.savings, 2000),
    ('Family', DivideIcon.wallet, 1500),
    ('Bills', DivideIcon.wallet, 1000),
    ('Fun', DivideIcon.wallet, 500),
    ('Health', DivideIcon.wallet, 300),
  ];
  for (var back = 0; back < 12; back++) {
    final month = store.today + -back;
    await store.saveSalary(month, 18000000 + random.nextInt(4000000));
    for (final (i, (name, icon, share)) in names.indexed) {
      await store.addDivide(
        month,
        DivideDetails(
          name: name,
          icon: icon,
          colour: DivideColour.values[i % DivideColour.values.length],
          kind: name == 'Savings' ? DivideKind.savings : DivideKind.spending,
          isPercent: true,
          amount: share,
        ),
      );
    }
    final divides = store.record(month).divides;
    for (final item in ['Bus', 'Train', 'Taxi']) {
      await store.addSubItem(divides.first.id, item, 600000);
    }
    await db.transaction(() async {
      for (var i = 0; i < 60; i++) {
        final divide = divides[random.nextInt(divides.length)];
        await db
            .into(db.entries)
            .insert(
              EntriesCompanion.insert(
                month: month.id,
                divide: Value(divide.id),
                cents: 5000 + random.nextInt(90000),
                isReturn: false,
                day: dayId(DateTime(month.year, month.month, 1 + i % 28)),
                note: i.isEven ? 'Note $i' : '',
              ),
            );
      }
    });
  }
  // Reads everything again.
  await store.finishWelcome('Nimal');
  store.select(store.today);
  return store;
}

class _NoUpdates implements AppUpdater {
  @override
  Future<AppUpdate?> checkOncePerDay() async => null;

  @override
  Future<void> cleanUp() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
