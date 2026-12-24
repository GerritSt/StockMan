---
title: Take the old app out and keep its two best parts
status: done
done: 2026-12-24
actual: 0.3
phase: Build
who: Unclaimed
estimate: 2
order: 1
created: 2026-12-24
from: Gerrit wants Ignus to play with a first version on 4 January 2027
branch: feature/team-clear-old-app
story: P3
design: docs/architecture/lasting-code.md
outcome: The project holds one app, and every agent reads only code that is meant to stay.
contract: Move the file on the phone to storage/phone_file.dart and the Excel writer to output/excel.dart, with their tests. Everything else of the old app leaves the project.
acceptance: Nothing of the old app is left in lib or test, and no package is listed that the new app does not use. The project compiles, and the tests for the phone file and the Excel writer pass.
depends: none
owns: stockman/lib/activity_sample.dart stockman/lib/main.dart stockman/lib/src/Pages/Activities/activities_page.dart stockman/lib/src/Pages/Camp/camp_form_page.dart stockman/lib/src/Pages/Camp/camp_management_page.dart stockman/lib/src/Pages/Changeslog/changeslog_page.dart stockman/lib/src/Pages/Home/add_cattle_page.dart stockman/lib/src/Pages/Home/cattle_info_page.dart stockman/lib/src/Pages/Home/home_page.dart stockman/lib/src/Pages/Login/login_page.dart stockman/lib/src/Pages/Login/profile_gate.dart stockman/lib/src/Pages/Login/register_page.dart stockman/lib/src/Pages/Profile/edit_profile_page.dart stockman/lib/src/Pages/Profile/farm_form_page.dart stockman/lib/src/Pages/Profile/farm_management_page.dart stockman/lib/src/Pages/Profile/profile_page.dart stockman/lib/src/Pages/Statistics/statistics_page.dart stockman/lib/src/Pages/main_page.dart stockman/lib/src/config/app_theme.dart stockman/lib/src/config/constants.dart stockman/lib/src/config/supabase_config.dart stockman/lib/src/config/text_theme.dart stockman/lib/src/demo/demo_app.dart stockman/lib/src/demo/demo_data.dart stockman/lib/src/demo/demo_tools.dart stockman/lib/src/features/activities/activity_book.dart stockman/lib/src/features/activities/animal_history.dart stockman/lib/src/features/activities/animal_page.dart stockman/lib/src/features/activities/cattle_register.dart stockman/lib/src/features/activities/journal.dart stockman/lib/src/features/activities/look.dart stockman/lib/src/features/activities/session_review.dart stockman/lib/src/features/activities/session_view.dart stockman/lib/src/features/activities/setup.dart stockman/lib/src/features/activities/workbook.dart stockman/lib/src/herd/herd_repository.dart stockman/lib/src/herd/herd_workspace.dart stockman/lib/src/herd/kraal_check.dart stockman/lib/src/herd/registration.dart stockman/lib/src/herd/tag_lookup.dart stockman/lib/src/models/calving.dart stockman/lib/src/models/cattle_document.dart stockman/lib/src/models/cattle_profile.dart stockman/lib/src/models/farmer_profile.dart stockman/lib/src/models/pregnancy.dart stockman/lib/src/models/treatment_log.dart stockman/lib/src/models/weight_log.dart stockman/lib/src/providers/calving_db_service.dart stockman/lib/src/providers/camp_db_service.dart stockman/lib/src/providers/cattle_db_service.dart stockman/lib/src/providers/cattle_document_db_service.dart stockman/lib/src/providers/farm_db_service.dart stockman/lib/src/providers/farmer_db_service.dart stockman/lib/src/providers/pregnancy_db_service.dart stockman/lib/src/providers/profile_image_service.dart stockman/lib/src/providers/stock_data.dart stockman/lib/src/providers/treatment_log_db_service.dart stockman/lib/src/providers/weight_log_db_service.dart stockman/lib/src/utils/helper_functions.dart stockman/lib/src/utils/validation.dart stockman/lib/src/widgets/gps_location_picker.dart stockman/lib/src/widgets/navigation_bar.dart stockman/test/activity_book_test.dart stockman/test/activity_export_test.dart stockman/test/activity_register_test.dart stockman/test/animal_page_test.dart stockman/test/demo_test.dart stockman/test/development_setup_test.dart stockman/test/herd_models_test.dart stockman/test/herd_workspace_test.dart stockman/test/kraal_check_test.dart stockman/test/registration_test.dart stockman/test/restart_export_test.dart stockman/test/session_list_test.dart stockman/test/session_setup_test.dart stockman/test/weight_confirmation_test.dart stockman/test/widget_test.dart stockman/pubspec.yaml stockman/pubspec.lock stockman/android/app/build.gradle stockman/android/app/src/main/AndroidManifest.xml stockman/ios/Runner/AppDelegate.swift stockman/ios/Runner/Info.plist stockman/ios/Flutter/Debug.xcconfig stockman/ios/Flutter/Release.xcconfig stockman/linux/flutter/generated_plugin_registrant.cc stockman/linux/flutter/generated_plugins.cmake stockman/macos/Flutter/GeneratedPluginRegistrant.swift stockman/windows/flutter/generated_plugin_registrant.cc stockman/windows/flutter/generated_plugins.cmake stockman/lib/storage/phone_file.dart stockman/lib/output/excel.dart stockman/test/storage/phone_file_test.dart stockman/test/output/excel_test.dart docs/build-log/clear-old-app.md
---

