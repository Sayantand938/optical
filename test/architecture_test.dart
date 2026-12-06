// Turns the import conventions in CLAUDE.md into checks. Pure Dart: it reads
// the source files and looks at their import lines.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:optical/features/shell/shell.dart';
import 'package:path/path.dart' as p;

final _import = RegExp(
  r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

class _Source {
  _Source(this.file) : text = file.readAsStringSync();
  final File file;
  final String text;

  /// Path relative to `lib/`, with forward slashes.
  late final String path = p
      .relative(file.path, from: 'lib')
      .replaceAll(r'\', '/');

  /// Every import / export target resolved to a path relative to `lib/`
  /// (package imports of other packages are returned as written).
  late final List<String> imports = [
    for (final m in _import.allMatches(text))
      if (m.group(1)! case final target)
        if (target.startsWith('package:optical/'))
          target.substring('package:optical/'.length)
        else if (target.startsWith('package:') || target.startsWith('dart:'))
          target
        else
          p.normalize(p.join(p.dirname(path), target)).replaceAll(r'\', '/'),
  ];

  /// `auth` for `features/auth/ui/x.dart`, or null outside a feature.
  late final String? feature = path.startsWith('features/')
      ? path.split('/')[1]
      : null;
}

List<_Source> _sources() => [
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      _Source(f),
];

void main() {
  final sources = _sources();

  test('data layers are only imported by the providers, dev code and their own feature', () {
    final bad = <String>[];
    for (final s in sources) {
      if (s.path == 'core/providers.dart' || s.path.startsWith('dev/')) {
        continue;
      }
      for (final i in s.imports) {
        final m = RegExp(r'^features/(\w+)/data/').firstMatch(i);
        if (m == null) continue;
        final owner = m.group(1);
        // One data layer may build on another's (customers on people).
        final fromData = s.path.contains('/data/');
        if (s.feature != owner && !fromData) bad.add('${s.path} -> $i');
      }
    }
    expect(bad, isEmpty);
  });

  test('a feature reaches another feature only through its barrel', () {
    final bad = <String>[];
    for (final s in sources) {
      for (final i in s.imports) {
        final m = RegExp(r'^features/(\w+)/(.+)$').firstMatch(i);
        if (m == null || m.group(1) == s.feature) continue;
        // `features/x/x.dart` is the barrel. Data-to-data is covered above.
        if (m.group(2) == '${m.group(1)}.dart') continue;
        if (s.path == 'core/providers.dart' || s.path.startsWith('dev/')) {
          continue;
        }
        if (s.path.contains('/data/') && i.contains('/data/')) continue;
        bad.add('${s.path} -> $i');
      }
    }
    expect(bad, isEmpty);
  });

  test(
    'core does not depend on features, except the providers and router wiring',
    () {
      final bad = [
        for (final s in sources)
          if (s.path.startsWith('core/') &&
              s.path != 'core/providers.dart' &&
              s.path != 'core/router.dart')
            for (final i in s.imports)
              if (i.startsWith('features/')) '${s.path} -> $i',
      ];
      expect(bad, isEmpty);
    },
  );

  test('ui and domain code never touch drift', () {
    final bad = [
      for (final s in sources)
        if (RegExp(r'^(features/\w+/(ui|domain)|core/ui)/').hasMatch(s.path))
          for (final i in s.imports)
            if (i.startsWith('package:drift') ||
                i.startsWith('core/database/') ||
                i.endsWith('database/database.dart') ||
                i.endsWith('database/app_database.dart'))
              '${s.path} -> $i',
    ];
    expect(bad, isEmpty);
  });

  test('widgets use material_ui, not flutter/material', () {
    final bad = [
      for (final s in sources)
        if (s.imports.contains('package:flutter/material.dart')) s.path,
    ];
    expect(bad, isEmpty);
  });

  test(
    'no file is orphaned: every file is imported or exported by another',
    () {
      final used = {for (final s in sources) ...s.imports};
      final orphans = [
        for (final s in sources)
          if (s.path != 'main.dart' && !used.contains(s.path)) s.path,
      ];
      expect(orphans, isEmpty);
    },
  );

  test('every feature has a barrel named after it', () {
    for (final dir in Directory(
      'lib/features',
    ).listSync().whereType<Directory>()) {
      final name = p.basename(dir.path);
      expect(
        File(p.join(dir.path, '$name.dart')).existsSync(),
        isTrue,
        reason: 'features/$name has no barrel',
      );
    }
  });

  test('the router declares its shell branches in the order of Branch', () {
    final router = File('lib/core/router.dart').readAsStringSync();
    final roots = [
      for (final m in RegExp(
        r"StatefulShellBranch\(\s*routes:\s*\[\s*GoRoute\(\s*path:\s*'([^']+)'",
      ).allMatches(router))
        m.group(1),
    ];
    expect(roots[Branch.orders], '/orders');
    expect(roots[Branch.customers], '/customers');
    expect(roots[Branch.consultants], '/consultants');
    expect(roots[Branch.users], '/users');
    expect(roots[Branch.backup], '/backup');
    expect(roots[Branch.settings], '/settings');
    expect(roots, hasLength(Branch.settings + 1));
  });
}
