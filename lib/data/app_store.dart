import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';

import '../util/money.dart';
import '../util/month.dart';
import 'app_database.dart';
import 'backup.dart';
import 'divide_plan.dart';
import 'divide_record.dart';
import 'month_record.dart';

/// What the screens show: the saved data and the month being looked at.
///
/// Every change is saved first and then read back, so the screens only ever
/// show what is really stored.
class AppStore extends ChangeNotifier {
  AppStore({this._open = AppDatabase.new, this._now = DateTime.now})
    : _today = Month.of(_now()),
      _selected = Month.of(_now());

  static const defaultCurrency = 'Rs';

  final AppDatabase Function() _open;
  final DateTime Function() _now;
  AppDatabase? _db;

  Map<String, String> _settings = {};
  Map<Month, MonthRecord> _records = {};
  List<TemplateRecord> _templates = const [];
  Month _today;
  Month _selected;
  bool _failed = false;

  /// Count up, so [StoreScope] can tell what has changed.
  int _changes = 0;
  int _dataChanges = 0;

  /// True when the saved data could not be opened.
  bool get failed => _failed;

  /// Null until the welcome screens are finished.
  String? get name => _settings['name'];
  String get currency => _settings['currency'] ?? defaultCurrency;

  /// Whether the app asks for the phone's fingerprint or PIN.
  bool get lockOn => _settings[_lock] != null;

  static const _lock = 'lock';
  static const _lastBackup = 'lastBackup';

  /// The day from which Home may suggest a backup.
  static const _nextReminder = 'nextBackupReminder';

  /// The day of the newest backup, or null before the first.
  DateTime? get lastBackup => _dayOf(_lastBackup);

  /// Whether it is time to suggest a backup.
  bool get backupDue {
    if (!hasData) return false;
    // Without a day, the app is older than backups are, so none was made yet.
    final next = _dayOf(_nextReminder);
    return next == null || !todayDay.isBefore(next);
  }

  DateTime? _dayOf(String setting) => switch (_settings[setting]) {
    final day? => dayFromId(int.parse(day)),
    null => null,
  };

  /// Whether any month has something in it, or a template was made.
  bool get hasData =>
      _templates.isNotEmpty || records.any((record) => !record.isEmpty);

  /// The default first, then the oldest.
  List<TemplateRecord> get templates => _templates;

  TemplateRecord? template(int? id) {
    for (final template in _templates) {
      if (template.id == id) return template;
    }
    return null;
  }

  /// The template that [month] came from, when the month's divides are not the
  /// same as the template's any more.
  TemplateRecord? templateToUpdate(Month month) {
    final record = this.record(month);
    final template = this.template(record.template);
    if (template == null || record.divides.isEmpty) return null;
    return samePlans(plansOf(record.divides), template.divides)
        ? null
        : template;
  }

  /// How much is saved, for comparing it with a backup.
  int get monthCount => records.where((record) => !record.isEmpty).length;
  int get entryCount =>
      records.fold(0, (sum, r) => sum + r.entries.length + r.incomes.length);

  DateTime get now => _now();

  Month get today => _today;
  Month get selected => _selected;

  /// Months with a row in the database, in no particular order.
  Iterable<MonthRecord> get records => _records.values;

  MonthRecord record(Month month) => _records[month] ?? MonthRecord(month);

  /// The divide with this [id] and its month, or null once it is deleted.
  (MonthRecord, DivideRecord)? findDivide(int id) {
    for (final record in records) {
      for (final divide in record.divides) {
        if (divide.id == id) return (record, divide);
      }
    }
    return null;
  }

  /// The newest month before [month] that has divides to copy.
  Month? monthToCopy(Month month) {
    Month? newest;
    for (final MonthRecord(month: other, :divides) in records) {
      if (divides.isEmpty || other.compareTo(month) >= 0) continue;
      if (newest == null || other.compareTo(newest) > 0) newest = other;
    }
    return newest;
  }

