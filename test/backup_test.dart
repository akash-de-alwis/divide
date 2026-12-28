import 'dart:io';

import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/data/backup.dart';
import 'package:divide/data/divide_record.dart';
import 'package:divide/util/month.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drift/app_database/generated/schema.dart';
import 'drift/app_database/generated/schema_v1.dart' as v1;
import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

/// A store with something in every table.
Future<AppStore> filledStore() async {
  final store = await openStore();
  await store.saveSalary(november, 99999999999);
  await store.saveSalary(december, 15000050);
  await store.addIncome(december, 5, 'Interest "තෑග්ග" €');
  await store.addDivide(december, food);
  await store.addDivide(december, savings);
  final [first, second] = store.record(december).divides;
  await store.addSubItem(first.id, 'Rice', 20000);
  for (final (divide, item, isReturn) in [
    (first.id, first.items.firstOrNull?.id, false),
    (second.id, null, true),
    (null, null, false),
  ]) {
    await store.addEntry(
      EntryDetails(
        month: december,
        day: testDay,
        cents: 1234,
        divide: divide,
        item: item,
        isReturn: isReturn,
        note: 'Note',
      ),
    );
  }
  await store.saveCurrency('€');
  await store.saveMonthAsTemplate(december, 'Normal month');
  await store.saveMonthAsTemplate(december, 'Festival month');
  await store.setDefaultTemplate(store.templates.last.id);
  return store;
}

/// Everything saved, written so that two stores can be compared.
Future<String> contentOf(AppStore store) async {
  final data = (await readBackup(await store.makeBackup())).data;
  return [
    data.templates,
    data.templateDivides,
    data.templateItems,
    data.months.map(
      (m) => (m.id, m.salaryCents, m.salaryAddedAt?.toUtc(), m.template),
    ),
    data.incomes.map((i) => (i.id, i.month, i.cents, i.note)),
    data.divides,
    data.subItems,
    data.entries,
  ].join('\n');
}

Matcher refused(String words) => throwsA(
  isA<BackupException>().having((e) => e.message, 'message', contains(words)),
);

