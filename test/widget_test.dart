import 'package:cantec_flutter/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('e-mail', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('aluna@fatec.sp.gov.br'), isNull);
    });

    test('senha', () {
      expect(Validators.senha('123'), isNotNull);
      expect(Validators.senha('123456'), isNull);
    });

    test('preço aceita vírgula', () {
      expect(Validators.preco('5,50'), isNull);
      expect(Validators.converterPreco('5,50'), 5.5);
      expect(Validators.preco('abc'), isNotNull);
    });

    test('estoque', () {
      expect(Validators.estoque('-1'), isNotNull);
      expect(Validators.estoque('10'), isNull);
    });
  });
}
