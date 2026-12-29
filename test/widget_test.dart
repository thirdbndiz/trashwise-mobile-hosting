import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashwise_mobile/main.dart';

void main() {
  test('TrashWise root widget can be created', () {
    expect(const TrashWiseApp(), isA<StatelessWidget>());
  });
}