  /// The day now, without the time.
  DateTime get todayDay {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  /// The divides of [month], those used most in the last three months first.
  /// They are matched by name, because every month has its own.
  List<DivideRecord> mostUsed(Month month) {
    final uses = <String, int>{};
    for (var back = 0; back < 3; back++) {
      for (final divide in record(month + -back).divides) {
        uses[divide.name] = (uses[divide.name] ?? 0) + divide.entries.length;
      }
    }
    final divides = record(month).divides.indexed.toList()
      ..sort((a, b) {
        final byUse = uses[b.$2.name]!.compareTo(uses[a.$2.name]!);
        return byUse != 0 ? byUse : a.$1.compareTo(b.$1);
      });
    return [for (final (_, divide) in divides) divide];
  }

  @override
  void notifyListeners() {
    _changes++;
    super.notifyListeners();
  }

  /// Opens and reads the database. Problems are kept in [failed], so the app
  /// can still start and offer an update that fixes them.
  Future<void> load() async {
    try {
      final old = _db;
      _db = null;
      await old?.close();
      _db = _open();
      await _read();
      _failed = false;
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
      );
      _failed = true;
    }
    _dataChanges++;
    notifyListeners();
  }

  Future<void> _read() async {
    final db = _db!;
    final data = await db.readAll();
    final (
      :settings,
      templates: _,
      templateDivides: _,
      templateItems: _,
      :months,
      :incomes,
      :divides,
      :subItems,
      :entries,
    ) = data;
    incomes.sort((a, b) => b.id.compareTo(a.id));
    divides.sort((a, b) => a.position.compareTo(b.position));
    subItems.sort((a, b) => a.id.compareTo(b.id));
    // Entries grow into thousands, so each list is found without searching.
    final byMonth = <int, List<Entry>>{};
    final byDivide = <int, List<Entry>>{};
    for (final entry in entries) {
      (byMonth[entry.month] ??= []).add(entry);
      if (entry.divide case final id?) (byDivide[id] ??= []).add(entry);
    }
    _settings = settings;
    _templates = templateRecords(data);
    _records = {
      for (final row in months)
        Month.fromId(row.id): MonthRecord(
          Month.fromId(row.id),
          salary: row.salaryCents,
          salaryAddedAt: row.salaryAddedAt?.toLocal(),
          template: row.template,
          incomes: [
            for (final income in incomes)
              if (income.month == row.id) income,
          ],
          entries: byMonth[row.id] ?? const [],
          divides: [
            for (final divide in divides)
              if (divide.month == row.id)
                (
                  divide: divide,
                  items: [
                    for (final item in subItems)
                      if (item.divide == divide.id) item,
                  ],
                  entries: byDivide[divide.id] ?? const [],
                ),
          ],
        ),
    };
  }

  Future<void> _change(Future<void> Function(AppDatabase db) save) async {
    await save(_db!);
    await _read();
    _dataChanges++;
    notifyListeners();
  }

  void select(Month month) {
    if (month == _selected || !month.isAllowed) return;
    _selected = month;
    notifyListeners();
  }

  /// Moves on when a new month has begun while the app stayed open, unless
  /// the owner was looking at another month.
  void refreshToday() {
    final today = Month.of(_now());
    if (today == _today) return;
    if (_selected == _today) _selected = today;
    _today = today;
    notifyListeners();
  }

  /// Saves the answers of the welcome screens together.
  Future<void> finishWelcome(String name, {Month? month, int? salary}) =>
      _change((db) async {
        await db.transaction(() async {
          if (month != null && salary != null) {
            await db.saveSalary(month, salary, _now());
          }
          await db.saveSetting('name', name.trim());
          // There is nothing worth a backup on the first days.
          await db.saveSetting(_nextReminder, _inDays(7));
        });
        _selected = month ?? _selected;
      });

  Future<void> saveName(String name) =>
      _change((db) => db.saveSetting('name', name.trim()));

  Future<void> saveCurrency(String symbol) =>
      _change((db) => db.saveSetting('currency', symbol.trim()));

  Future<void> saveLock({required bool on}) => _change(
    (db) => on ? db.saveSetting(_lock, 'on') : db.deleteSetting(_lock),
  );

  String _inDays(int days) {
    final today = todayDay;
    return '${dayId(DateTime(today.year, today.month, today.day + days))}';
  }

  String get _nextMonth {
    final (today, next) = (todayDay, Month.of(todayDay) + 1);
    final days = DateTime(next.year, next.month + 1, 0).day;
    final day = today.day > days ? days : today.day;
    return '${dayId(DateTime(next.year, next.month, day))}';
  }

