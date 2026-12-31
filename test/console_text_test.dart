import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/utils/colors.dart';

void main() {
  test(
    'a uniform foreground takes one span across all rows and backgrounds',
    () {
      final console = Console();
      console.buffer[0][1].background = red;
      console.buffer.last.last.glyph = 'x';
      final span = consoleTextSpan(console);
      expect(span.children, hasLength(1));
      final rows = span.toPlainText().split('\n');
      expect(rows, hasLength(console.height));
      expect(rows.map((line) => line.length), everyElement(console.width));
      expect(rows.last, endsWith('x'));
    },
  );

  test('color changes split runs without moving block or control cells', () {
    final console = Console();
    console.buffer[0][0].glyph = 'a';
    console.buffer[0][1]
      ..foreground = red
      ..glyph = 'b';
    console.buffer[0][2].glyph = '░';
    console.buffer[0][3].glyph = '\t';
    console.buffer[0][4].glyph = 'c';
    final span = consoleTextSpan(console);
    expect(span.children, hasLength(3));
    expect(span.children![1].style!.color, red);
    expect(span.toPlainText(), startsWith('ab  c'));
  });
}
