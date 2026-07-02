class Validators {
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? "Kolom ini"} wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 8) {
      return 'Password minimal harus 8 karakter';
    }
    return null;
  }

  static String? nimNip(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'NIM/NIP wajib diisi';
    }
    final cleanValue = value.trim();
    if (cleanValue.length < 5) {
      return 'NIM/NIP minimal harus 5 karakter';
    }
    // Check if alphanumeric
    final regex = RegExp(r'^[a-zA-Z0-9]+$');
    if (!regex.hasMatch(cleanValue)) {
      return 'NIM/NIP hanya boleh berisi huruf dan angka';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Phone is optional in PRD
    }
    final cleanValue = value.trim();
    final phoneRegex = RegExp(r'^[0-9]+$');
    if (!phoneRegex.hasMatch(cleanValue)) {
      return 'Nomor telepon hanya boleh berisi angka';
    }
    if (cleanValue.length < 9 || cleanValue.length > 15) {
      return 'Nomor telepon tidak valid (9-15 digit)';
    }
    return null;
  }
}
