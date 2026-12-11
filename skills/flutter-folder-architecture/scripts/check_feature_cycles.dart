// Checks a Flutter/Dart project's feature dependencies.
//
// Reports:
//   1. Groups of features that depend on each other in a cycle, with the
//      imports that create each link.
//   2. Imports from foundational folders (by default lib/core and lib/shared)
//      into feature folders.
//
// Usage (from anywhere; needs only the Dart SDK, no packages):
//   dart run <skill>/scripts/check_feature_cycles.dart [project_dir]
//       [--features lib/features] [--foundation core,shared]
//
//   project_dir   Project root containing pubspec.yaml. Default: current dir.
//   --features    Folder whose direct subfolders are features.
//                 Default: lib/features. For a feature-first app without a
//                 features/ folder, pass --features lib (then every top-level
//                 folder in lib/ except the foundation folders and config/,
//                 app/ is treated as a feature).
//   --foundation  Comma-separated folders under lib/ that must not import
//                 features. Default: core,shared.
//
// Exit code: 0 when there are no cycles and no foundation violations,
// 1 when there are, 2 on a usage error.

import 'dart:io';

void main(List<String> args) {
  var projectDir = '.';
  var featuresArg = 'lib/features';
  var foundation = ['core', 'shared'];

  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '--features' && i + 1 < args.length) {
      featuresArg = args[++i];
    } else if (a == '--foundation' && i + 1 < args.length) {
      foundation = args[++i]
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (a == '-h' || a == '--help') {
      stdout.writeln(
        'Usage: dart run check_feature_cycles.dart [project_dir] '
        '[--features lib/features] [--foundation core,shared]',
      );
      exit(0);
    } else if (a.startsWith('--')) {
      stderr.writeln('Unknown option: $a');
      exit(2);
    } else {
      projectDir = a;
    }
  }

  final root = Directory(projectDir).absolute;
  final pubspec = File(_join(root.path, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    stderr.writeln('No pubspec.yaml in ${root.path}');
    exit(2);
  }
  final nameMatch = RegExp(
    r'^name:\s*([A-Za-z0-9_]+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  final packageName = nameMatch?.group(1);

  final libDir = Directory(_join(root.path, 'lib'));
  final featuresDir = Directory(_join(root.path, featuresArg));
  if (!featuresDir.existsSync()) {
    stderr.writeln(
      'No features folder at $featuresArg. Pass --features <dir> '
      '(for example --features lib).',
    );
    exit(2);
  }

  final libPath = _normalize(libDir.path);
  final featuresPath = _normalize(featuresDir.path);
  final featuresIsLib = featuresPath == libPath;
  final notFeatures = {...foundation, 'config', 'app'};

  // Which feature (or foundation folder) a lib-relative path belongs to.
  String? featureOf(String absPath) {
    if (!absPath.startsWith('$featuresPath/')) return null;
    final rest = absPath.substring(featuresPath.length + 1);
    final slash = rest.indexOf('/');
    if (slash < 0) return null; // A file directly in the features folder.
    final name = rest.substring(0, slash);
    if (featuresIsLib && notFeatures.contains(name)) return null;
    return name;
  }

  String? foundationOf(String absPath) {
    for (final f in foundation) {
      if (absPath.startsWith('$libPath/$f/')) return f;
    }
    return null;
  }

  final directive = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );

  // feature -> feature -> list of "from -> to" import examples.
  final edges = <String, Map<String, List<String>>>{};
  final foundationViolations = <String>[];

  final dartFiles = libDir
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !_isGenerated(f.path));

  for (final file in dartFiles) {
    final from = _normalize(file.absolute.path);
    final fromFeature = featureOf(from);
    final fromFoundation = foundationOf(from);
    if (fromFeature == null && fromFoundation == null) continue;

    for (final m in directive.allMatches(file.readAsStringSync())) {
      final uri = m.group(1)!;
      final String target;
      if (uri.startsWith('package:')) {
        if (packageName == null || !uri.startsWith('package:$packageName/')) {
          continue;
        }
        target = '$libPath/${uri.substring('package:$packageName/'.length)}';
      } else if (uri.startsWith('dart:') || uri.contains(':')) {
        continue;
      } else {
        target = _normalize(_join(File(from).parent.path, uri));
      }

      final toFeature = featureOf(target);
      if (toFeature == null) continue;
      final relFrom = from.substring(libPath.length + 1);
      final relTo = target.substring(libPath.length + 1);

      if (fromFoundation != null) {
        foundationViolations.add('lib/$relFrom -> lib/$relTo');
      } else if (fromFeature != toFeature) {
        edges
            .putIfAbsent(fromFeature!, () => {})
            .putIfAbsent(toFeature, () => [])
            .add('lib/$relFrom -> lib/$relTo');
      }
    }
  }

  final cycles = _stronglyConnected(edges).where((c) => c.length > 1).toList();

  if (cycles.isEmpty) {
    stdout.writeln('No feature dependency cycles.');
  } else {
    stdout.writeln('Feature dependency cycles: ${cycles.length}');
    for (final group in cycles) {
      group.sort();
      stdout.writeln('\nThese features all depend on each other: '
          '${group.join(', ')}');
      for (final a in group) {
        for (final b in group) {
          final links = edges[a]?[b];
          if (links == null) continue;
          final mutual = edges[b]?[a] != null ? '  (both directions)' : '';
          stdout.writeln('  $a -> $b$mutual');
          for (final l in links.take(3)) {
            stdout.writeln('      $l');
          }
          if (links.length > 3) {
            stdout.writeln('      ... and ${links.length - 3} more');
          }
        }
      }
    }
  }

  if (foundationViolations.isNotEmpty) {
    stdout.writeln('\n${foundation.join('/')} importing features: '
        '${foundationViolations.length}');
    for (final v in foundationViolations) {
      stdout.writeln('  $v');
    }
  }

  exit(cycles.isEmpty && foundationViolations.isEmpty ? 0 : 1);
}

