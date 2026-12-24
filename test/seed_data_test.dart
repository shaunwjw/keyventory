import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/seed_data.dart';

void main() {
  test('seed data only uses real fields, listed options and declared kits', () {
    // when this fails the printed list says exactly which part and field is wrong
    expect(checkSeedData(), isEmpty);
  });
}