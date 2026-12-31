import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  Future<int?> choose(List<String> keys, {int lines = 2}) async {
    final old = console;
    addTearDown(() => console = old);
    console = _Input(keys);
    int? selected;
    await pagedInterface(
      pageSize: 12,
      linesPerOption: lines,
      count: 7 * lines,
      lineBuilder: (y, key, index) {},
      onChoice: (index) async {
        selected = index;
        return true;
      },
    );
    return selected;
  }

  test('two-line shop options only accept the six visible shortcuts', () async {
    expect(await choose(['g', 'f']), 5);
    expect(await choose(['g', ']', 'a']), 6);
  });

  test('on a partial page only the displayed option is selectable', () async {
    expect(await choose([']', 'b', 'Enter']), isNull);
    expect(await choose([']', 'b', '[', 'a']), 0);
  });

  test('one-line menus keep all their shortcuts', () async {
    expect(await choose(['g'], lines: 1), 6);
  });
}
