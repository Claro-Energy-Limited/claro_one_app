// The no-literals check (crm-v2 spec 20261222-1719, task U2): a screen or
// widget under lib/ui takes every colour, size, font and duration from the
// theme (lib/ui/core/theme), so the app has one look and one place to change
// it. The CLI wiring is `dart run tool/check.dart literals`.
//
// Refused:
//   colour    `Colors.` (except `Colors.transparent`, which is no colour),
//             `CupertinoColors.`, `HSLColor`, `HSVColor`, and a number in
//             `Color(...)`, `Color.from...(...)`, `Color.lerp(...)`,
//             `.withValues(...)`, `.withOpacity(...)` or `.withAlpha(...)`
//   size      a number in EdgeInsets, BorderRadius, Radius, SizedBox or Size,
//             or given to a named size (width:, height:, size:, fontSize: ...)
//   motion    a number in `Duration(...)`, Material's `Durations.` and
//             `k...Duration`, and `ClaroMotion.x.milliseconds`: each ignores
//             the phone's "remove animations" setting, which
//             `ClaroMotion.x.durationFor(context)` follows. Not checked in
//             view_models/, where a duration is a debounce or a countdown.
//   font      a family name written as text, or a `FontWeight.w...` (the
//             tokens give three weights: ClaroText.weight...)
// Only a call's own arguments count: `SizedBox(width: Space.x8, child: ...)`
// is not refused for a number somewhere inside its child.
// Allowed: 0, and any number elsewhere (counts, indexes, comparisons).
// Not caught: a number through a local constant (`const gap = 8.0;`) or a
// function (`EdgeInsets.all(max(8, gap))`), and `Offset`. Review finds those.

import 'dart:io';

const _numberPattern = r'(?<![\w$.])(?:0[xX][0-9a-fA-F_]+|\d[\d_]*(?:\.\d+)?)';
final _number = RegExp(_numberPattern);

/// A number that is a value: not an index (`[1]`) or a comparison (`> 1`).
final _value = RegExp(r'(?<=[(,:?*/+\-]\s*)' + _numberPattern);

bool _notZero(String literal) => num.tryParse(literal.replaceAll('_', '')) != 0;

final _colourName = RegExp(
  r'\b(?:Colors\.(?!transparent\b)\w+|CupertinoColors\.\w+|HS[LV]Color\b)',
);
final _motionName = RegExp(
  r'\b(?:Durations\.\w+|k[A-Z]\w*Duration\b|ClaroMotion\.\w+\.milliseconds\b)',
);
final _weight = RegExp(r'\bFontWeight\.w\d+');
final _call = RegExp(
  r'(?:(\bColor(?:\.\w+)?|\.with(?:Values|Opacity|Alpha))|\b(Duration)|'
  r'\b(EdgeInsets(?:Directional)?(?:\.\w+)?|BorderRadius(?:Directional)?\.\w+|'
  r'Radius\.\w+|SizedBox(?:\.\w+)?|Size(?:\.\w+)?))\s*\(',
);
const _sizeNames =
    'width|height|size|dimension|fontSize|iconSize|elevation|spacing|'
    'runSpacing|strokeWidth|blurRadius|spreadRadius|itemExtent|minWidth|'
    'maxWidth|minHeight|maxHeight|thickness|indent|endIndent|letterSpacing|'
    'radius|left|top|right|bottom';
final _named = RegExp('\\b(?:$_sizeNames):\\s*-?($_numberPattern)');
final _font = RegExp('\\bfontFamily(?:Fallback)?:[^,;)]*?[\'"]');

/// Comments, or a string (triple, raw or plain).
final _noise = RegExp(
  r'//[^\n]*|/\*[\s\S]*?\*/|'
  r"r?'''[\s\S]*?'''|"
  r'r?"""[\s\S]*?"""|'
  r"r'[^'\n]*'|"
  r'r"[^"\n]*"|'
  r"'(?:\\.|[^'\\\n])*'|"
  r'"(?:\\.|[^"\\\n])*"',
);

