import 'package:flutter_test/flutter_test.dart';
import 'package:toilet_report_frontend/core/utils/validators.dart';

void main() {
  group('Validators Unit Tests', () {
    test('Required validator returns error on empty string', () {
      final res = Validators.required('');
      expect(res, 'Kolom ini wajib diisi');
    });

    test('Required validator returns null on non-empty string', () {
      final res = Validators.required('abc');
      expect(res, isNull);
    });

    test('Email validator catches invalid formats', () {
      expect(Validators.email(''), 'Email wajib diisi');
      expect(Validators.email('test'), 'Format email tidak valid');
      expect(Validators.email('test@domain'), 'Format email tidak valid');
      expect(Validators.email('test@domain.com'), isNull);
    });

    test('Password validator requires 8 characters minimum', () {
      expect(Validators.password(''), 'Password wajib diisi');
      expect(Validators.password('1234567'), 'Password minimal harus 8 karakter');
      expect(Validators.password('12345678'), isNull);
    });

    test('nimNip validator validates alphanumeric minimum 5 chars', () {
      expect(Validators.nimNip(''), 'NIM/NIP wajib diisi');
      expect(Validators.nimNip('123'), 'NIM/NIP minimal harus 5 karakter');
      expect(Validators.nimNip('123#56'), 'NIM/NIP hanya boleh berisi huruf dan angka');
      expect(Validators.nimNip('C050424049'), isNull);
    });
  });
}