  /// Everything saved, as the content of a backup file.
  Future<Uint8List> makeBackup() => writeBackup(_db!, _now());

  /// Remembers that a backup file is safe, and when to suggest the next.
  Future<void> backupSaved() => _change((db) async {
    await db.saveSetting(_lastBackup, '${dayId(todayDay)}');
    await db.saveSetting(_nextReminder, _nextMonth);
  });

  /// Suggests a backup again in a week.
  Future<void> remindLater() =>
      _change((db) => db.saveSetting(_nextReminder, _inDays(7)));

  /// Puts [backup] in the place of everything saved. Returns what undoes it.
  Future<Future<void> Function()> restore(Backup backup) async {
    late final SavedData before;
    await _change((db) async {
      before = await db.readAll();
      await db.replaceAll((
        settings: {
          for (final MapEntry(:key, :value) in backup.data.settings.entries)
            // The lock belongs to the phone, not to the data.
            if (key != _lock) key: value,
          _lock: ?before.settings[_lock],
          _lastBackup: '${dayId(backup.made)}',
          _nextReminder: _nextMonth,
        },
        templates: backup.data.templates,
        templateDivides: backup.data.templateDivides,
        templateItems: backup.data.templateItems,
        months: backup.data.months,
        incomes: backup.data.incomes,
        divides: backup.data.divides,
        subItems: backup.data.subItems,
        entries: backup.data.entries,
      ));
      _selected = _today;
    });
    return () => _change((db) => db.replaceAll(before));
  }

  /// Saves the salary and shows the month it belongs to.
  Future<void> saveSalary(Month month, int cents) => _change((db) async {
    await db.saveSalary(month, cents, _now());
    _selected = month;
  });

  Future<void> removeSalary(Month month) =>
      _change((db) => db.removeSalary(month));

  /// Returns the id of the new income.
  Future<int> addIncome(Month month, int cents, String note) async {
    late final int id;
    await _change(
      (db) async => id = await db.addIncome(month, cents, note.trim(), _now()),
    );
    return id;
  }

  Future<void> updateIncome(int id, int cents, String note) =>
      _change((db) => db.updateIncome(id, cents, note.trim()));

  Future<void> deleteIncome(int id) => _change((db) => db.deleteIncome(id));

  Future<void> addDivide(Month month, DivideDetails details) =>
      _change((db) => db.addDivide(month, details.toColumns()));

  Future<void> updateDivide(int id, DivideDetails details) =>
      _change((db) => db.updateDivide(id, details.toColumns()));

  Future<void> deleteDivide(int id) => _change((db) => db.deleteDivide(id));

  Future<void> orderDivides(List<int> ids) =>
      _change((db) => db.orderDivides(ids));

  Future<void> copyDivides(Month from, Month to) =>
      _change((db) => db.copyDivides(from, to));

  /// Adds the divides of a template, or what the owner made of them, to
  /// [month]. Costs are never removed, and neither is a divide that has some.
  Future<void> usePlans(
    Month month,
    List<DividePlan> plans, {
    required TemplateUse use,
    required int template,
  }) =>
      _change((db) => db.usePlans(month, plans, use: use, template: template));

  /// Adds a template, or changes the one with this [id]. No month changes.
  Future<void> saveTemplate(String name, List<DividePlan> plans, {int? id}) =>
      _change((db) => db.saveTemplate(id, name.trim(), plans));

  /// Makes a new template of the divides of [month].
  Future<void> saveMonthAsTemplate(Month month, String name) => _change(
    (db) => db.saveTemplate(
      null,
      name.trim(),
      plansOf(record(month).divides),
      month: month,
    ),
  );

  /// Gives [template] the divides that [month] has now.
  Future<void> updateTemplate(TemplateRecord template, Month month) => _change(
    (db) => db.saveTemplate(
      template.id,
      template.name,
      plansOf(record(month).divides),
    ),
  );

  Future<void> renameTemplate(int id, String name) =>
      _change((db) => db.renameTemplate(id, name.trim()));

  Future<void> deleteTemplate(int id) => _change((db) => db.deleteTemplate(id));

