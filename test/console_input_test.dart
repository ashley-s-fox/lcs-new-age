import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart' as engine;
import 'package:pixel_snap/material.dart';

KeyDownEvent key(String character) => KeyDownEvent(
  logicalKey: LogicalKeyboardKey.keyA,
  physicalKey: PhysicalKeyboardKey.keyA,
  character: character,
  timeStamp: Duration.zero,
);

void main() {
  test('a buffered raw event is consumed only once', () async {
    final console = Console();
    final event = key('a');
    console.keyEvent(event);
    expect(await console.getKeyEvent(), same(event));
    expect(console.checkkey(), isEmpty);
  });

  test(
    'keys arriving together wake the reader once and stay in order',
    () async {
      final console = Console();
      final first = console.getkey();
      console.keyEvent(key('a'));
      console.keyEvent(key('b'));
      console.keyEvent(key('c'));
      expect(await first, 'a');
      expect((await console.getKeyEvent()).character, 'b');
      expect(console.checkkey(), 'c');
      expect(console.checkkey(), isEmpty);
    },
  );

  test(
    'two pending reads receive different keys and ignore empty events',
    () async {
      final console = Console();
      final first = console.getKeyEvent();
      final second = console.getkey();
      console.keyEvent(key(''));
      console.keyEvent(key('a'));
      console.keyEvent(key('b'));
      expect((await first).character, 'a');
      expect(await second, 'b');
      expect(console.checkkey(), isEmpty);
    },
  );

  test('held key repeats do not accumulate behind buffered input', () {
    final console = Console();
    const repeat = KeyRepeatEvent(
      logicalKey: LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
      character: 'a',
      timeStamp: Duration.zero,
    );
    console.keyEvent(repeat);
    console.keyEvent(repeat);
    console.keyEvent(key('b'));
    expect(console.checkkey(), 'a');
    expect(console.checkkey(), 'b');
    expect(console.checkkey(), isEmpty);
  });

  testWidgets('a mobile text edit delivers every character exactly once', (
    tester,
  ) async {
    final old = engine.console;
    addTearDown(() => engine.console = old);
    final console = engine.console = Console();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ConsoleWidget(console))),
    );
    await tester.showKeyboard(find.byType(TextField));
    expect(console.checkkey(), isEmpty);
    final first = console.getkey();
    tester.testTextInput.enterText(' abc');
    await tester.pump();
    expect(await first, 'a');
    expect(console.checkkey(), 'b');
    expect(console.checkkey(), 'c');
    expect(console.checkkey(), isEmpty);
    tester.testTextInput.enterText('');
    await tester.pump();
    expect(console.checkkey(), 'Backspace');
    expect(console.checkkey(), isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