**Claim it only when the board says AVAILABLE.**

**The app.** StockMan is a Flutter app for cattle farmers in South Africa. It is used outdoors, with one hand, often without signal. This task is part of the [first version for Ignus](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#ignuss-version-on-4-january), a farmer who will play with it using invented cattle.

**Read first,** in this order: [how agents build together](../docs/plans/stages/2-field-mvp/mvp-build-together.md), [how the code is laid out](../stockman/README.md), then the [code design](../docs/plans/stages/2-field-mvp/mvp-code-design.md).

**Where it fits.** Waits for nothing. Opens [First working slice](2026-12-24-first-slice.md). Can run beside [Farm service](2026-12-24-farm-service.md).

**Look at.** Nothing to draw here.

**What you get.** The old app, whose code Gerrit allowed to go: "We can scrap the entire old app if necessary."

**Build.**

- `storage/phone_file.dart`, from the old journal: read all lines, add one, drop a half line at the end, stop on a damaged one.
- `output/excel.dart`, from the old workbook: a sheet from rows, without any knowledge of sessions.
- Packages for maps, location, Google sign-in, links, the number wheel and settings files go, with their permissions and keys on Android and iPhone. `pdf` and `printing` come in at the versions the code design names.
- A plain start page until the [first slice](2026-12-24-first-slice.md) replaces it.

**Fixed.** A half written line never damages the lines before it. 0017 stays text in Excel and 348.5 a number.

**You decide.** Names and shape of the two parts, as long as they read easily. Write down in the build log what you chose and why.

**Failure to prevent.** Losing the careful file handling of the old app together with its pages.

**Outside this task.** New screens and new records. The old app stays readable on `test/v1.0.0-alpha.2`.

**Before you finish.** Change only the files under `owns`. In `stockman/`, `dart format --line-length 110` changes nothing, `flutter analyze` is clean, and all tests pass with Flutter 3.32.8. Fill the [build log](../docs/build-log/README.md) page `docs/build-log/clear-old-app.md` for Gerrit, in plain words. If something here is unclear or does not fit the code design, write Blocked with the question and stop.

Understanding: Everything of the old app goes, so agents only read code that is meant to stay. Two parts move over with better tests: adding a line to a file without ever harming the lines before it, and writing an Excel sheet. The failure to prevent is losing the careful file handling. Proof: tests that stop the phone at every byte of a save.

Evidence: Flutter 3.32.8. `flutter analyze` is clean and all 9 tests pass, among them a save stopped at every byte. The packages resolve with pdf 3.11.3 instead of 3.12.0, because the newer one asks for a newer Flutter. An Android build is made by GitHub on the build branch, not here.

Next: The first slice puts the farm behind the start page. The code design's versions of `pdf` and `printing` are corrected with it.