/// The source without comments and with every string emptied to `''`, on the
/// same lines.
String _codeOnly(String source) => source.replaceAllMapped(_noise, (m) {
  final text = m[0]!;
  final lines = '\n' * '\n'.allMatches(text).length;
  return text.startsWith('/') ? lines : "''$lines";
});

const _opens = '([{';
const _closes = ')]}';

/// The call's own arguments: the text between the `(` that ends at [start]
/// and its `)`, without what is inside a nested call, list or map (a child
/// widget, a callback's call, an index). A grouping `(a ?? 8)` stays.
String _arguments(String code, int start) {
  final own = StringBuffer('(');
  // One entry per open bracket: whether its text is the call's own.
  final shown = [true];
  for (var i = start; i < code.length && shown.isNotEmpty; i += 1) {
    final c = code[i];
    if (_opens.contains(c)) {
      if (shown.last) own.write(c);
      shown.add(shown.last && c == '(' && !_calledAt(code, i));
    } else if (_closes.contains(c)) {
      shown.removeLast();
      if (shown.isEmpty || shown.last) own.write(c);
    } else if (shown.last) {
      own.write(c);
    }
  }
  return own.toString();
}

/// Whether the `(` at [at] starts a call (`f(`, `List<int>(`), not a group.
bool _calledAt(String code, int at) {
  var i = at - 1;
  while (i >= 0 && (code[i] == ' ' || code[i] == '\n')) {
    i -= 1;
  }
  return i >= 0 && RegExp(r'[\w$>]').hasMatch(code[i]);
}

/// The literals in one Dart source, each as `<line> <what>`. [motion] is false
/// for a view model, whose durations are not animations.
List<String> literalProblems(String source, {bool motion = true}) {
  final code = _codeOnly(source);
  final found = <(int, String)>{};
  void add(int at, String what) =>
      found.add(('\n'.allMatches(code.substring(0, at)).length + 1, what));

  for (final m in _colourName.allMatches(code)) {
    add(m.start, 'colour: ${m[0]}');
  }
  for (final m in _weight.allMatches(code)) {
    add(m.start, 'font: ${m[0]} (use ClaroText.weight...)');
  }
  if (motion) {
    for (final m in _motionName.allMatches(code)) {
      add(m.start, 'motion: ${m[0]} (use ClaroMotion.x.durationFor(context))');
    }
  }
  for (final m in _call.allMatches(code)) {
    if (m[2] != null && !motion) continue;
    final arguments = _arguments(code, m.end);
    final numbers = (m[1] == null ? _value : _number).allMatches(arguments);
    if (!numbers.any((n) => _notZero(n[0]!))) continue;
    final kind = m[1] != null
        ? 'colour'
        : m[2] != null
        ? 'motion'
        : 'size';
    add(m.start, '$kind: ${m[1] ?? m[2] ?? m[3]}(...) with a number');
  }
  for (final m in _named.allMatches(code)) {
    if (_notZero(m[1]!)) add(m.start, 'size: ${m[0]}');
  }
  for (final m in _font.allMatches(code)) {
    add(m.start, 'font: a family written as text');
  }
  final sorted = found.toList()..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (line, what) in sorted) '$line $what'];
}

/// Every literal in [root]/lib/ui outside the theme and the generated words,
/// as `<file>:<line> <what>`.
List<String> findLiterals(Directory root) {
  final ui = Directory('${root.path}/lib/ui');
  if (!ui.existsSync()) return [];
  final problems = <String>[];
  for (final file in ui.listSync(recursive: true).whereType<File>()) {
    final full = file.path.replaceAll(r'\', '/');
    final path = full.substring(full.lastIndexOf('lib/ui/'));
    if (!path.endsWith('.dart') ||
        path.startsWith('lib/ui/core/theme/') ||
        path.startsWith('lib/ui/core/l10n/generated/')) {
      continue;
    }
    final motion = !path.contains('/view_models/');
    problems.addAll(
      literalProblems(
        file.readAsStringSync(),
        motion: motion,
      ).map((p) => '$path:$p'),
    );
  }
  return problems..sort();
}
