import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p021/theme/app_theme.dart';

void main() {
  test('App theme is dark', () {
    expect(AppTheme.darkTheme.brightness, Brightness.dark);
  });
}
