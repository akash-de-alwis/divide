# DIVIDE

Personal Android app that tracks how the owner's monthly salary is divided and spent. The salary is different every month.

## Working with the owner

- The owner has no coding knowledge. Do everything yourself that you can.
- When the owner must do something, explain it in simple language, one step at a time, and wait for that step to be done before giving the next.

## Core features

1. Enter or edit the salary for each month.
2. Create "divides" (e.g. Transport, Savings, Food), each with optional sub-items (e.g. three transport methods inside Transport).
3. A built-in calculator for working out the divides.
4. A full report for every month.
5. Very smooth animations, using 120Hz/144Hz when the phone supports it.
6. In-app updates whenever the code changes.
7. Templates: sets of divides, inside the Divides tab, that can start any month.

## Technical rules

- Flutter (latest stable), Android only.
- Package ID: `com.akashdealwis.divide`. Never change it after the first release: Android would treat it as a different app and the data would not carry over.
- All data is stored locally in Drift/SQLite. No accounts, no server, free tools only.
- Store money as whole cents (integers), never as decimals. This includes calculator results before they are saved.
- A divide is Auto (the default), a fixed amount or a percentage. Auto is saved as neither amount, and its total is always worked out from its sub-items, never stored. A sub-item without an amount is saved as empty, not 0; what is spent on it in an Auto divide never counts as overspent (`DivideRecord.spentOfPlan`).
- Every database change needs a migration, so updates never delete the owner's data.
- APKs are built and signed by GitHub Actions and published to GitHub Releases.
- Never commit the signing key or passwords to the repository.
- Every release must be signed with the same existing key. Never regenerate or overwrite it; otherwise updates will not install over the existing app.
- After changing a table in `lib/data/app_database.dart`: raise `schemaVersion`, run `dart run build_runner build` and `dart run drift_dev make-migrations`, write the migration, and test it with old data. Commit the generated files, because GitHub Actions does not create them. Never edit an existing file in `drift_schemas/`.
- A month's salary can arrive on any date. Never assume a payday; the owner chooses the month it belongs to.
- Check that each package is still maintained before adding it.

## Releasing a new version

1. Commit all other work on `main`.
2. Run one command. The owner reads the changes inside the app, so write them in simple language:

   `dart run tool/release.dart 0.3.0 "First change" "Second change"`

It updates the version, build number (major x 10000 + minor x 100 + patch) and `CHANGELOG.md`, runs the checks, pushes the tag, and waits until GitHub Actions has built, signed and published the APK. Add `--trailer="..."` for a last line in the commit message. Never publish a release by hand.

The installed app reads the latest GitHub Release, so a release reaches the owner's phone the next time the app checks (once a day, or Settings > Check for updates). The repository must stay public for this to work. Keep the `.apk` in the release and the lines under each version in `CHANGELOG.md` simple `- ` bullets.

In-app updating lives in `lib/update/` and `UpdateInstaller.kt`. Test it on the emulator before changing it: a broken updater cannot repair itself.

## Templates

- A template has its own tables and never holds salary or costs. Months copy from it; a month only remembers which one it came from (`Months.template`), for the "Update template" button. Nothing else may link them.
- Using a template never deletes an entry, or a divide that has one. `usePlans` checks this in the database itself.
- `PlanScreen` edits divides that are not saved yet: a template, or a month that needs more than its income. Its sheets must not reach a real month, so they open the calculator without the quick buttons (`ofMonth: false`).

## Backup and app lock

- A backup (`.divide`) is a copy of the SQLite database with its own `application_id`, so an old backup goes through the normal migrations. Never change that mark in `lib/data/backup.dart`. Restoring reads the file, then replaces every row in one transaction.
- Settings that belong to the phone, such as the lock, are not restored.
- The lock uses the phone's own fingerprint or PIN (`PhoneLock.kt`). DIVIDE must never have a PIN of its own: forgetting it would lose the data.
- Android 11's file screen ignores `adb shell input tap` on files. Use Tab, the arrow keys and Enter.

## Android developer verification

- Google will ask for registered apps worldwide in 2027. The plan is a free limited distribution account in the Android Developer Console (up to 50 devices, no ID document), registered with the package ID and the SHA-256 fingerprint of the existing release key (`CERT_SHA256` in `release.yml`).
- To prove ownership, Google gives a snippet for the assets folder of an APK signed with that key. Build that APK locally, never publish it.

## Motion

- Use the durations and curves of `AppMotion` (150-350 ms). Never block taps while something moves, and respect the phone's reduce-motion setting.
- Use `AnimatedItems` for lists, `showAppSheet` for sheets and `Pressable` for anything tappable.
- In a tab or month page, use `context.savedStore` when the selected month does not matter, so swiping months rebuilds less.
- Debug and profile builds are a separate app, "DIVIDE test" (`.test`). Keep it that way: with the real ID, Android would ask to uninstall the owner's app and its data first.
- Measure on the owner's phone with `flutter run --profile -t tool/motion_check.dart`. It plays the app with made-up data and prints lines that begin with MOTION. Emulator drawing times say nothing about a phone.

## UI reference

`design/reference.png` is the visual style to follow. It shows a payments app, so take its look, not its features (no sending money, contacts or bills). What it shows:

- Near-black background, dark grey raised panels, white cards, one orange accent (roughly `#FF6F37`, estimated by eye).
- Large rounded corners on cards; pill-shaped buttons; circular icon buttons.
- Clean geometric sans-serif. Very large balance figure with the cents dimmed.
- Home: greeting, balance, orange action pills, a dark panel, then a white list card with round grey icons, title, small date line and right-aligned amount.
- Floating black pill navigation bar with an orange circle behind the active icon.
- Number entry: large amount on dark, white sheet below with a rounded-key keypad and a full-width orange button.
- Analytics: white card with thin rounded orange/black bars per month, a tooltip, a W/M/Y pill switch, and a two-column grid of light grey cards.
