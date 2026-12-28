import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../util/month.dart';
import 'app_database.steps.dart';
import 'divide_look.dart';
import 'divide_plan.dart';

part 'app_database.g.dart';

/// A set of divides that can be used for any month. It never holds a salary or
/// anything that was spent.
class Templates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Whether it is suggested first. At most one is.
  BoolColumn get isDefault => boolean()();
}

/// A divide of a template. The columns mean the same as those of [Divides].
class TemplateDivides extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get template =>
      integer().references(Templates, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get icon => textEnum<DivideIcon>()();
  TextColumn get colour => textEnum<DivideColour>()();
  TextColumn get kind => textEnum<DivideKind>()();
  IntColumn get fixedCents =>
      // ignore: recursive_getters, this is how Drift describes a check
      integer().nullable().check(fixedCents.isBiggerThanValue(0))();
  IntColumn get percentPoints =>
      integer().nullable()
      // ignore: recursive_getters, this is how Drift describes a check
      .check(percentPoints.isBetweenValues(1, 10000))();

  @override
  List<String> get customConstraints => [
    'CHECK (fixed_cents IS NULL OR percent_points IS NULL)',
  ];
}

/// A sub-item of a template's divide.
class TemplateItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get divide =>
      integer().references(TemplateDivides, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// Whole cents, or empty while the cost is not known.
  IntColumn get cents =>
      // ignore: recursive_getters, this is how Drift describes a check
      integer().nullable().check(cents.isBiggerThanValue(0))();
}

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

  /// The template its divides came from, only to know which one "Update
  /// template" means. The divides themselves are the month's own.
  IntColumn get template => integer().nullable().references(
    Templates,
    #id,
    onDelete: KeyAction.setNull,
  )();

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

/// What a divide is for. The names are saved, so never rename them.
enum DivideKind {
  spending('Spending'),
  savings('Savings');

  const DivideKind(this.label);
  final String label;
}

/// One part of one month's income. Every month has rows of its own, so a
/// change in one month can never reach another.
class Divides extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get month => integer().references(Months, #id)();

  /// Place in the list, lowest first.
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get icon => textEnum<DivideIcon>()();
  TextColumn get colour => textEnum<DivideColour>()();
  TextColumn get kind => textEnum<DivideKind>()();

  /// Whole cents. Empty when the divide is a percentage, or Auto.
  IntColumn get fixedCents =>
      // ignore: recursive_getters, this is how Drift describes a check
      integer().nullable().check(fixedCents.isBiggerThanValue(0))();

  /// Hundredths of a percent of the month's income, so 12.5% is 1250. Empty
  /// when the divide is a fixed amount, or Auto.
  IntColumn get percentPoints =>
      integer().nullable()
      // ignore: recursive_getters, this is how Drift describes a check
      .check(percentPoints.isBetweenValues(1, 10000))();

  /// With both empty the divide is Auto: always the total of its sub-items,
  /// which is worked out and never saved.
  @override
  List<String> get customConstraints => [
    'CHECK (fixed_cents IS NULL OR percent_points IS NULL)',
  ];
}

/// A part of a divide, such as Bus inside Transport.
class SubItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get divide =>
      integer().references(Divides, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// Whole cents, or empty while the owner does not know the cost yet.
  IntColumn get cents =>
      // ignore: recursive_getters, this is how Drift describes a check
      integer().nullable().check(cents.isBiggerThanValue(0))();
}

