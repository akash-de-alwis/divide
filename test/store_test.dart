import 'dart:convert';
import 'dart:io';

import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/util/month.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const november = Month(2026, 11);
const december = Month(2026, 12);

void main() {
  // Some tests open the app twice on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a new install has no name, no salary and Rs', () async {
    final store = await openStore(name: null);
    expect(store.name, isNull);
    expect(store.currency, 'Rs');
    expect(store.selected, december);
    expect(store.record(december).salary, isNull);
    expect(store.record(december).total, 0);
  });

  test('editing a salary or an extra updates the totals', () async {
    final store = await openStore();
    await store.saveSalary(december, 15000000);
    await store.addIncome(december, 250050, ' Bonus ');
    await store.addIncome(december, 1, '');
    expect(store.record(december).total, 15250051);
    expect(store.record(december).incomes.last.note, 'Bonus');

    await store.saveSalary(december, 16000000);
    expect(store.record(december).total, 16250051);

    final bonus = store.record(december).incomes.last;
    await store.updateIncome(bonus.id, 100, 'Gift');
    expect(store.record(december).total, 16000101);

    await store.deleteIncome(bonus.id);
    expect(store.record(december).total, 16000001);

    await store.removeSalary(december);
    expect(store.record(december).salary, isNull);
    expect(store.record(december).total, 1);
  });

  test('each month is separate and saving a salary shows its month', () async {
    final store = await openStore();
    await store.saveSalary(november, 100);
    expect(store.selected, november);
    expect(store.record(november).total, 100);
    expect(store.record(december).total, 0);
  });

  test('changing a salary keeps the day it was added', () async {
    var now = DateTime(2026, 12, 3);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = AppStore(open: () => db, now: () => now);
    await store.load();
    await store.saveSalary(december, 100);
    now = DateTime(2026, 12, 20);
    await store.saveSalary(december, 200);
    expect(store.record(december).salaryAddedAt, DateTime(2026, 12, 3));
    await store.removeSalary(december);
    await store.saveSalary(december, 300);
    expect(store.record(december).salaryAddedAt, now);
  });

  test('everything is still there after closing the app', () async {
    final folder = Directory.systemTemp.createTempSync('divide');
    addTearDown(() => folder.deleteSync(recursive: true));
    AppDatabase open() =>
        AppDatabase(NativeDatabase(File('${folder.path}/divide.sqlite')));

    final firstDb = open();
    final first = AppStore(open: () => firstDb, now: () => testDay);
    await first.load();
    await first.finishWelcome('Nimal', month: november, salary: 12345678);
    await first.addIncome(november, 5, 'Interest');
    await first.saveCurrency('€');
    await firstDb.close();

    final secondDb = open();
    final second = AppStore(open: () => secondDb, now: () => testDay);
    await second.load();
    expect(second.name, 'Nimal');
    expect(second.currency, '€');
    expect(second.record(november).total, 12345683);
    expect(second.record(november).salaryAddedAt, testDay);
    await secondDb.close();
  });

  test('a new month is shown, unless another one was chosen', () async {
    var now = DateTime(2026, 12, 31);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = AppStore(open: () => db, now: () => now);
    await store.load();
    now = DateTime(2027);
    store.refreshToday();
    expect(store.selected, const Month(2027, 1));
    store.select(november);
    now = DateTime(2027, 2);
    store.refreshToday();
    expect(store.today, const Month(2027, 2));
    expect(store.selected, november);
  });

  test('the database refuses amounts that make no sense', () async {
    final store = await openStore();
    await expectLater(store.saveSalary(december, 0), throwsException);
    await expectLater(store.addIncome(december, -5, ''), throwsException);
    expect(store.record(december).total, 0);
  });

  test('data that does not open is reported and can be tried again', () async {
    final reported = <FlutterErrorDetails>[];
    final old = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = old);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var broken = true;
    final store = AppStore(
      open: () => broken ? throw const FileSystemException('Locked') : db,
    );
    await store.load();
    expect(store.failed, isTrue);
    expect(reported, hasLength(1));
    broken = false;
    await store.load();
    expect(store.failed, isFalse);
  });

  // Changing a table without a migration would break the installed app.
  test('the tables match the saved description of this version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final file = File(
      'drift_schemas/app_database/drift_schema_v${db.schemaVersion}.json',
    );
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final described = [
      for (final entity in json['fixed_sql']! as List)
        for (final sql in entity['sql'] as List)
          (sql['sql'] as String)
              .replaceFirst('IF NOT EXISTS ', '')
              .replaceFirst(RegExp(r';$'), ''),
    ];
    final rows = await db
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect([for (final row in rows) row.read<String>('sql')], described);
  });
}
