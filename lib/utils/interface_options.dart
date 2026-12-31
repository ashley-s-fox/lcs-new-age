import 'package:collection/collection.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/utils/game_options.dart';

String get interfacePgUp => gameOptions.interfacePgUp;
String get interfacePgDown => _pageKeys.next;

({String previous, String next}) get _pageKeys => switch (interfacePgUp) {
      '[' => (previous: '[', next: ']'),
      ';' || ',' => (previous: interfacePgUp, next: '.'),
      _ => (previous: 'PGUP', next: 'PGDN'),
    };

String aOrAn(String word) {
  switch (word[0].toLowerCase()) {
    case 'a':
    case 'e':
    case 'i':
    case 'o':
    case 'u':
      return "an";
    default:
      return "a";
  }
}

bool isPageUp(int c) {
  return c == "[".codePoint || c == ";".codePoint || c == ",".codePoint;
}

bool isPageDown(int c) {
  return c == "]".codePoint || c == ".".codePoint;
}

String get previousPageStr => "${_pageKeys.previous} - Previous";
String get nextPageStr => "${_pageKeys.next} - Next";

String get pageStr {
  final keys = _pageKeys;
  final separator = keys.previous.length > 1 ? '/' : '';
  return "${keys.previous}$separator${keys.next} - View other Liberal pages";
}

String pageStrWithCurrentAndMax(int current, int max) =>
    "$pageStr ($current/$max)";

void addPageButtons(
    {int? y, int? x, int? current, int? max, bool short = false}) {
  move(y ?? console.y, x ?? console.x);
  final keys = _pageKeys;
  addInlineOptionText(keys.previous,
      "${keys.previous} - ${short ? 'Prev' : 'Previous Page'}");
  console.x += 2;
  addInlineOptionText(keys.next, "${keys.next} - ${short ? 'Next' : 'Next Page'}");
  if (current != null && max != null) {
    console.x += 1;
    addstr("($current/$max)");
  }
}

void addBackButton({int? y, int? x, String? text}) {
  y ??= console.y;
  x ??= console.x;
  move(y, x);
  addInlineOptionText("Enter", text ?? "Enter - Back");
}

String pageStrWithCurrentAndMaxX(int current, int max) {
  return pageStrWithCurrentAndMax(current, max)
      .split(" ")
      .mapIndexed((i, s) => i == 0 ? "&B$s&x" : s)
      .join(" ");
}

bool isBackKey(int c) =>
    c == Key.x || c == Key.enter || c == Key.escape || c == Key.space;