/// Money really spent, or moved into or out of savings.
@DataClassName('Entry')
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The month whose money it was, which can differ from the month of [day].
  IntColumn get month => integer().references(Months, #id)();

  /// Empty when it belongs to no divide. Removing a divide or a sub-item must
  /// never remove the money that was spent.
  IntColumn get divide => integer().nullable().references(
    Divides,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get item => integer().nullable().references(
    SubItems,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Whole cents, always above zero.
  // ignore: recursive_getters, this is how Drift describes a check
  IntColumn get cents => integer().check(cents.isBiggerThanValue(0))();

  /// True when the money came back, such as money taken out of savings.
  BoolColumn get isReturn => boolean()();

  /// The calendar day as one number, for example 20261225, so it stays the
  /// same day in every time zone.
  IntColumn get day => integer()();
  TextColumn get note => text()();
}

/// Small named values such as the owner's name.
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// How the divides of a template go into a month.
enum TemplateUse {
  /// Into a month without divides. Does nothing when it has some after all,
  /// so they are never doubled.
  start,

  /// Beside the divides the month has.
  add,

  /// In the place of the divides the month has, except those with costs.
  replace,
}

/// Every row that is saved.
typedef SavedData = ({
  Map<String, String> settings,
  List<Template> templates,
  List<TemplateDivide> templateDivides,
  List<TemplateItem> templateItems,
  List<MonthRow> months,
  List<Income> incomes,
  List<Divide> divides,
  List<SubItem> subItems,
  List<Entry> entries,
});

/// The app's only storage. To change a table: raise [schemaVersion], run
/// `dart run drift_dev make-migrations`, and write the new migration step, so
/// an update never deletes what the owner has saved.
@DriftDatabase(
  // A table comes after those it points at.
  tables: [
    Templates,
    TemplateDivides,
    TemplateItems,
    Months,
    Incomes,
    Divides,
    SubItems,
    Entries,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'divide'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.divides);
        await m.createTable(schema.subItems);
      },
      from2To3: (m, schema) => m.createTable(schema.entries),
      // Only loosens two rules, so every row is copied exactly as it was.
      // Sub-items and entries stay, because foreign keys are still off here.
      from3To4: (m, schema) async {
        await m.alterTable(TableMigration(schema.divides));
        await m.alterTable(TableMigration(schema.subItems));
      },
      // Only adds, so no saved row is touched.
      from4To5: (m, schema) async {
        await m.createTable(schema.templates);
        await m.createTable(schema.templateDivides);
        await m.createTable(schema.templateItems);
        await m.addColumn(schema.months, schema.months.template);
      },
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<SavedData> readAll() async => (
    settings: {
      for (final row in await select(settings).get()) row.name: row.value,
    },
    templates: await select(templates).get(),
    templateDivides: await select(templateDivides).get(),
    templateItems: await select(templateItems).get(),
    months: await select(months).get(),
    incomes: await select(incomes).get(),
    divides: await select(divides).get(),
    subItems: await select(subItems).get(),
    entries: await select(entries).get(),
  );

  /// Puts [data] in the place of everything saved. When any of it is refused,
  /// nothing changes at all.
  Future<void> replaceAll(SavedData data) => transaction(() async {
    // The other way round than the tables are listed, so rows that point at
    // others go first.
    for (final table in allTables.toList().reversed) {
      await delete(table).go();
    }
    await batch((batch) {
      batch
        ..insertAll(settings, [
          for (final MapEntry(:key, :value) in data.settings.entries)
            SettingsCompanion.insert(name: key, value: value),
        ])
        ..insertAll(templates, data.templates)
        ..insertAll(templateDivides, data.templateDivides)
        ..insertAll(templateItems, data.templateItems)
        ..insertAll(months, data.months)
        ..insertAll(incomes, data.incomes)
        ..insertAll(divides, data.divides)
        ..insertAll(subItems, data.subItems)
        ..insertAll(entries, data.entries);
    });
  });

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

  Future<void> _ensureMonth(Month month) => into(months).insert(
    MonthsCompanion.insert(id: Value(month.id)),
    mode: InsertMode.insertOrIgnore,
  );

  /// Returns the id of the new income.
  Future<int> addIncome(Month month, int cents, String note, DateTime now) =>
      transaction(() async {
        await _ensureMonth(month);
        return into(incomes).insert(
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

  /// Adds a divide at the end of the month's list and returns its id.
  Future<int> addDivide(Month month, DividesCompanion divide) =>
      transaction(() async {
        await _ensureMonth(month);
        final last = divides.position.max();
        final row =
            await (selectOnly(divides)
                  ..addColumns([last])
                  ..where(divides.month.equals(month.id)))
                .getSingle();
        return into(divides).insert(
          divide.copyWith(
            month: Value(month.id),
            position: Value((row.read(last) ?? -1) + 1),
          ),
        );
      });

  Future<void> updateDivide(int id, DividesCompanion divide) =>
      (update(divides)..where((row) => row.id.equals(id))).write(divide);

  /// Also deletes its sub-items.
  Future<void> deleteDivide(int id) =>
      (delete(divides)..where((row) => row.id.equals(id))).go();

  /// Saves the order of a month's divides, given as their ids.
  Future<void> orderDivides(List<int> ids) => batch((batch) {
    for (final (position, id) in ids.indexed) {
      batch.update(
        divides,
        DividesCompanion(position: Value(position)),
        where: (row) => row.id.equals(id),
      );
    }
  });

  /// Copies the divides and sub-items of [from] into [to] as new rows. Does
  /// nothing when [to] already has divides, so they are never doubled.
  Future<void> copyDivides(Month from, Month to) => transaction(() async {
    final existing = await (select(
      divides,
    )..where((row) => row.month.equals(to.id))).get();
    if (existing.isNotEmpty) return;
    await _ensureMonth(to);
    final source = await (select(
      months,
    )..where((row) => row.id.equals(from.id))).getSingle();
    await _setTemplate(to, source.template);
    final originals =
        await (select(divides)
              ..where((row) => row.month.equals(from.id))
              ..orderBy([(row) => OrderingTerm(expression: row.position)]))
            .get();
    for (final divide in originals) {
      final copy = await into(divides).insert(
        divide
            .toCompanion(false)
            .copyWith(id: const Value.absent(), month: Value(to.id)),
      );
      final items =
          await (select(subItems)
                ..where((row) => row.divide.equals(divide.id))
                ..orderBy([(row) => OrderingTerm(expression: row.id)]))
              .get();
      for (final item in items) {
        await into(subItems).insert(
          SubItemsCompanion.insert(
            divide: copy,
            name: item.name,
            cents: Value(item.cents),
          ),
        );
      }
    }
  });

  Future<void> _setTemplate(Month month, int? template) =>
      (update(months)..where((row) => row.id.equals(month.id))).write(
        MonthsCompanion(template: Value(template)),
      );

  /// Adds [plans] to the month's divides, as [use] says, and remembers the
  /// [template] they came from. Entries are never touched.
  Future<void> usePlans(
    Month month,
    List<DividePlan> plans, {
    required TemplateUse use,
    required int template,
  }) => transaction(() async {
    await _ensureMonth(month);
    final ofMonth = divides.month.equals(month.id);
    if (use == TemplateUse.start) {
      final existing = await (select(divides)..where((_) => ofMonth)).get();
      if (existing.isNotEmpty) return;
    }
    if (use == TemplateUse.replace) {
      final used = selectOnly(entries)
        ..addColumns([entries.divide])
        ..where(entries.divide.isNotNull());
      await (delete(
        divides,
      )..where((row) => ofMonth & row.id.isNotInQuery(used))).go();
    }
    Future<List<({int id, String name})>> saved() async => [
      for (final divide
          in await (select(divides)
                ..where((_) => ofMonth)
                ..orderBy([(row) => OrderingTerm(expression: row.position)]))
              .get())
        (id: divide.id, name: divide.name),
    ];
    final kept = await saved();
    for (final plan in plans) {
      final divide = await addDivide(month, plan.details.toColumns());
      await batch((batch) {
        batch.insertAll(subItems, [
          for (final (:name, :cents) in plan.items)
            SubItemsCompanion.insert(
              divide: divide,
              name: name,
              cents: Value(cents),
            ),
        ]);
      });
    }
    if (use == TemplateUse.replace && kept.isNotEmpty) {
      final names =
          await (select(templateDivides)
                ..where((row) => row.template.equals(template))
                ..orderBy([(row) => OrderingTerm(expression: row.position)]))
              .map((row) => row.name)
              .get();
      final added = (await saved()).skip(kept.length).toList();
      await orderDivides(mergeOrder(names, kept, added));
    }
    await _setTemplate(month, template);
  });

  /// Adds a template, or gives the one with this [id] a new content. Returns
  /// its id. When [month] is given, its divides count as made from it.
  Future<int> saveTemplate(
    int? id,
    String name,
    List<DividePlan> plans, {
    Month? month,
  }) => transaction(() async {
    final int template;
    if (id == null) {
      template = await into(templates)
          .insert(TemplatesCompanion.insert(name: name, isDefault: false));
    } else {
      template = id;
      await renameTemplate(id, name);
      await (delete(
        templateDivides,
      )..where((row) => row.template.equals(id))).go();
    }
    for (final (position, DividePlan(:details, :items)) in plans.indexed) {
      final divide = await into(templateDivides).insert(
        TemplateDividesCompanion.insert(
          template: template,
          position: position,
          name: details.name.trim(),
          icon: details.icon,
          colour: details.colour,
          kind: details.kind,
          fixedCents: Value(details.fixedCents),
          percentPoints: Value(details.percentPoints),
        ),
      );
      await batch((batch) {
        batch.insertAll(templateItems, [
          for (final (:name, :cents) in items)
            TemplateItemsCompanion.insert(
              divide: divide,
              name: name,
              cents: Value(cents),
            ),
        ]);
      });
    }
    if (month != null) await _setTemplate(month, template);
    return template;
  });

  Future<void> renameTemplate(int id, String name) =>
      (update(templates)..where((row) => row.id.equals(id))).write(
        TemplatesCompanion(name: Value(name)),
      );

  /// Also deletes its divides. Months made from it stay as they are.
  Future<void> deleteTemplate(int id) =>
      (delete(templates)..where((row) => row.id.equals(id))).go();

  /// Makes this template the only default, or leaves none when [id] is null.
  Future<void> setDefaultTemplate(int? id) => update(templates).write(
    TemplatesCompanion.custom(
      isDefault: id == null ? const Constant(false) : templates.id.equals(id),
    ),
  );

  Future<void> addSubItem(int divide, String name, int? cents) => into(subItems)
      .insert(
        SubItemsCompanion.insert(
          divide: divide,
          name: name,
          cents: Value(cents),
        ),
      );

  Future<void> updateSubItem(int id, String name, int? cents) =>
      (update(subItems)..where((row) => row.id.equals(id))).write(
        SubItemsCompanion(name: Value(name), cents: Value(cents)),
      );

  /// Saves new amounts for several sub-items together, given by their ids.
  Future<void> setSubItemAmounts(Map<int, int> cents) => batch((batch) {
    for (final MapEntry(key: id, value: amount) in cents.entries) {
      batch.update(
        subItems,
        SubItemsCompanion(cents: Value(amount)),
        where: (row) => row.id.equals(id),
      );
    }
  });

  Future<void> deleteSubItem(int id) =>
      (delete(subItems)..where((row) => row.id.equals(id))).go();

  /// Returns the id of the new entry.
  Future<int> addEntry(EntriesCompanion entry) => transaction(() async {
    await _ensureMonth(Month.fromId(entry.month.value));
    return into(entries).insert(entry);
  });

  Future<void> updateEntry(int id, EntriesCompanion entry) =>
      transaction(() async {
        await _ensureMonth(Month.fromId(entry.month.value));
        await (update(entries)..where((row) => row.id.equals(id))).write(entry);
      });

  Future<void> deleteEntry(int id) =>
      (delete(entries)..where((row) => row.id.equals(id))).go();

  /// Puts an entry back exactly as it was, after a change or removal.
  Future<void> restoreEntry(Entry entry) =>
      // Without the companion, columns that were empty would not be emptied.
      into(entries).insertOnConflictUpdate(entry.toCompanion(false));

  /// Puts extra income back exactly as it was, after a change or removal.
  Future<void> restoreIncome(Income income) =>
      into(incomes).insertOnConflictUpdate(income.toCompanion(false));

  Future<void> deleteSetting(String name) =>
      (delete(settings)..where((row) => row.name.equals(name))).go();

  Future<void> saveSetting(String name, String value) => into(
    settings,
  ).insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));
}
