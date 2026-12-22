import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which Claro CRM v2 the app talks to (docs/conventions.md section 6).
///
/// The address of each one is added with the API client (crm-v2 spec
/// 20261222-1645, task B1 with the bundle).
enum Environment {
  /// v2 dev: a developer's machine or the dev server.
  dev,

  /// v2 UAT: where the owner and field users try a build before it ships.
  uat,

  /// v2 production. Built only by the release workflow, after the owner
  /// approves.
  prod,
}

/// The environment this build runs against. Set once, by the entry point
/// (`main_dev.dart`, `main_uat.dart`, `main_prod.dart`); reading it before then
/// is a programming error.
final environmentProvider = Provider<Environment>(
  (ref) => throw StateError(
    'The environment is set by the entry point (main_<environment>.dart).',
  ),
);
