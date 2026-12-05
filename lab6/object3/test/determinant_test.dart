import 'package:flutter_test/flutter_test.dart';
import 'package:object3/main.dart';

void main() {
  final parser = MatrixParser();
  final calculator = DeterminantCalculator();

  test('Matrix 1x1', () {
    final matrix = parser.parse('7');
    expect(calculator.calculate(matrix), BigInt.from(7));
  });

  test('Matrix 2x2', () {
    final matrix = parser.parse('1 2\n3 4');
    expect(calculator.calculate(matrix), BigInt.from(-2));
  });

  test('Matrix 3x3', () {
    final matrix = parser.parse('0 2 8\n9 -1 -5\n4 8 -4');
    expect(calculator.calculate(matrix), BigInt.from(640));
  });

  test('Singular matrix', () {
    final matrix = parser.parse('1 2\n2 4');
    expect(calculator.calculate(matrix), BigInt.zero);
  });

  test('Row swapping', () {
    final matrix = parser.parse('0 1\n1 0');
    expect(calculator.calculate(matrix), BigInt.from(-1));
  });

  test('Identity matrix', () {
    final matrix = parser.parse('1 0 0\n0 1 0\n0 0 1');
    expect(calculator.calculate(matrix), BigInt.one);
  });

  test('Invalid matrix', () {
    expect(() => parser.parse('1 2 3\n4 5 6'), throwsFormatException);
  });
}
