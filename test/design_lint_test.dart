import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Design QA lint (PLAN 4.9): colors and text styles come only from the
/// design tokens in `lib/ui/theme/`.
///
/// Checked folders grow as screens are rebuilt on the design system;
/// upstream screens are added here when they are redesigned (M2+).
const checkedDirs = [
  'lib/ui',
  'lib/app',
  'lib/screens',
  'lib/review',
  'lib/halaqa',
];
const allowedDir = 'lib/ui/theme/';

final _forbidden = <RegExp, String>{
  RegExp(r'\bColor\('): 'raw Color(...)',
  RegExp(r'\bColor\.from'): 'raw Color.from...',
  RegExp(r'\bTextStyle\('): 'raw TextStyle(...)',
  // Material's named colors; Colors.transparent is allowed.
  RegExp(r'\bColors\.(?!transparent\b)'): 'Material Colors.*',
  RegExp(r'\bIcons\.'): 'Material Icons (use AppIcons)',
};

void main() {
  test('no raw colors, text styles or foreign icons outside the theme', () {
    final problems = <String>[];
    for (final dir in checkedDirs) {
      for (final entity in Directory(dir).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final path = entity.path.replaceAll(r'\', '/');
        if (path.startsWith(allowedDir)) continue;
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          for (final rule in _forbidden.entries) {
            if (rule.key.hasMatch(line)) {
              problems.add('$path:${i + 1}: ${rule.value}');
            }
          }
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
