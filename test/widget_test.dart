import 'package:flutter_test/flutter_test.dart';
import 'package:poilissime/core/utils/formatters.dart';

void main() {
  test('parse amount accepts spaces and comma decimals', () {
    expect(AppFormatters.parseAmount('1 250,50 FBU'), 1250.5);
  });
}
