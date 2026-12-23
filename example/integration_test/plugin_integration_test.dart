import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:dbas_filesystem/dbas_filesystem.dart';

/// Runs on a real device or desktop, where the storage root comes from
/// `path_provider` instead of the test-only directory the unit tests use.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const dir = 'plugin_integration_test';
  late DbasFileSystem fs;

  setUp(() async {
    fs = await DbasFileSystem.getInstance();
    if (await fs.directoryExists(await fs.getAppFilePath(dir))) {
      await fs.deleteDirectory(await fs.getAppFilePath(dir), recursive: true);
    }
    await fs.createDirectory(await fs.getAppFilePath(dir));
  });

  tearDown(() async {
    await fs.deleteDirectory(await fs.getAppFilePath(dir), recursive: true);
  });

  testWidgets('writes, appends and reads a file back', (tester) async {
    const file = '$dir/data.bin';
    await fs.writeFile(file, Uint8List.fromList([1, 2, 3]));
    await fs.appendFile(file, Uint8List.fromList([4, 5]));

    expect(await fs.readFile(file), [1, 2, 3, 4, 5]);
    expect(await fs.getFileSize(file), 5);
    expect(
      DateTime.now().difference(await fs.getLastModified(file)).abs(),
      lessThan(const Duration(minutes: 5)),
    );
  });

  testWidgets('streams a file larger than one chunk', (tester) async {
    const file = '$dir/stream.bin';
    final chunk = Uint8List.fromList(List.generate(50000, (i) => i % 251));
    await fs.writeFileStream(file, Stream.fromIterable([chunk, chunk, chunk]));

    final read = BytesBuilder();
    await fs.readFileStream(file).forEach(read.add);
    expect(read.toBytes(), [...chunk, ...chunk, ...chunk]);
  });

  testWidgets('copies, moves, lists and deletes', (tester) async {
    await fs.writeFile('$dir/a.txt', Uint8List.fromList([7]));
    await fs.copyFile('$dir/a.txt', '$dir/b.txt');
    await fs.moveFile('$dir/b.txt', '$dir/c.txt');

    expect(await fs.fileExists('$dir/b.txt'), isFalse);
    expect(await fs.readFile('$dir/c.txt'), [7]);
    expect(
      await fs.listDirectory(await fs.getAppFilePath(dir)),
      hasLength(2),
    );

    await fs.deleteFile('$dir/a.txt');
    expect(await fs.fileExists('$dir/a.txt'), isFalse);
  });
}
