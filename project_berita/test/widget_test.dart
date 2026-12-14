import 'package:flutter_test/flutter_test.dart';
import 'package:project_berita/ui.dart';
import 'package:flutter/material.dart';

void main() {
  test('NewsHub mendukung Light dan Dark Mode', () {
    expect(newsTheme.brightness, Brightness.light);
    expect(newsDarkTheme.brightness, Brightness.dark);
  });
}