bool _isGenerated(String path) =>
    RegExp(r'\.(g|freezed|gr|mocks|config)\.dart$').hasMatch(path);

String _join(String a, String b) =>
    b.startsWith('/') ? b : (a.endsWith('/') ? '$a$b' : '$a/$b');

String _normalize(String path) {
  final parts = <String>[];
  for (final p in path.replaceAll('\\', '/').split('/')) {
    if (p.isEmpty || p == '.') continue;
    if (p == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(p);
    }
  }
  return '/${parts.join('/')}';
}

/// Tarjan's algorithm: groups of nodes that can all reach each other.
List<List<String>> _stronglyConnected(Map<String, Map<String, List<String>>> g) {
  final nodes = {...g.keys, for (final m in g.values) ...m.keys};
  var index = 0;
  final indexOf = <String, int>{};
  final low = <String, int>{};
  final stack = <String>[];
  final onStack = <String>{};
  final result = <List<String>>[];

  void visit(String v) {
    indexOf[v] = low[v] = index++;
    stack.add(v);
    onStack.add(v);
    for (final w in g[v]?.keys ?? const <String>[]) {
      if (!indexOf.containsKey(w)) {
        visit(w);
        low[v] = low[v]! < low[w]! ? low[v]! : low[w]!;
      } else if (onStack.contains(w)) {
        low[v] = low[v]! < indexOf[w]! ? low[v]! : indexOf[w]!;
      }
    }
    if (low[v] == indexOf[v]) {
      final group = <String>[];
      String w;
      do {
        w = stack.removeLast();
        onStack.remove(w);
        group.add(w);
      } while (w != v);
      result.add(group);
    }
  }

  for (final v in nodes) {
    if (!indexOf.containsKey(v)) visit(v);
  }
  return result;
}
