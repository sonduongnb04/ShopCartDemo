import 'dart:io';

// find_safe_isar_names.dart
void main() {
  const maxSafeInt = 9007199254740991; // 2^53 - 1
  final buffer = StringBuffer();

  // FNV-1a 64-bit băm tương tự dart isar_generator
  int hash(String string) {
    var hash = 0xcbf29ce484222325;
    for (var i = 0; i < string.length; i++) {
      hash ^= string.codeUnitAt(i);
      hash *= 0x100000001b3;
    }
    return hash;
  }

  void searchAndPrintFirstSafe(String prefix) {
    for (int i = 0; i < 500000; i++) {
      String name = "${prefix}_$i";
      if (hash(name).abs() <= maxSafeInt) {
        buffer.writeln(
          "Found safe for $prefix: '$name' => Hash: ${hash(name)}",
        );
        break;
      }
    }
  }

  searchAndPrintFirstSafe("CartItem");
  searchAndPrintFirstSafe("Product");
  searchAndPrintFirstSafe("productId");

  File('safe_hashes.txt').writeAsStringSync(buffer.toString());
}
