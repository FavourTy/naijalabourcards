import 'dart:io';

void main(List<String> arguments) {
  if (arguments.length > 1 || arguments.any((a) => a != '--check')) {
    stderr.writeln('Usage: dart tool/update_exports.dart [--check]');
    exitCode = 64;
    return;
  }
  final checkOnly = arguments.contains('--check');
  final changed = updateExports(Directory.current, checkOnly: checkOnly);
  if (checkOnly && changed.isNotEmpty) {
    stderr.writeln('Stale export barrels:\n${changed.join('\n')}');
    exitCode = 1;
    return;
  }
  stdout.writeln(checkOnly ? 'Public exports are up to date.' : 'Updated ${changed.length} export barrels.');
}

List<String> updateExports(Directory root, {bool checkOnly = false}) {
  final changed = <String>[];
  for (final dir in _barrelDirectories(root)) {
    final name = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final target = File('${dir.path}/$name.dart');
    final contents = _barrelContents(dir, target);
    if (target.existsSync() && target.readAsStringSync() == contents) continue;
    changed.add(target.path.substring(root.path.length + 1));
    if (!checkOnly) target.writeAsStringSync(contents);
  }
  return changed;
}

Iterable<Directory> _barrelDirectories(Directory root) sync* {
  final features = Directory('${root.path}/lib/src/feature');
  if (features.existsSync()) {
    final dirs = features.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    yield* dirs;
  }
  for (final path in ['lib/src/config', 'lib/src/util', 'lib/src/component']) {
    final dir = Directory('${root.path}/$path');
    if (dir.existsSync()) yield dir;
  }
}

String _barrelContents(Directory dir, File target) {
  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && f.path != target.path)
      .map((f) => f.path.substring(dir.path.length + 1).replaceAll(r'\', '/'))
      .toList()
    ..sort();
  final buffer = StringBuffer();
  for (final f in files) {
    buffer.writeln("export '$f';");
  }
  return buffer.toString();
}