  /// Null leaves no default.
  Future<void> setDefaultTemplate(int? id) =>
      _change((db) => db.setDefaultTemplate(id));

  /// Without [cents] the sub-item has no amount yet.
  Future<void> addSubItem(int divide, String name, int? cents) =>
      _change((db) => db.addSubItem(divide, name.trim(), cents));

  Future<void> updateSubItem(int id, String name, int? cents) =>
      _change((db) => db.updateSubItem(id, name.trim(), cents));

  /// Changes the amounts of several sub-items together, given by their ids.
  Future<void> setSubItemAmounts(Map<int, int> cents) =>
      _change((db) => db.setSubItemAmounts(cents));

  Future<void> deleteSubItem(int id) => _change((db) => db.deleteSubItem(id));

  /// Returns the id of the new entry.
  Future<int> addEntry(EntryDetails details) async {
    late final int id;
    await _change((db) async => id = await db.addEntry(_entry(details)));
    return id;
  }

  Future<void> updateEntry(int id, EntryDetails details) =>
      _change((db) => db.updateEntry(id, _entry(details)));

  static EntriesCompanion _entry(EntryDetails details) => EntriesCompanion(
    month: Value(details.month.id),
    divide: Value(details.divide),
    item: Value(details.item),
    cents: Value(details.cents),
    isReturn: Value(details.isReturn),
    day: Value(dayId(details.day)),
    note: Value(details.note.trim()),
  );

  Future<void> deleteEntry(int id) => _change((db) => db.deleteEntry(id));

  /// Undoes a change or removal by saving [entry] as it was before.
  Future<void> restoreEntry(Entry entry) =>
      _change((db) => db.restoreEntry(entry));

  /// Undoes a change or removal by saving [income] as it was before.
  Future<void> restoreIncome(Income income) =>
      _change((db) => db.restoreIncome(income));
}

/// Gives every screen and sheet the [AppStore] and rebuilds them on changes.
/// While it is not [active], what is inside waits and catches up afterwards,
/// so hidden screens cost nothing.
class StoreScope extends StatefulWidget {
  const StoreScope({
    super.key,
    required this.store,
    this.active = true,
    required this.child,
  });

  final AppStore store;
  final bool active;
  final Widget child;

  @override
  State<StoreScope> createState() => _StoreScopeState();
}

class _StoreScopeState extends State<StoreScope> {
  late var _seen = _look();

  _Seen _look() =>
      (changes: widget.store._changes, data: widget.store._dataChanges);

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_changed);
  }

  @override
  void didUpdateWidget(StoreScope old) {
    super.didUpdateWidget(old);
    if (old.store != widget.store) {
      old.store.removeListener(_changed);
      widget.store.addListener(_changed);
    }
    if (widget.active) _seen = _look();
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (widget.active) setState(() => _seen = _look());
  }

  @override
  Widget build(BuildContext context) =>
      _StoreData(store: widget.store, seen: _seen, child: widget.child);
}

/// How often anything, and how often the saved data, had changed.
typedef _Seen = ({int changes, int data});

enum _Part { data }

class _StoreData extends InheritedModel<_Part> {
  const _StoreData({
    required this.store,
    required this.seen,
    required super.child,
  });

  final AppStore store;
  final _Seen seen;

  @override
  bool updateShouldNotify(_StoreData old) =>
      store != old.store || seen != old.seen;

  @override
  bool updateShouldNotifyDependent(_StoreData old, Set<_Part> parts) =>
      store != old.store || seen.data != old.seen.data;
}

extension StoreContext on BuildContext {
  /// The store, rebuilding this widget whenever it changes.
  AppStore get store => dependOnInheritedWidgetOfExactType<_StoreData>()!.store;

  /// The store, rebuilding this widget only when the saved data changes and
  /// not when another month is selected.
  AppStore get savedStore =>
      InheritedModel.inheritFrom<_StoreData>(this, aspect: _Part.data)!.store;

  /// The store for use in callbacks, without rebuilding.
  AppStore get readStore => getInheritedWidgetOfExactType<_StoreData>()!.store;

  /// [cents] written with the chosen currency symbol.
  String money(int cents, {bool showPlus = false}) =>
      formatMoney(cents, savedStore.currency, showPlus: showPlus);
}
