import 'package:aarongonzales01/firebase_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local development can run without a Firebase project', () {
    expect(firebaseOptionsFromEnvironment(), isNull);
  });
}
