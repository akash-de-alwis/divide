import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';

import '../util/money.dart';
import '../util/month.dart';
import 'app_database.dart';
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
  Month _today;
  Month _selected;
  bool _failed = false;

  /// True when the saved data could not be opened.
  bool get failed => _failed;

  /// Null until the welcome screens are finished.
  String? get name => _settings['name'];
  String get currency => _settings['currency'] ?? defaultCurrency;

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
    notifyListeners();
  }

  Future<void> _read() async {
    final db = _db!;
    final settings = await db.select(db.settings).get();
    final months = await db.select(db.months).get();
    final incomes = await db.select(db.incomes).get();
    final divides = await db.select(db.divides).get();
    final subItems = await db.select(db.subItems).get();
    incomes.sort((a, b) => b.id.compareTo(a.id));
    divides.sort((a, b) => a.position.compareTo(b.position));
    subItems.sort((a, b) => a.id.compareTo(b.id));
    _settings = {for (final row in settings) row.name: row.value};
    _records = {
      for (final row in months)
        Month.fromId(row.id): MonthRecord(
          Month.fromId(row.id),
          salary: row.salaryCents,
          salaryAddedAt: row.salaryAddedAt?.toLocal(),
          incomes: [
            for (final income in incomes)
              if (income.month == row.id) income,
          ],
          divides: [
            for (final divide in divides)
              if (divide.month == row.id)
                (
                  divide,
                  [
                    for (final item in subItems)
                      if (item.divide == divide.id) item,
                  ],
                ),
          ],
        ),
    };
  }

  Future<void> _change(Future<void> Function(AppDatabase db) save) async {
    await save(_db!);
    await _read();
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
        });
        _selected = month ?? _selected;
      });

  Future<void> saveName(String name) =>
      _change((db) => db.saveSetting('name', name.trim()));

  Future<void> saveCurrency(String symbol) =>
      _change((db) => db.saveSetting('currency', symbol.trim()));

  /// Saves the salary and shows the month it belongs to.
  Future<void> saveSalary(Month month, int cents) => _change((db) async {
    await db.saveSalary(month, cents, _now());
    _selected = month;
  });

  Future<void> removeSalary(Month month) =>
      _change((db) => db.removeSalary(month));

  Future<void> addIncome(Month month, int cents, String note) =>
      _change((db) => db.addIncome(month, cents, note.trim(), _now()));

  Future<void> updateIncome(int id, int cents, String note) =>
      _change((db) => db.updateIncome(id, cents, note.trim()));

  Future<void> deleteIncome(int id) => _change((db) => db.deleteIncome(id));

  Future<void> addDivide(Month month, DivideDetails details) =>
      _change((db) => db.addDivide(month, _columns(details)));

  Future<void> updateDivide(int id, DivideDetails details) =>
      _change((db) => db.updateDivide(id, _columns(details)));

  static DividesCompanion _columns(DivideDetails details) => DividesCompanion(
    name: Value(details.name.trim()),
    icon: Value(details.icon),
    colour: Value(details.colour),
    kind: Value(details.kind),
    fixedCents: Value(details.isPercent ? null : details.amount),
    percentPoints: Value(details.isPercent ? details.amount : null),
  );

  Future<void> deleteDivide(int id) => _change((db) => db.deleteDivide(id));

  Future<void> orderDivides(List<int> ids) =>
      _change((db) => db.orderDivides(ids));

  Future<void> copyDivides(Month from, Month to) =>
      _change((db) => db.copyDivides(from, to));

  Future<void> addSubItem(int divide, String name, int cents) =>
      _change((db) => db.addSubItem(divide, name.trim(), cents));

  Future<void> updateSubItem(int id, String name, int cents) =>
      _change((db) => db.updateSubItem(id, name.trim(), cents));

  /// Changes the amounts of several sub-items together, given by their ids.
  Future<void> setSubItemAmounts(Map<int, int> cents) =>
      _change((db) => db.setSubItemAmounts(cents));

  Future<void> deleteSubItem(int id) => _change((db) => db.deleteSubItem(id));
}

/// Gives every screen and sheet the [AppStore] and rebuilds them on changes.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);
}

extension StoreContext on BuildContext {
  /// The store, rebuilding this widget whenever it changes.
  AppStore get store =>
      dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// The store for use in callbacks, without rebuilding.
  AppStore get readStore =>
      getInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// [cents] written with the chosen currency symbol.
  String money(int cents, {bool showPlus = false}) =>
      formatMoney(cents, store.currency, showPlus: showPlus);
}
