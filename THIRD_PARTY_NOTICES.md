# Third-Party Notices

Luminous itself is licensed under the [MIT License](LICENSE).

Luminous is built on third-party open-source software. This file records the components the app
depends on and the platforms it targets, together with their licences. It records provenance. It
does not modify any upstream licence: each package remains under its own terms, and the upstream
`LICENSE` file inside each package is authoritative.

Version ranges below follow `pubspec.yaml`. Patch-level versions move as dependencies are updated
and are deliberately not pinned here; resolve the exact version from `pubspec.lock` for any given
checkout.

## Framework and language

| Component | Used for | Licence |
| --- | --- | --- |
| [Flutter](https://flutter.dev) / [Dart](https://dart.dev) | UI framework and language, including `flutter_localizations` | BSD-3-Clause |
| [Forui](https://forui.dev) (`forui`, `forui_hooks`, `forui_lucide`, `forui_phosphor`) | UI component library and theming | MIT |
| [Riverpod](https://riverpod.dev) (`flutter_riverpod`, `hooks_riverpod`, `riverpod_annotation`) | State management | MIT |
| [GoRouter](https://pub.dev/packages/go_router) | Declarative routing | BSD-3-Clause |
| [flutter_hooks](https://pub.dev/packages/flutter_hooks) | Hook primitives | MIT |
| [fpdart](https://pub.dev/packages/fpdart) | Functional result and option types | MIT |

## Data, storage and networking

| Component | Used for | Licence |
| --- | --- | --- |
| [Drift](https://drift.simonbinder.eu) (`drift`, `drift_dev`) + [sqlite3_flutter_libs](https://pub.dev/packages/sqlite3_flutter_libs) | Local database, cache-first reads and the pending-sync queue | MIT |
| SQLCipher (via `sqlite3_flutter_libs`) | Encryption of the local database on native platforms; the key lives in platform secure storage | BSD-style (Zetetic) |
| [Dio](https://pub.dev/packages/dio) | HTTP client | MIT |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Non-sensitive local preferences | BSD-3-Clause |
| [hive_ce](https://pub.dev/packages/hive_ce) | Key-value preference store (`lib/core/storage/kv_store.dart`) | Apache-2.0 |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | Secure token storage | BSD-3-Clause |
| [path_provider](https://pub.dev/packages/path_provider) | Platform directories | BSD-3-Clause |
| [connectivity_plus](https://pub.dev/packages/connectivity_plus) | Connectivity state | BSD-3-Clause |
| [cached_network_image](https://pub.dev/packages/cached_network_image) + [octo_image](https://pub.dev/packages/octo_image) | Image caching and placeholders | MIT |
| [flutter_image_compress](https://pub.dev/packages/flutter_image_compress) | Client-side image compression | MIT |
| [crypto](https://pub.dev/packages/crypto) | Hashing primitives | BSD-3-Clause |
| [clock](https://pub.dev/packages/clock) | Injectable time source | Apache-2.0 |

## UI, content and media

| Component | Used for | Licence |
| --- | --- | --- |
| [fl_chart](https://pub.dev/packages/fl_chart) | Trend and distribution charts | MIT |
| [table_calendar](https://pub.dev/packages/table_calendar) | Calendar and timeline navigation | Apache-2.0 |
| [shimmer](https://pub.dev/packages/shimmer) | Loading skeletons | BSD-3-Clause |
| [flutter_animate](https://pub.dev/packages/flutter_animate) | Declarative animation | BSD-3-Clause |
| [timeline_tile](https://pub.dev/packages/timeline_tile) | Timeline layout | MIT |
| [flutter_slidable](https://pub.dev/packages/flutter_slidable) | Swipe actions on list rows | MIT |
| [flutter_svg](https://pub.dev/packages/flutter_svg) | SVG rendering | MIT |
| [flutter_markdown_plus](https://pub.dev/packages/flutter_markdown_plus) | Markdown rendering for AI output | BSD-3-Clause |
| [crop_your_image](https://pub.dev/packages/crop_your_image) | Image cropping in the capture flow | Apache-2.0 |
| [flow_ui](https://pub.dev/packages/flow_ui) | Canvas-based flow visuals | MIT |
| [material_ui](https://pub.dev/packages/material_ui) | Material icon and surface primitives not yet superseded by Forui | BSD-3-Clause |
| [intl](https://pub.dev/packages/intl) | Date, number and locale formatting | BSD-3-Clause |
| [email_validator](https://pub.dev/packages/email_validator) | Email format validation | MIT |
| [units_converter](https://pub.dev/packages/units_converter) | Unit conversion | MIT |
| [graphview](https://pub.dev/packages/graphview) | Layered (Sugiyama) layout for the pharmacological relation graph | MIT |
| [flutter_gen_ai_chat_ui](https://pub.dev/packages/flutter_gen_ai_chat_ui) | Chat transcript rendering in the assistant | MIT |
| [a2ui_core](https://pub.dev/packages/a2ui_core) / [a2ui_flutter](https://pub.dev/packages/a2ui_flutter) | A2UI message protocol and rendering for the experimental generative surface slot | Apache-2.0 |
| [flutter_reorderable_grid_view](https://pub.dev/packages/flutter_reorderable_grid_view) | Drag-to-reorder in the surface customizer | MIT |
| [photo_view](https://pub.dev/packages/photo_view) | Zoomable image viewing for report and scan images | MIT |
| [fluid_adaptive](https://pub.dev/packages/fluid_adaptive) | Material 3 window size classes driving page padding, card density and max width | MIT |
| [animations](https://pub.dev/packages/animations) | Shared motion transitions across pages | BSD-3-Clause |
| [cupertino_ui](https://pub.dev/packages/cupertino_ui) | Cupertino primitives on iOS where Forui does not cover the surface | BSD-3-Clause |

## Device capabilities

| Component | Used for | Licence |
| --- | --- | --- |
| [image_picker](https://pub.dev/packages/image_picker) | Camera and gallery capture | BSD-3-Clause |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner) | Barcode scanning | BSD-3-Clause |
| [permission_handler](https://pub.dev/packages/permission_handler) | Runtime permission requests | MIT |
| `paddle_ocr_native` (local package under `pkgs/`) | On-device OCR for medicine box recognition | Apache-2.0 |
| [health](https://pub.dev/packages/health) | Read-only health-platform synchronisation | MIT |
| [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) | Local reminder scheduling and delivery | BSD-3-Clause |
| [timezone](https://pub.dev/packages/timezone) | Timezone data for scheduled notifications | BSD-3-Clause (timezone database carries its own public-domain terms) |
| [jpush_flutter](https://pub.dev/packages/jpush_flutter) | Push notification channel | MIT |
| [url_launcher](https://pub.dev/packages/url_launcher) | Opening external links | BSD-3-Clause |
| [share_plus](https://pub.dev/packages/share_plus) | System share sheet | BSD-3-Clause |
| [window_manager](https://pub.dev/packages/window_manager) | Desktop window sizing for the desktop target | MIT |
| [package_info_plus](https://pub.dev/packages/package_info_plus) | App version metadata | BSD-3-Clause |
| [workmanager](https://pub.dev/packages/workmanager) | Background task registration for deferred sync work | MIT |
| [add_2_calendar](https://pub.dev/packages/add_2_calendar) | Adding reminder schedules to the system calendar | MIT |
| [app_links](https://pub.dev/packages/app_links) | Universal / app link delivery for OAuth callbacks | BSD-3-Clause |
| [webview_flutter](https://pub.dev/packages/webview_flutter) | Embedded WebView for in-app OAuth authorisation | BSD-3-Clause |
| `llama_native` (local package under `pkgs/`) | On-device model runtime behind the experimental local assistant | MIT |

## Authentication

| Component | Used for | Licence |
| --- | --- | --- |
| [fluwx](https://pub.dev/packages/fluwx) | WeChat OAuth through the WeChat SDK | Apache-2.0 |
| [sign_in_with_apple](https://pub.dev/packages/sign_in_with_apple) | Sign in with Apple | MIT |

## Observability

| Component | Used for | Licence |
| --- | --- | --- |
| [Sentry](https://sentry.io) (`sentry`, `sentry_flutter`, `sentry_dio`) | Crash and error reporting | MIT |
| [Talker](https://pub.dev/packages/talker_flutter) | Unified logging with runtime level filtering | MIT |

## Code generation and tooling (development only)

| Component | Used for | Licence |
| --- | --- | --- |
| [build_runner](https://pub.dev/packages/build_runner) | Code generation driver | BSD-3-Clause |
| [freezed](https://pub.dev/packages/freezed) (`freezed`, `freezed_annotation`) | Immutable state and union types | MIT |
| [json_serializable](https://pub.dev/packages/json_serializable) | JSON serialisation | BSD-3-Clause |
| [riverpod_generator](https://pub.dev/packages/riverpod_generator) | Provider code generation | MIT |
| [go_router_builder](https://pub.dev/packages/go_router_builder) | Type-safe route generation | BSD-3-Clause |
| [mocktail](https://pub.dev/packages/mocktail) | Test doubles | MIT |
| [network_image_mock](https://pub.dev/packages/network_image_mock) | Network image test doubles | BSD-3-Clause |
| [flutter_lints](https://pub.dev/packages/flutter_lints) | Lint rule set | BSD-3-Clause |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) / [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) | Icon and splash generation | MIT |
| [device_info_plus](https://pub.dev/packages/device_info_plus) | Device metadata in tooling and diagnostics | BSD-3-Clause |
| [dart_pubspec_licenses](https://pub.dev/packages/dart_pubspec_licenses) | Generating the in-app third-party licence list | BSD-3-Clause |
| [arch_guard](https://pub.dev/packages/arch_guard) | Architecture conformance checks | MIT |

## Platform runtimes

| Component | Used for | Licence |
| --- | --- | --- |
| [Android SDK / AndroidX](https://developer.android.com) | Target platform (minSdk 26) and platform libraries | Apache-2.0 |
| [Kotlin](https://kotlinlang.org) / [Kotlin Multiplatform](https://kotlinlang.org/docs/multiplatform.html) | Shared platform layer in `native/` (step counting, baseline arithmetic, day splitting) and its Android/iOS bridge | Apache-2.0 |
| HarmonyOS ArkTS shell (`ohos/`) | HarmonyOS delivery surface; embeds the Web artifact behind an ArkTS shell | Huawei HarmonyOS SDK terms; not redistributed by this repository |
| WeChat Open SDK (Android / iOS) | WeChat OAuth on mobile, reached through `fluwx` | WeChat Open Platform terms; not redistributed by this repository |

The Wear OS companion app is a separate project under `../Luminous-watch` (Kotlin + Compose for Wear
OS, Apache-2.0 for Kotlin/Compose) with its own notice file; it is not built from this repository.

## Generated API client

`generated/lucent_api/` is generated from the OpenAPI contract published by
[Lucent](https://github.com/LuoMuLoyal/Lucent). It is not a third-party dependency: it is this
project's own generated code, produced by `openapi_retrofit_generator` and `build_runner` from the
contract source of truth.

## Reporting

If you believe a package is listed with the wrong licence, or a dependency is missing, please open
an issue. Licence corrections are treated as documentation defects.
## 完整依赖与许可（生成）

## Vendored source code (imported widgets)

The following files are copied from MIT-licensed open-source Flutter apps and adapted into
Luminous host components. Each vendored file keeps its attribution header; the upstream MIT notice and copyright line are reproduced here as required by the licence. Apache-2.0 Cura files keep the upstream NOTICE, and BSD-3-Clause cycle files keep the copyright, conditions, and disclaimer.

| Source project | Upstream commit | Licence / copyright | Vendored into |
| --- | --- | --- | --- |
| DoseWise (`MalicKAbdullah/dosewise`) | `cc9ac1e` | MIT — Copyright (c) 2026 Abdullah Malik | `lib/features/health_data/presentation/widgets/calendar/record_heatmap.dart` |
| My-Workouts (`chathushkaimasara/My-Workouts`) | `32ea39b` | MIT — Copyright (c) 2026 Chathushka Imasara | `lib/features/workout/presentation/widgets/{body_anatomy_map,exercise_database,workout_progress_chart,workout_route_preview}.dart` |
| Mobile Nutrition (`vincentkims49/mobile-nutrition-app`) | `601d7c3` | MIT — Copyright (c) 2023 Vincent Kimanzi | `imported/meal/meal_nutrition_card.dart` |
| Cal-AI (`ovishkh/Cal-AI`) | `76f3062` | MIT — Copyright (c) 2024 Ovi Shekh | `imported/meal/meal_macro_breakdown_card.dart` |
| vitalyzer (`veysel-ozdemir/vitalyzer`) | `dbde3a5` | MIT — Copyright (c) 2025 Veysel Ozdemir | `imported/meal/meal_nutrient_target_bars.dart` |
| Calories-Tracking (`qtuwn/Calories-Tracking`) | `2897c97` | MIT — Copyright (c) 2026 qtuwn | `lib/features/plan/presentation/widgets/meal_plan_summary_card.dart`, `lib/features/health_data/presentation/widgets/hydration/meal_hydration_tile.dart` |
| HealthPi Move (`Protocentral/healthypi_move_flutter`) | `9871339` | MIT — Copyright (c) 2024-2026 ProtoCentral | `lib/features/health_data/presentation/widgets/health/{health_ring_gauge,health_sparkline,health_trend_charts}.dart` |
| WaterPulse (`Yigtwxx/WaterPulse`) | `d0388ee` | MIT — Copyright (c) 2025 Yiğit ERDOĞAN | `lib/features/health_data/presentation/widgets/health/water/drop_gauge.dart` |
| GenUI Personal Health Companion (`rebelappstudio/genui_personal_health_companion`) | `47786ae` | MIT — Copyright (c) 2026 Rebel App Studio | `lib/features/health_data/presentation/widgets/health/health_sleep_chart.dart` |
| FITNS (`Parthmagdum/FITNS`) | `fed7119` | MIT — Copyright (c) 2026 Parth Magdum | `lib/features/health_data/presentation/widgets/activity/{week_bars,step_bars,sleep_summary_card}.dart`, `lib/features/health_data/presentation/widgets/vitals/{weight_trend_card,weight_insights}.dart` |
| health_tracker_reports (`mandarnilange/health_tracker_reports`) | `146409e` | MIT — Copyright (c) 2025 Mandar Nilange | `lib/features/labs/presentation/widgets/{biomarker_card,comparison_table}.dart`, `lib/features/labs/presentation/widgets/vitals/{vital_trend_chart,trend_indicator,vital_input_field}.dart` |
| Cura (`Tarun-032/Cura`) — Apache-2.0 NOTICE preserved in vendored files | `b417455` | Apache-2.0 — Copyright 2026 Tarun-032 | `lib/features/labs/presentation/widgets/{cura_trend_chart,cura_result_rows,cura_document_row,cura_timeline}.dart` |
| medication-tracker (`DevMostafaHegazy/medication-tracker`) | `9e8c23d` | MIT — Copyright (c) 2026 Mostafa Hegazy | `lib/features/meds/presentation/widgets/{blister_strip,medicine_card,taper_timeline,dose_history_calendar}.dart` + `{blister,taper,history,common,day_arc}/` + `imported/shared/notice_content_card.dart` |
| awesome-period-tracker (`photosunthesis/awesome-period-tracker`) | `25a8692` | BSD-3-Clause — Copyright (c) 2025 Sun Adriann Envidiado | `lib/features/cycle/presentation/widgets/{cycle_calendar,cycle_chips,cycle_phase_cards}.dart` + `models/`, `lib/features/cycle/domain/phase.dart` |
| mhabit (`FriesI23/mhabit`) | `4fa1ec3` | Apache-2.0 — Copyright 2023 Fries_I23 | `lib/features/habit/presentation/widgets/progress_ring.dart` |

### Ported / adapted pure logic

The following files are adapted from MIT-licensed open-source projects into pure Dart/TypeScript
logic helpers. Each file keeps its source path, commit, copyright and licence header; the same
MIT permission notice below applies.

| Source project | Upstream commit | Licence / copyright | Adapted into |
| --- | --- | --- | --- |
| My-Workouts (`chathushkaimasara/My-Workouts`) | `32ea39b` | MIT — Copyright (c) 2026 Chathushka Imasara | `lib/features/health_data/domain/health/session_metrics.dart`, `lib/features/workout/domain/{entities/workout,strength/one_rep_max,schedule/weekly_schedule,attendance/gym_attendance}.dart` |
| Open Wearables (`the-momentum/open-wearables`) | `8211379` | MIT — Copyright (c) 2025 Momentum | `lib/features/health_data/domain/sleep/{sleep_stages_analysis,sleep_naps}.dart`, `lib/features/health_data/domain/health/summaries.dart`, Lucent `apps/monolith/src/common/helpers/metrics/health-units.ts` |
| PulseFit (`TheodorAbel/PulseFit-Fitness-App`) | `3b4282f` | MIT — Copyright (c) 2026 Abel Tewodros | `lib/features/workout/domain/sessions/workout_analytics.dart` |
| Caloris (`ahkurdev/Calories`) | `847682b` | MIT — Copyright (c) 2026 Ahmad Kurniawan | `lib/features/record/domain/nutrition/weekly_statistics.dart` |

MIT License permission notice (applies to the vendored files above):

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software
> and associated documentation files (the "Software"), to deal in the Software without
> restriction, including without limitation the rights to use, copy, modify, merge, publish,
> distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
> Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or
> substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING
> BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
> NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
> DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
> OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

<!-- gen:third-party:start -->

本表由 `scripts/docs/third-party.dart` 从 `pubspec.lock` 生成，许可取自各包随包的 `LICENSE`。
共 333 个已解析包。上面的分节说明「为什么用它」，本表回答「解析到什么、什么许可」。

许可分布：BSD-3-Clause 160 · MIT 121 · Apache-2.0 30 · BSD-3-Clause（Flutter SDK） 8 · BSD-2-Clause 8 · 项目内包（本仓） 4 · MPL-2.0 2。

**强 copyleft（AGPL / GPL / LGPL）：无。**

**按文件 copyleft（MPL-2.0）：** MPL-2.0: dbus, nm。义务只覆盖这些包自身的源文件：不修改它们即无需公开本项目代码，分发时保留其许可声明即可。改动其文件则须公开被改文件。

| 包 | 版本 | 许可 |
| --- | --- | --- |
| [`_fe_analyzer_shared`](https://pub.dev/packages/_fe_analyzer_shared) | 103.0.0 | BSD-3-Clause |
| [`a2ui_core`](https://pub.dev/packages/a2ui_core) | 0.9.0 | Apache-2.0 |
| [`a2ui_flutter`](https://pub.dev/packages/a2ui_flutter) | 0.5.0 | Apache-2.0 |
| [`add_2_calendar`](https://pub.dev/packages/add_2_calendar) | 3.1.1 | MIT |
| [`analyzer`](https://pub.dev/packages/analyzer) | 13.3.0 | BSD-3-Clause |
| [`analyzer_buffer`](https://pub.dev/packages/analyzer_buffer) | 0.3.3 | MIT |
| [`android_file_picker`](https://pub.dev/packages/android_file_picker) | 2.4.0 | MIT |
| [`animations`](https://pub.dev/packages/animations) | 3.0.0 | BSD-3-Clause |
| [`ansicolor`](https://pub.dev/packages/ansicolor) | 2.0.3 | Apache-2.0 |
| [`app_links`](https://pub.dev/packages/app_links) | 7.2.2 | Apache-2.0 |
| [`app_links_linux`](https://pub.dev/packages/app_links_linux) | 1.0.4 | Apache-2.0 |
| [`app_links_platform_interface`](https://pub.dev/packages/app_links_platform_interface) | 2.0.4 | Apache-2.0 |
| [`app_links_web`](https://pub.dev/packages/app_links_web) | 1.0.5 | Apache-2.0 |
| [`arch_guard`](https://pub.dev/packages/arch_guard) | 1.10.0 | MIT |
| [`archive`](https://pub.dev/packages/archive) | 4.0.9 | MIT |
| [`args`](https://pub.dev/packages/args) | 2.7.0 | BSD-3-Clause |
| [`async`](https://pub.dev/packages/async) | 2.13.1 | BSD-3-Clause |
| [`boolean_selector`](https://pub.dev/packages/boolean_selector) | 2.1.2 | BSD-3-Clause |
| [`build`](https://pub.dev/packages/build) | 4.0.11 | BSD-3-Clause |
| [`build_cli_annotations`](https://pub.dev/packages/build_cli_annotations) | 2.1.1 | MIT |
| [`build_config`](https://pub.dev/packages/build_config) | 1.3.0 | BSD-3-Clause |
| [`build_daemon`](https://pub.dev/packages/build_daemon) | 4.1.1 | BSD-3-Clause |
| [`build_runner`](https://pub.dev/packages/build_runner) | 2.15.2 | BSD-3-Clause |
| [`built_collection`](https://pub.dev/packages/built_collection) | 5.1.1 | BSD-3-Clause |
| [`built_value`](https://pub.dev/packages/built_value) | 8.12.6 | BSD-3-Clause |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | 3.4.1 | MIT |
| [`cached_network_image_platform_interface`](https://pub.dev/packages/cached_network_image_platform_interface) | 4.1.1 | MIT |
| [`cached_network_image_web`](https://pub.dev/packages/cached_network_image_web) | 1.3.1 | MIT |
| [`carp_serializable`](https://pub.dev/packages/carp_serializable) | 3.0.0 | MIT |
| [`characters`](https://pub.dev/packages/characters) | 1.4.1 | BSD-3-Clause |
| [`charcode`](https://pub.dev/packages/charcode) | 1.4.0 | BSD-3-Clause |
| [`checked_yaml`](https://pub.dev/packages/checked_yaml) | 2.0.4 | BSD-3-Clause |
| [`cli_util`](https://pub.dev/packages/cli_util) | 0.4.2 | BSD-3-Clause |
| [`clock`](https://pub.dev/packages/clock) | 1.1.3 | Apache-2.0 |
| [`code_assets`](https://pub.dev/packages/code_assets) | 1.2.1 | BSD-3-Clause |
| [`code_builder`](https://pub.dev/packages/code_builder) | 4.11.1 | BSD-3-Clause |
| [`collection`](https://pub.dev/packages/collection) | 1.19.1 | BSD-3-Clause |
| [`connectivity_plus`](https://pub.dev/packages/connectivity_plus) | 7.3.2 | BSD-3-Clause |
| [`connectivity_plus_platform_interface`](https://pub.dev/packages/connectivity_plus_platform_interface) | 2.1.0 | BSD-3-Clause |
| [`convert`](https://pub.dev/packages/convert) | 3.1.2 | BSD-3-Clause |
| [`copy_with_extension`](https://pub.dev/packages/copy_with_extension) | 7.1.0 | MIT |
| [`crop_your_image`](https://pub.dev/packages/crop_your_image) | 2.0.1 | Apache-2.0 |
| [`cross_file`](https://pub.dev/packages/cross_file) | 0.3.5+5 | BSD-3-Clause |
| [`crypto`](https://pub.dev/packages/crypto) | 3.0.7 | BSD-3-Clause |
| [`csslib`](https://pub.dev/packages/csslib) | 1.0.2 | BSD-3-Clause |
| [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) | 1.1.8 | BSD-3-Clause |
| [`dart_pubspec_licenses`](https://pub.dev/packages/dart_pubspec_licenses) | 3.0.12 | MIT |
| [`dart_style`](https://pub.dev/packages/dart_style) | 3.1.13 | BSD-3-Clause |
| [`dbus`](https://pub.dev/packages/dbus) | 0.8.1 | MPL-2.0 |
| [`decimal`](https://pub.dev/packages/decimal) | 3.2.6 | Apache-2.0 |
| [`desktop_drop`](https://pub.dev/packages/desktop_drop) | 0.8.0 | Apache-2.0 |
| [`device_info_plus`](https://pub.dev/packages/device_info_plus) | 13.2.0 | BSD-3-Clause |
| [`device_info_plus_platform_interface`](https://pub.dev/packages/device_info_plus_platform_interface) | 8.1.0 | BSD-3-Clause |
| [`dio`](https://pub.dev/packages/dio) | 5.11.1 | MIT |
| [`dio_web_adapter`](https://pub.dev/packages/dio_web_adapter) | 2.1.2 | MIT |
| [`dots_indicator`](https://pub.dev/packages/dots_indicator) | 5.0.0 | MIT |
| [`drag_and_drop_lists`](https://pub.dev/packages/drag_and_drop_lists) | 0.4.2 | BSD-3-Clause |
| [`drift`](https://pub.dev/packages/drift) | 2.35.2 | MIT |
| [`drift_dev`](https://pub.dev/packages/drift_dev) | 2.35.1 | MIT |
| [`email_validator`](https://pub.dev/packages/email_validator) | 3.0.0 | MIT |
| [`equatable`](https://pub.dev/packages/equatable) | 2.1.0 | MIT |
| [`fake_async`](https://pub.dev/packages/fake_async) | 1.3.3 | Apache-2.0 |
| [`ffi`](https://pub.dev/packages/ffi) | 2.2.0 | BSD-3-Clause |
| [`ffi_leak_tracker`](https://pub.dev/packages/ffi_leak_tracker) | 0.1.2 | BSD-3-Clause |
| [`file`](https://pub.dev/packages/file) | 7.0.1 | BSD-3-Clause |
| [`file_picker`](https://pub.dev/packages/file_picker) | 13.6.1 | MIT |
| [`file_picker_darwin`](https://pub.dev/packages/file_picker_darwin) | 2.7.0 | MIT |
| [`file_picker_linux`](https://pub.dev/packages/file_picker_linux) | 2.1.0 | MIT |
| [`file_picker_platform_interface`](https://pub.dev/packages/file_picker_platform_interface) | 4.5.0 | MIT |
| [`file_picker_web`](https://pub.dev/packages/file_picker_web) | 4.3.0 | MIT |
| [`file_selector_linux`](https://pub.dev/packages/file_selector_linux) | 0.9.4 | BSD-3-Clause |
| [`file_selector_macos`](https://pub.dev/packages/file_selector_macos) | 0.9.5 | BSD-3-Clause |
| [`file_selector_platform_interface`](https://pub.dev/packages/file_selector_platform_interface) | 2.7.0 | BSD-3-Clause |
| [`file_selector_windows`](https://pub.dev/packages/file_selector_windows) | 0.9.3+5 | BSD-3-Clause |
| [`fixnum`](https://pub.dev/packages/fixnum) | 1.1.1 | BSD-3-Clause |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | 1.2.0 | MIT |
| [`fluid_adaptive`](https://pub.dev/packages/fluid_adaptive) | 2.0.0 | MIT |
| [`flutter`](https://pub.dev/packages/flutter) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | 4.5.2 | BSD-3-Clause |
| [`flutter_cache_manager`](https://pub.dev/packages/flutter_cache_manager) | 3.4.1 | MIT |
| [`flutter_driver`](https://pub.dev/packages/flutter_driver) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`flutter_gen_ai_chat_ui`](https://pub.dev/packages/flutter_gen_ai_chat_ui) | 2.20.0 | MIT |
| [`flutter_hooks`](https://pub.dev/packages/flutter_hooks) | 0.21.3+1 | MIT |
| [`flutter_image_compress`](https://pub.dev/packages/flutter_image_compress) | 2.5.1 | MIT |
| [`flutter_image_compress_common`](https://pub.dev/packages/flutter_image_compress_common) | 1.1.1 | MIT |
| [`flutter_image_compress_macos`](https://pub.dev/packages/flutter_image_compress_macos) | 1.1.0 | MIT |
| [`flutter_image_compress_ohos`](https://pub.dev/packages/flutter_image_compress_ohos) | 0.0.3+1 | MIT |
| [`flutter_image_compress_platform_interface`](https://pub.dev/packages/flutter_image_compress_platform_interface) | 1.1.0 | MIT |
| [`flutter_image_compress_web`](https://pub.dev/packages/flutter_image_compress_web) | 0.1.5+1 | MIT |
| [`flutter_keyboard_visibility`](https://pub.dev/packages/flutter_keyboard_visibility) | 7.0.1 | MIT |
| [`flutter_keyboard_visibility_linux`](https://pub.dev/packages/flutter_keyboard_visibility_linux) | 2.0.0 | MIT |
| [`flutter_keyboard_visibility_macos`](https://pub.dev/packages/flutter_keyboard_visibility_macos) | 2.0.0 | MIT |
| [`flutter_keyboard_visibility_platform_interface`](https://pub.dev/packages/flutter_keyboard_visibility_platform_interface) | 3.0.0 | MIT |
| [`flutter_keyboard_visibility_web`](https://pub.dev/packages/flutter_keyboard_visibility_web) | 3.0.0 | MIT |
| [`flutter_keyboard_visibility_windows`](https://pub.dev/packages/flutter_keyboard_visibility_windows) | 2.0.0 | MIT |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) | 0.14.4 | MIT |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | 6.0.0 | BSD-3-Clause |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | 22.3.2 | BSD-3-Clause |
| [`flutter_local_notifications_linux`](https://pub.dev/packages/flutter_local_notifications_linux) | 8.0.2 | BSD-3-Clause |
| [`flutter_local_notifications_platform_interface`](https://pub.dev/packages/flutter_local_notifications_platform_interface) | 12.2.0 | BSD-3-Clause |
| [`flutter_local_notifications_web`](https://pub.dev/packages/flutter_local_notifications_web) | 1.0.0 | BSD-3-Clause |
| [`flutter_local_notifications_windows`](https://pub.dev/packages/flutter_local_notifications_windows) | 3.1.1 | BSD-3-Clause |
| [`flutter_localizations`](https://pub.dev/packages/flutter_localizations) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`flutter_markdown_plus`](https://pub.dev/packages/flutter_markdown_plus) | 1.0.12 | BSD-3-Clause |
| [`flutter_math_fork`](https://pub.dev/packages/flutter_math_fork) | 0.7.4 | Apache-2.0 |
| [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) | 2.4.8 | MIT |
| [`flutter_plugin_android_lifecycle`](https://pub.dev/packages/flutter_plugin_android_lifecycle) | 2.0.35 | BSD-3-Clause |
| [`flutter_reorderable_grid_view`](https://pub.dev/packages/flutter_reorderable_grid_view) | 5.7.0 | BSD-3-Clause |
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | 3.4.3 | MIT |
| [`flutter_rust_bridge`](https://pub.dev/packages/flutter_rust_bridge) | 2.11.1 | MIT |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | 11.2.0 | BSD-3-Clause |
| [`flutter_secure_storage_darwin`](https://pub.dev/packages/flutter_secure_storage_darwin) | 0.4.3 | BSD-3-Clause |
| [`flutter_secure_storage_linux`](https://pub.dev/packages/flutter_secure_storage_linux) | 3.0.1 | BSD-3-Clause |
| [`flutter_secure_storage_platform_interface`](https://pub.dev/packages/flutter_secure_storage_platform_interface) | 2.1.1 | BSD-3-Clause |
| [`flutter_secure_storage_web`](https://pub.dev/packages/flutter_secure_storage_web) | 2.1.1 | BSD-3-Clause |
| [`flutter_secure_storage_windows`](https://pub.dev/packages/flutter_secure_storage_windows) | 4.2.2 | BSD-3-Clause |
| [`flutter_shaders`](https://pub.dev/packages/flutter_shaders) | 0.1.3 | BSD-3-Clause |
| [`flutter_slidable`](https://pub.dev/packages/flutter_slidable) | 4.0.3 | MIT |
| [`flutter_streaming_text_markdown`](https://pub.dev/packages/flutter_streaming_text_markdown) | 1.11.1 | MIT |
| [`flutter_svg`](https://pub.dev/packages/flutter_svg) | 2.3.0 | MIT |
| [`flutter_test`](https://pub.dev/packages/flutter_test) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`flutter_web_plugins`](https://pub.dev/packages/flutter_web_plugins) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`fluwx`](https://pub.dev/packages/fluwx) | 6.0.6 | Apache-2.0 |
| [`forui`](https://pub.dev/packages/forui) | 0.27.5 | MIT |
| [`forui_hooks`](https://pub.dev/packages/forui_hooks) | 0.27.0 | MIT |
| [`forui_lucide`](https://pub.dev/packages/forui_lucide) | 0.27.0 | MIT |
| [`forui_phosphor`](https://pub.dev/packages/forui_phosphor) | 0.27.0 | MIT |
| [`fpdart`](https://pub.dev/packages/fpdart) | 1.2.0 | MIT |
| [`freezed`](https://pub.dev/packages/freezed) | 4.0.1 | MIT |
| [`freezed_annotation`](https://pub.dev/packages/freezed_annotation) | 3.1.0 | MIT |
| [`fuchsia_remote_debug_protocol`](https://pub.dev/packages/fuchsia_remote_debug_protocol) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`glob`](https://pub.dev/packages/glob) | 2.1.3 | BSD-3-Clause |
| [`go_router`](https://pub.dev/packages/go_router) | 17.3.0 | BSD-3-Clause |
| [`go_router_builder`](https://pub.dev/packages/go_router_builder) | 4.5.0 | BSD-3-Clause |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | 8.2.1 | BSD-3-Clause |
| [`gpt_markdown`](https://pub.dev/packages/gpt_markdown) | 1.3.4 | BSD-3-Clause |
| [`graphs`](https://pub.dev/packages/graphs) | 2.3.2 | BSD-3-Clause |
| [`graphview`](https://pub.dev/packages/graphview) | 1.5.1 | MIT |
| [`group_button`](https://pub.dev/packages/group_button) | 5.3.4 | MIT |
| [`health`](https://pub.dev/packages/health) | 13.3.2 | MIT |
| [`hive_ce`](https://pub.dev/packages/hive_ce) | 2.22.0 | Apache-2.0 |
| [`hooks`](https://pub.dev/packages/hooks) | 2.2.0 | BSD-3-Clause |
| [`hooks_riverpod`](https://pub.dev/packages/hooks_riverpod) | 3.4.3 | MIT |
| [`html`](https://pub.dev/packages/html) | 0.15.6 | MIT |
| [`http`](https://pub.dev/packages/http) | 1.6.0 | BSD-3-Clause |
| [`http_multi_server`](https://pub.dev/packages/http_multi_server) | 3.2.2 | BSD-3-Clause |
| [`http_parser`](https://pub.dev/packages/http_parser) | 4.1.2 | BSD-3-Clause |
| [`image`](https://pub.dev/packages/image) | 4.8.0 | MIT |
| [`image_picker`](https://pub.dev/packages/image_picker) | 1.2.4 | Apache-2.0 |
| [`image_picker_android`](https://pub.dev/packages/image_picker_android) | 0.8.13+19 | Apache-2.0 |
| [`image_picker_for_web`](https://pub.dev/packages/image_picker_for_web) | 3.1.1 | BSD-3-Clause |
| [`image_picker_ios`](https://pub.dev/packages/image_picker_ios) | 0.8.13+6 | Apache-2.0 |
| [`image_picker_linux`](https://pub.dev/packages/image_picker_linux) | 0.2.2 | BSD-3-Clause |
| [`image_picker_macos`](https://pub.dev/packages/image_picker_macos) | 0.2.2+1 | BSD-3-Clause |
| [`image_picker_platform_interface`](https://pub.dev/packages/image_picker_platform_interface) | 2.11.2 | BSD-3-Clause |
| [`image_picker_windows`](https://pub.dev/packages/image_picker_windows) | 0.2.2 | BSD-3-Clause |
| [`integration_test`](https://pub.dev/packages/integration_test) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`intl`](https://pub.dev/packages/intl) | 0.20.3 | BSD-3-Clause |
| [`introduction_screen`](https://pub.dev/packages/introduction_screen) | 5.0.1 | MIT |
| [`io`](https://pub.dev/packages/io) | 1.0.5 | BSD-3-Clause |
| [`irondash_engine_context`](https://pub.dev/packages/irondash_engine_context) | 0.5.5 | MIT |
| [`irondash_message_channel`](https://pub.dev/packages/irondash_message_channel) | 0.7.0 | MIT |
| [`isolate_channel`](https://pub.dev/packages/isolate_channel) | 0.6.1 | BSD-3-Clause |
| [`jni`](https://pub.dev/packages/jni) | 0.14.2 | BSD-3-Clause |
| [`jpush_flutter`](https://pub.dev/packages/jpush_flutter) | 3.5.8 | MIT |
| [`json_annotation`](https://pub.dev/packages/json_annotation) | 4.12.0 | BSD-3-Clause |
| [`json_schema`](https://pub.dev/packages/json_schema) | 5.2.2 | MIT |
| [`json_schema_builder`](https://pub.dev/packages/json_schema_builder) | 0.1.7 | BSD-3-Clause |
| [`json_serializable`](https://pub.dev/packages/json_serializable) | 6.14.1 | BSD-3-Clause |
| [`leak_tracker`](https://pub.dev/packages/leak_tracker) | 11.0.2 | BSD-3-Clause |
| [`leak_tracker_flutter_testing`](https://pub.dev/packages/leak_tracker_flutter_testing) | 3.0.10 | BSD-3-Clause |
| [`leak_tracker_testing`](https://pub.dev/packages/leak_tracker_testing) | 3.0.2 | BSD-3-Clause |
| [`lints`](https://pub.dev/packages/lints) | 6.1.0 | BSD-3-Clause |
| [`listen`](https://pub.dev/packages/listen) | 1.0.1 | BSD-3-Clause |
| [`llama_native`](https://pub.dev/packages/llama_native) | 0.2.0 | 项目内包（本仓） |
| [`logging`](https://pub.dev/packages/logging) | 1.3.0 | BSD-3-Clause |
| [`lucent_api`](https://pub.dev/packages/lucent_api) | 1.0.0 | 项目内包（本仓） |
| [`luminous_native_bridge`](https://pub.dev/packages/luminous_native_bridge) | 0.1.0 | MIT |
| [`luminous_screenshots`](https://pub.dev/packages/luminous_screenshots) | 0.1.0 | 项目内包（本仓） |
| [`markdown`](https://pub.dev/packages/markdown) | 7.3.1 | BSD-3-Clause |
| [`matcher`](https://pub.dev/packages/matcher) | 0.12.20 | BSD-3-Clause |
| [`material_color_utilities`](https://pub.dev/packages/material_color_utilities) | 0.13.0 | Apache-2.0 |
| [`material_ui`](https://pub.dev/packages/material_ui) | 1.6.0 | BSD-3-Clause |
| [`meta`](https://pub.dev/packages/meta) | 1.19.0 | BSD-3-Clause |
| [`mime`](https://pub.dev/packages/mime) | 2.0.0 | BSD-3-Clause |
| [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) | 7.4.2 | BSD-3-Clause |
| [`mockito`](https://pub.dev/packages/mockito) | 5.8.1 | Apache-2.0 |
| [`mocktail`](https://pub.dev/packages/mocktail) | 1.0.5 | MIT |
| [`native_toolchain_c`](https://pub.dev/packages/native_toolchain_c) | 0.19.2 | BSD-3-Clause |
| [`nested`](https://pub.dev/packages/nested) | 1.0.0 | MIT |
| [`network_image_mock`](https://pub.dev/packages/network_image_mock) | 2.1.1 | BSD-3-Clause |
| [`nm`](https://pub.dev/packages/nm) | 0.6.0 | MPL-2.0 |
| [`objective_c`](https://pub.dev/packages/objective_c) | 9.4.1 | BSD-3-Clause |
| [`octo_image`](https://pub.dev/packages/octo_image) | 2.1.0 | MIT |
| [`package_config`](https://pub.dev/packages/package_config) | 2.2.0 | BSD-3-Clause |
| [`package_info_plus`](https://pub.dev/packages/package_info_plus) | 10.2.2 | BSD-3-Clause |
| [`package_info_plus_platform_interface`](https://pub.dev/packages/package_info_plus_platform_interface) | 4.1.0 | BSD-3-Clause |
| [`paddle_ocr_native`](https://pub.dev/packages/paddle_ocr_native) | 0.1.1 | 项目内包（本仓） |
| [`path`](https://pub.dev/packages/path) | 1.9.1 | BSD-3-Clause |
| [`path_parsing`](https://pub.dev/packages/path_parsing) | 1.1.0 | MIT |
| [`path_provider`](https://pub.dev/packages/path_provider) | 2.1.6 | BSD-3-Clause |
| [`path_provider_android`](https://pub.dev/packages/path_provider_android) | 2.2.23 | BSD-3-Clause |
| [`path_provider_foundation`](https://pub.dev/packages/path_provider_foundation) | 2.6.0 | BSD-3-Clause |
| [`path_provider_linux`](https://pub.dev/packages/path_provider_linux) | 2.2.1 | BSD-3-Clause |
| [`path_provider_platform_interface`](https://pub.dev/packages/path_provider_platform_interface) | 2.1.3 | BSD-3-Clause |
| [`path_provider_windows`](https://pub.dev/packages/path_provider_windows) | 2.3.0 | BSD-3-Clause |
| [`permission_handler`](https://pub.dev/packages/permission_handler) | 13.0.2 | MIT |
| [`permission_handler_android`](https://pub.dev/packages/permission_handler_android) | 14.1.1 | MIT |
| [`permission_handler_apple`](https://pub.dev/packages/permission_handler_apple) | 9.6.5 | MIT |
| [`permission_handler_html`](https://pub.dev/packages/permission_handler_html) | 0.1.4+1 | MIT |
| [`permission_handler_platform_interface`](https://pub.dev/packages/permission_handler_platform_interface) | 4.4.1 | MIT |
| [`permission_handler_windows`](https://pub.dev/packages/permission_handler_windows) | 0.2.4 | MIT |
| [`petitparser`](https://pub.dev/packages/petitparser) | 7.0.2 | MIT |
| [`photo_view`](https://pub.dev/packages/photo_view) | 0.15.0 | MIT |
| [`pixel_snap`](https://pub.dev/packages/pixel_snap) | 0.1.5 | MIT |
| [`platform`](https://pub.dev/packages/platform) | 3.1.6 | BSD-3-Clause |
| [`plugin_platform_interface`](https://pub.dev/packages/plugin_platform_interface) | 2.1.8 | BSD-3-Clause |
| [`pool`](https://pub.dev/packages/pool) | 1.5.2 | BSD-3-Clause |
| [`posix`](https://pub.dev/packages/posix) | 6.5.0 | MIT |
| [`preact_signals`](https://pub.dev/packages/preact_signals) | 1.9.4 | Apache-2.0 |
| [`process`](https://pub.dev/packages/process) | 5.0.5 | BSD-3-Clause |
| [`provider`](https://pub.dev/packages/provider) | 6.1.5+1 | MIT |
| [`pub_semver`](https://pub.dev/packages/pub_semver) | 2.2.1 | BSD-3-Clause |
| [`pubspec_parse`](https://pub.dev/packages/pubspec_parse) | 1.5.0 | BSD-3-Clause |
| [`quiver`](https://pub.dev/packages/quiver) | 3.2.2 | Apache-2.0 |
| [`rational`](https://pub.dev/packages/rational) | 2.2.3 | Apache-2.0 |
| [`recase`](https://pub.dev/packages/recase) | 4.1.0 | BSD-2-Clause |
| [`record_use`](https://pub.dev/packages/record_use) | 1.1.1 | BSD-3-Clause |
| [`rfc_6901`](https://pub.dev/packages/rfc_6901) | 0.2.1 | MIT |
| [`riverpod`](https://pub.dev/packages/riverpod) | 3.4.3 | MIT |
| [`riverpod_analyzer_utils`](https://pub.dev/packages/riverpod_analyzer_utils) | 1.0.0-dev.12 | MIT |
| [`riverpod_annotation`](https://pub.dev/packages/riverpod_annotation) | 4.0.7 | MIT |
| [`riverpod_generator`](https://pub.dev/packages/riverpod_generator) | 4.0.9 | MIT |
| [`rxdart`](https://pub.dev/packages/rxdart) | 0.28.0 | Apache-2.0 |
| [`screen_retriever`](https://pub.dev/packages/screen_retriever) | 0.2.2 | MIT |
| [`screen_retriever_linux`](https://pub.dev/packages/screen_retriever_linux) | 0.2.2 | MIT |
| [`screen_retriever_macos`](https://pub.dev/packages/screen_retriever_macos) | 0.2.2 | MIT |
| [`screen_retriever_platform_interface`](https://pub.dev/packages/screen_retriever_platform_interface) | 0.2.2 | MIT |
| [`screen_retriever_windows`](https://pub.dev/packages/screen_retriever_windows) | 0.2.2 | MIT |
| [`sentry`](https://pub.dev/packages/sentry) | 9.24.0 | BSD-3-Clause |
| [`sentry_dio`](https://pub.dev/packages/sentry_dio) | 9.24.0 | MIT |
| [`sentry_flutter`](https://pub.dev/packages/sentry_flutter) | 9.24.0 | MIT |
| [`settings_ui`](https://pub.dev/packages/settings_ui) | 4.0.2 | Apache-2.0 |
| [`share_plus`](https://pub.dev/packages/share_plus) | 13.3.1 | BSD-3-Clause |
| [`share_plus_platform_interface`](https://pub.dev/packages/share_plus_platform_interface) | 7.2.0 | BSD-3-Clause |
| [`shelf`](https://pub.dev/packages/shelf) | 1.4.2 | BSD-3-Clause |
| [`shelf_web_socket`](https://pub.dev/packages/shelf_web_socket) | 3.0.0 | BSD-3-Clause |
| [`shimmer`](https://pub.dev/packages/shimmer) | 4.0.0 | BSD-3-Clause |
| [`sign_in_with_apple`](https://pub.dev/packages/sign_in_with_apple) | 8.2.0 | MIT |
| [`sign_in_with_apple_platform_interface`](https://pub.dev/packages/sign_in_with_apple_platform_interface) | 2.0.0 | MIT |
| [`sign_in_with_apple_web`](https://pub.dev/packages/sign_in_with_apple_web) | 3.0.0 | MIT |
| [`simple_gesture_detector`](https://pub.dev/packages/simple_gesture_detector) | 0.2.1 | Apache-2.0 |
| [`sky_engine`](https://pub.dev/packages/sky_engine) | 0.0.0 | BSD-3-Clause（Flutter SDK） |
| [`source_gen`](https://pub.dev/packages/source_gen) | 4.2.3 | BSD-3-Clause |
| [`source_helper`](https://pub.dev/packages/source_helper) | 1.3.12 | Apache-2.0 |
| [`source_span`](https://pub.dev/packages/source_span) | 1.10.2 | BSD-3-Clause |
| [`sqflite`](https://pub.dev/packages/sqflite) | 2.4.3 | BSD-2-Clause |
| [`sqflite_android`](https://pub.dev/packages/sqflite_android) | 2.4.3 | BSD-2-Clause |
| [`sqflite_common`](https://pub.dev/packages/sqflite_common) | 2.5.11 | BSD-2-Clause |
| [`sqflite_darwin`](https://pub.dev/packages/sqflite_darwin) | 2.4.3 | BSD-2-Clause |
| [`sqflite_platform_interface`](https://pub.dev/packages/sqflite_platform_interface) | 2.4.1 | BSD-2-Clause |
| [`sqlite3`](https://pub.dev/packages/sqlite3) | 3.7.0 | MIT |
| [`sqlparser`](https://pub.dev/packages/sqlparser) | 0.45.0 | MIT |
| [`stack_trace`](https://pub.dev/packages/stack_trace) | 1.12.2 | BSD-3-Clause |
| [`state_notifier`](https://pub.dev/packages/state_notifier) | 1.0.0 | MIT |
| [`stream_channel`](https://pub.dev/packages/stream_channel) | 2.1.4 | BSD-3-Clause |
| [`stream_transform`](https://pub.dev/packages/stream_transform) | 2.1.1 | BSD-3-Clause |
| [`string_scanner`](https://pub.dev/packages/string_scanner) | 1.4.1 | BSD-3-Clause |
| [`sugar`](https://pub.dev/packages/sugar) | 4.0.0 | MIT |
| [`super_clipboard`](https://pub.dev/packages/super_clipboard) | 0.9.1 | MIT |
| [`super_native_extensions`](https://pub.dev/packages/super_native_extensions) | 0.9.1 | MIT |
| [`sync_http`](https://pub.dev/packages/sync_http) | 0.3.1 | BSD-3-Clause |
| [`synchronized`](https://pub.dev/packages/synchronized) | 3.4.1 | MIT |
| [`table_calendar`](https://pub.dev/packages/table_calendar) | 3.3.0 | Apache-2.0 |
| [`talker`](https://pub.dev/packages/talker) | 5.1.20 | MIT |
| [`talker_flutter`](https://pub.dev/packages/talker_flutter) | 5.1.20 | MIT |
| [`talker_logger`](https://pub.dev/packages/talker_logger) | 5.1.20 | MIT |
| [`term_glyph`](https://pub.dev/packages/term_glyph) | 1.2.2 | BSD-3-Clause |
| [`test_api`](https://pub.dev/packages/test_api) | 0.7.14 | BSD-3-Clause |
| [`timeline_tile`](https://pub.dev/packages/timeline_tile) | 2.0.0 | MIT |
| [`timezone`](https://pub.dev/packages/timezone) | 0.11.2 | BSD-2-Clause |
| [`tuple`](https://pub.dev/packages/tuple) | 2.0.2 | BSD-2-Clause |
| [`typed_data`](https://pub.dev/packages/typed_data) | 1.4.0 | BSD-3-Clause |
| [`units_converter`](https://pub.dev/packages/units_converter) | 3.3.2 | MIT |
| [`universal_io`](https://pub.dev/packages/universal_io) | 2.3.1 | Apache-2.0 |
| [`universal_platform`](https://pub.dev/packages/universal_platform) | 1.1.0 | MIT |
| [`uri`](https://pub.dev/packages/uri) | 1.0.0 | BSD-3-Clause |
| [`url_launcher`](https://pub.dev/packages/url_launcher) | 6.3.3 | BSD-3-Clause |
| [`url_launcher_android`](https://pub.dev/packages/url_launcher_android) | 6.3.32 | BSD-3-Clause |
| [`url_launcher_ios`](https://pub.dev/packages/url_launcher_ios) | 6.4.1 | BSD-3-Clause |
| [`url_launcher_linux`](https://pub.dev/packages/url_launcher_linux) | 3.2.2 | BSD-3-Clause |
| [`url_launcher_macos`](https://pub.dev/packages/url_launcher_macos) | 3.2.5 | BSD-3-Clause |
| [`url_launcher_platform_interface`](https://pub.dev/packages/url_launcher_platform_interface) | 2.3.2 | BSD-3-Clause |
| [`url_launcher_web`](https://pub.dev/packages/url_launcher_web) | 2.4.3 | BSD-3-Clause |
| [`url_launcher_windows`](https://pub.dev/packages/url_launcher_windows) | 3.1.5 | BSD-3-Clause |
| [`uuid`](https://pub.dev/packages/uuid) | 4.5.3 | MIT |
| [`val_highlight`](https://pub.dev/packages/val_highlight) | 0.1.0 | BSD-3-Clause |
| [`val_highlight_flutter`](https://pub.dev/packages/val_highlight_flutter) | 0.1.0 | BSD-3-Clause |
| [`val_latex`](https://pub.dev/packages/val_latex) | 0.1.3 | BSD-3-Clause |
| [`val_latex_flutter`](https://pub.dev/packages/val_latex_flutter) | 0.1.3 | BSD-3-Clause |
| [`vector_graphics`](https://pub.dev/packages/vector_graphics) | 1.2.2 | BSD-3-Clause |
| [`vector_graphics_codec`](https://pub.dev/packages/vector_graphics_codec) | 1.1.13 | BSD-3-Clause |
| [`vector_graphics_compiler`](https://pub.dev/packages/vector_graphics_compiler) | 1.2.6 | BSD-3-Clause |
| [`vector_math`](https://pub.dev/packages/vector_math) | 2.4.4 | BSD-3-Clause |
| [`video_player`](https://pub.dev/packages/video_player) | 2.14.1 | BSD-3-Clause |
| [`video_player_android`](https://pub.dev/packages/video_player_android) | 2.12.2 | BSD-3-Clause |
| [`video_player_avfoundation`](https://pub.dev/packages/video_player_avfoundation) | 2.12.3 | BSD-3-Clause |
| [`video_player_platform_interface`](https://pub.dev/packages/video_player_platform_interface) | 6.9.0 | BSD-3-Clause |
| [`video_player_web`](https://pub.dev/packages/video_player_web) | 2.4.0 | BSD-3-Clause |
| [`vm_service`](https://pub.dev/packages/vm_service) | 15.2.0 | BSD-3-Clause |
| [`watcher`](https://pub.dev/packages/watcher) | 1.2.1 | BSD-3-Clause |
| [`web`](https://pub.dev/packages/web) | 1.1.1 | BSD-3-Clause |
| [`web_socket`](https://pub.dev/packages/web_socket) | 1.0.1 | BSD-3-Clause |
| [`web_socket_channel`](https://pub.dev/packages/web_socket_channel) | 3.0.3 | BSD-3-Clause |
| [`webdriver`](https://pub.dev/packages/webdriver) | 3.1.0 | Apache-2.0 |
| [`webview_flutter`](https://pub.dev/packages/webview_flutter) | 4.14.1 | BSD-3-Clause |
| [`webview_flutter_android`](https://pub.dev/packages/webview_flutter_android) | 4.14.1 | BSD-3-Clause |
| [`webview_flutter_platform_interface`](https://pub.dev/packages/webview_flutter_platform_interface) | 2.15.1 | BSD-3-Clause |
| [`webview_flutter_wkwebview`](https://pub.dev/packages/webview_flutter_wkwebview) | 3.27.0 | BSD-3-Clause |
| [`win32`](https://pub.dev/packages/win32) | 6.3.0 | BSD-3-Clause |
| [`win32_registry`](https://pub.dev/packages/win32_registry) | 3.0.3 | BSD-3-Clause |
| [`window_manager`](https://pub.dev/packages/window_manager) | 0.5.2 | MIT |
| [`windows_file_picker`](https://pub.dev/packages/windows_file_picker) | 2.2.0 | MIT |
| [`workmanager`](https://pub.dev/packages/workmanager) | 0.10.10 | MIT |
| [`workmanager_android`](https://pub.dev/packages/workmanager_android) | 0.10.9 | MIT |
| [`workmanager_apple`](https://pub.dev/packages/workmanager_apple) | 0.9.11 | MIT |
| [`workmanager_linux`](https://pub.dev/packages/workmanager_linux) | 0.1.1+1 | MIT |
| [`workmanager_platform_interface`](https://pub.dev/packages/workmanager_platform_interface) | 0.10.5 | MIT |
| [`workmanager_web`](https://pub.dev/packages/workmanager_web) | 0.2.0 | MIT |
| [`xdg_directories`](https://pub.dev/packages/xdg_directories) | 1.1.0 | BSD-3-Clause |
| [`xml`](https://pub.dev/packages/xml) | 6.6.1 | MIT |
| [`yaml`](https://pub.dev/packages/yaml) | 3.1.4 | MIT |
| [`yaml_edit`](https://pub.dev/packages/yaml_edit) | 2.2.4 | BSD-3-Clause |

<!-- gen:third-party:end -->