void main() {
  test('a backup brings everything back on another phone', () async {
    final store = await filledStore();
    final backup = await readBackup(await store.makeBackup());
    expect(backup.made, testDay);

    final other = await openStore(name: null);
    await other.restore(backup);
    expect(other.name, 'Nimal');
    expect(other.currency, '€');
    expect(other.lastBackup, DateTime(2026, 12, 25));
    expect(await contentOf(other), await contentOf(store));
    expect(
      [for (final t in other.templates) (t.name, t.isDefault)],
      [('Festival month', true), ('Normal month', false)],
    );
    expect(other.templates.first.divides.first.items, [
      (name: 'Rice', cents: 20000),
    ]);
    // New rows still get ids of their own.
    await other.addIncome(december, 7, '');
    expect(other.record(december).incomes, hasLength(2));
  });

  test('restoring replaces everything, and can be undone', () async {
    final backup = await readBackup(await (await filledStore()).makeBackup());
    final store = await openStore(name: 'Kamala');
    await store.saveSalary(const Month(2025, 1), 700);
    await store.addDivide(december, food);
    final before = await contentOf(store);

    final undo = await store.restore(backup);
    expect(store.name, 'Nimal');
    expect(store.record(const Month(2025, 1)).isEmpty, isTrue);
    expect(store.record(december).divides, hasLength(2));
    expect(store.templates, hasLength(2));
    await undo();
    expect(store.templates, isEmpty);
    expect(store.name, 'Kamala');
    expect(store.lastBackup, isNull);
    expect(await contentOf(store), before);
  });

  test('the lock stays as it is on this phone', () async {
    final locked = await filledStore();
    await locked.saveLock(on: true);
    final open = await filledStore();
    await open.restore(await readBackup(await locked.makeBackup()));
    expect(open.lockOn, isFalse);
    await locked.restore(await readBackup(await open.makeBackup()));
    expect(locked.lockOn, isTrue);
  });

  test('files that are not whole backups are refused', () async {
    final store = await filledStore();
    final good = await store.makeBackup();
    await expectLater(() => readBackup(Uint8List(0)), refused('not a DIVIDE'));
    await expectLater(
      () => readBackup(Uint8List(5000)),
      refused('not a DIVIDE'),
    );
    final half = Uint8List.sublistView(good, 0, good.length ~/ 2);
    await expectLater(readBackup(half), refused('damaged'));
    final broken = Uint8List.fromList(good);
    broken.fillRange(4096, good.length, 7);
    await expectLater(readBackup(broken), refused('damaged'));
    final newer = Uint8List.fromList(good);
    ByteData.sublistView(newer).setUint32(60, 999);
    await expectLater(readBackup(newer), refused('newer DIVIDE'));
  });

  test('when something is refused halfway, nothing has changed', () async {
    final store = await filledStore();
    final before = await contentOf(store);
    final backup = await readBackup(await store.makeBackup());
    backup.data.entries.add(
      const Entry(
        id: 99,
        month: 1,
        cents: 0,
        isReturn: false,
        day: 1,
        note: '',
      ),
    );
    await expectLater(store.restore(backup), throwsException);
    expect(await contentOf(store), before);
  });

  test('a backup from an older version is brought up to date', () async {
    final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO months VALUES (202611, 15000000, '2026-11-25T10:00:00.000Z')",
    );
    await old.customStatement(
      "INSERT INTO settings VALUES ('name', 'Nimal'), "
      "('backupMade', '2026-11-26T09:00:00.000')",
    );
    await old.customStatement('PRAGMA application_id = ${0x44495644}');
    final folder = Directory.systemTemp.createTempSync('divide');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/old.divide');
    await old.customStatement('VACUUM INTO ?', [file.path]);
    await old.close();

    final store = await openStore();
    await store.restore(await readBackup(file.readAsBytesSync()));
    expect(store.record(november).salary, 15000000);
    await store.addDivide(november, food);
    expect(store.record(november).unallocated, 14970000);
  });

  group('the reminder', () {
    late DateTime now;
    Future<AppStore> open(AppDatabase db) async {
      final store = AppStore(open: () => db, now: () => now);
      await store.load();
      return store;
    }

    test('comes a week after starting, then every month', () async {
      now = DateTime(2026, 12, 28, 9);
      final store = await open(memoryDatabase());
      await store.finishWelcome('Nimal');
      now = DateTime(2027, 1, 4, 9);
      expect(store.backupDue, isFalse, reason: 'there is nothing to back up');
      await store.saveSalary(december, 100);
      expect(store.backupDue, isTrue);
      now = DateTime(2027, 1, 31, 9);
      await store.backupSaved();
      expect(store.lastBackup, DateTime(2027, 1, 31));
      now = DateTime(2027, 2, 27);
      expect(store.backupDue, isFalse);
      now = DateTime(2027, 2, 28);
      expect(store.backupDue, isTrue);
      await store.remindLater();
      expect(store.backupDue, isFalse);
      now = DateTime(2027, 3, 7);
      expect(store.backupDue, isTrue);
    });

    test('comes at once for data that is older than backups', () async {
      now = testDay;
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.saveSetting('name', 'Nimal');
      await db.saveSalary(november, 100, now);
      expect((await open(db)).backupDue, isTrue);
    });
  });

  group('on the screens', () {
    setUpAll(loadFont);
    const channel = MethodChannel('com.akashdealwis.divide/backup');
    late List<MethodCall> calls;
    Object? answer;

    void answerCalls(WidgetTester tester) {
      calls = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return answer;
      });
    }

    /// Taps [text] and waits until it leads to [then], if that is given.
    Future<void> tap(WidgetTester tester, String text, [String? then]) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      // Files are read outside the test's own clock.
      await tester.runAsync(() async {
        await tester.tap(target);
        bool waiting() =>
            then != null && find.textContaining(then).evaluate().isEmpty;
        for (var i = 0; i < 20 || i < 500 && waiting(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
    }

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('Settings').hitTestable().last);
      await tester.pumpAndSettle();
    }

    testWidgets('a backup is saved, but not when no place was chosen', (
      tester,
    ) async {
      answerCalls(tester);
      final store = await tester.runAsync(filledStore);
      await startApp(tester, store: store);
      await openSettings(tester);
      expect(find.text('No backup yet'), findsOneWidget);
      await tap(tester, 'Back up');
      answer = false;
      await tap(tester, 'Choose where to save');
      expect(store!.lastBackup, isNull);
      answer = true;
      await tap(tester, 'Choose where to save', 'Backup saved.');
      expect(find.text('Backup saved.'), findsOneWidget);
      expect(find.text('Last: Today'), findsOneWidget);
      final {'name': name, 'bytes': bytes} = calls.last.arguments as Map;
      expect(name, 'DIVIDE backup 2026-12-25.divide');
      final backup = await tester.runAsync(
        () => readBackup(bytes as Uint8List),
      );
      expect(backup!.data.entries, hasLength(3));
    });

    testWidgets('restoring asks first, and can be cancelled', (tester) async {
      answerCalls(tester);
      final other = await tester.runAsync(filledStore);
      answer = await tester.runAsync(other!.makeBackup);
      final store = await openStore(name: 'Kamala');
      await store.saveSalary(november, 100);
      await startApp(tester, store: store);
      await openSettings(tester);
      await tap(tester, 'Restore a backup', 'Cancel');
      expect(find.text('2 months, 4 entries'), findsOneWidget);
      expect(find.text('1 month, 0 entries'), findsOneWidget);
      expect(find.textContaining('replaces everything'), findsOneWidget);
      await tap(tester, 'Cancel');
      expect(store.name, 'Kamala');

      await tap(tester, 'Restore a backup', 'Replace with the backup');
      await tap(tester, 'Replace with the backup', 'is restored');
      expect(store.name, 'Nimal');
      expect(find.text('Your backup is restored.'), findsOneWidget);
      await tap(tester, 'Undo');
      expect(store.name, 'Kamala');

      answer = Uint8List(200);
      await tap(tester, 'Restore a backup', 'not a DIVIDE');
      expect(find.textContaining('not a DIVIDE backup'), findsOneWidget);
    });

    testWidgets('a new phone can start from a backup', (tester) async {
      answerCalls(tester);
      final other = await tester.runAsync(filledStore);
      answer = await tester.runAsync(other!.makeBackup);
      final store = await openStore(name: null);
      await startApp(tester, store: store);
      await tap(tester, 'Restore a backup', 'In the backup of');
      expect(find.textContaining('replaces everything'), findsNothing);
      await tap(tester, 'Restore', 'Money remaining');
      expect(store.name, 'Nimal');
      expect(find.text('Money remaining'), findsOneWidget);
    });

    testWidgets('Home suggests a backup until it is put off', (tester) async {
      final db = memoryDatabase();
      await db.saveSetting('name', 'Nimal');
      await db.saveSalary(december, 100, testDay);
      final store = AppStore(open: () => db, now: () => testDay);
      await store.load();
      await startApp(tester, store: store);
      expect(find.text('Time for a backup'), findsOneWidget);
      await tap(tester, 'Later');
      expect(find.text('Time for a backup'), findsNothing);
    });
  });
}
