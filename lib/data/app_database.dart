import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../util/month.dart';

part 'app_database.g.dart';

/// One row for each month that has a salary or extra income.
@DataClassName('MonthRow')
class Months extends Table {
  /// Year and month as one number, for example 202612.
  IntColumn get id => integer()();

  /// Whole cents. Empty until the salary is added.
  IntColumn get salaryCents =>
      // ignore: recursive_getters, this is how Drift describes a check
      integer().nullable().check(salaryCents.isBiggerThanValue(0))();
  DateTimeColumn get salaryAddedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Extra income on top of the salary.
@DataClassName('Income')
class Incomes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get month => integer().references(Months, #id)();

  /// Whole cents.
  // ignore: recursive_getters, this is how Drift describes a check
  IntColumn get cents => integer().check(cents.isBiggerThanValue(0))();
  TextColumn get note => text()();
  DateTimeColumn get addedAt => dateTime()();
}

/// Small named values such as the owner's name.
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// The app's only storage. To change a table: raise [schemaVersion], run
/// `dart run drift_dev make-migrations`, and write the new migration step, so
/// an update never deletes what the owner has saved.
@DriftDatabase(tables: [Months, Incomes, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'divide'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Adds the salary, or replaces it and keeps the day it was first added.
  Future<void> saveSalary(Month month, int cents, DateTime now) =>
      into(months).insert(
        MonthsCompanion.insert(
          id: Value(month.id),
          salaryCents: Value(cents),
          salaryAddedAt: Value(now),
        ),
        onConflict: DoUpdate(
          (old) => MonthsCompanion.custom(
            salaryCents: Variable(cents),
            salaryAddedAt: coalesce([old.salaryAddedAt, Variable(now)]),
          ),
        ),
      );

  Future<void> removeSalary(Month month) =>
      (update(months)..where((row) => row.id.equals(month.id))).write(
        const MonthsCompanion(
          salaryCents: Value(null),
          salaryAddedAt: Value(null),
        ),
      );

  Future<void> addIncome(Month month, int cents, String note, DateTime now) =>
      transaction(() async {
        await into(months).insert(
          MonthsCompanion.insert(id: Value(month.id)),
          mode: InsertMode.insertOrIgnore,
        );
        await into(incomes).insert(
          IncomesCompanion.insert(
            month: month.id,
            cents: cents,
            note: note,
            addedAt: now,
          ),
        );
      });

  Future<void> updateIncome(int id, int cents, String note) =>
      (update(incomes)..where((row) => row.id.equals(id))).write(
        IncomesCompanion(cents: Value(cents), note: Value(note)),
      );

  Future<void> deleteIncome(int id) =>
      (delete(incomes)..where((row) => row.id.equals(id))).go();

  Future<void> saveSetting(String name, String value) => into(
    settings,
  ).insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));
}
