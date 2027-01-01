import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';

void main() {
  group('Global touch target defaults', () {
    for (final entry in <String, ThemeData>{
      'light': AppTheme.lightTheme,
      'dark': AppTheme.darkTheme,
    }.entries) {
      test('${entry.key} theme keeps text and icon buttons at 48dp', () {
        final textButtonSize =
            entry.value.textButtonTheme.style!.minimumSize!.resolve({});
        final iconButtonSize =
            entry.value.iconButtonTheme.style!.minimumSize!.resolve({});

        expect(textButtonSize, const Size(48, 48));
        expect(iconButtonSize, const Size(48, 48));
      });
    }
  });
}
