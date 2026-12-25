// dart format width=80
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:divide/data/app_database.dart';
import 'package:divide/data/app_store.dart';
import 'package:divide/util/month.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';
import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('0.3.0 data is all kept, and divides can be added to it', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    const added = '2026-12-25T10:00:00.000 +05:30';
    await old.customStatement(
      "INSERT INTO months VALUES (202611, 15000000, '$added'), "
      '(202612, NULL, NULL)',
    );
    await old.customStatement(
      "INSERT INTO incomes VALUES (7, 202612, 250050, 'Bonus', '$added')",
    );
    await old.customStatement(
      "INSERT INTO settings VALUES ('name', 'Nimal'), ('currency', '€')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    final store = AppStore(open: () => db, now: () => testDay);
    await store.load();
    expect(store.failed, isFalse);
    expect(store.name, 'Nimal');
    expect(store.currency, '€');
    const november = Month(2026, 11);
    const december = Month(2026, 12);
    expect(store.record(november).salary, 15000000);
    expect(store.record(december).salary, isNull);
    expect(store.record(december).incomes.single.id, 7);
    expect(store.record(december).incomes.single.note, 'Bonus');
    expect(store.record(december).total, 250050);

    await store.addDivide(november, savings);
    expect(store.record(november).unallocated, 12000000);
    await db.close();
  });
}
