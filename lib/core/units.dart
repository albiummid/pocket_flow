/// A weight stored as whole milligrams. Display units (gram, vori, ana, rati)
/// are conversions only; the stored value never becomes a double.
///
/// Bangladesh convention (verify against BAJUS before release):
///   1 vori = 16 ana = 11.664 g, 1 ana = 6 rati = 0.729 g, 1 rati = 0.1215 g.
/// A rati is 121.5 mg, so rati input is rounded to the nearest milligram.
final class Weight implements Comparable<Weight> {
  const Weight.milligrams(this.mg);

  const Weight.zero() : mg = 0;

  /// Parses grams such as `11.664` or `2.5`. At most 3 decimals (milligram).
  factory Weight.parseGrams(String text) {
    final m = RegExp(r'^(\d+)(?:\.(\d{1,3}))?$').firstMatch(text.trim());
    if (m == null) throw FormatException('Not a weight in grams', text);
    final frac = (m.group(2) ?? '').padRight(3, '0');
    return Weight.milligrams(int.parse(m.group(1)! + frac));
  }

  /// Builds a weight from vori / ana / rati parts. Each rati is rounded to
  /// the nearest milligram (121.5 mg -> 122 mg).
  factory Weight.fromVori({
    int vori = 0,
    int ana = 0,
    int rati = 0,
    int mg = 0,
  }) {
    final ratiMg = (rati * 243 + 1) ~/ 2;
    return Weight.milligrams(vori * mgPerVori + ana * mgPerAna + ratiMg + mg);
  }

  static const mgPerVori = 11664;
  static const mgPerAna = 729;

  final int mg;

  Weight operator +(Weight other) => Weight.milligrams(mg + other.mg);
  Weight operator -(Weight other) => Weight.milligrams(mg - other.mg);

  /// Grams as text with [decimals] digits (0 to 3), e.g. `11.664`.
  String grams({int decimals = 3}) {
    assert(decimals >= 0 && decimals <= 3);
    final neg = mg < 0;
    final abs = mg.abs();
    final whole = abs ~/ 1000;
    final frac = (abs % 1000).toString().padLeft(3, '0').substring(0, decimals);
    final body = decimals == 0 ? '$whole' : '$whole.$frac';
    return neg ? '-$body' : body;
  }

  /// Splits into vori, ana and rati. [VoriParts.leftoverMg] is what remains
  /// below one whole rati. Converting back differs from the original by at
  /// most 1 mg, which is below what a jewellery scale reads.
  VoriParts toVori() {
    var rem = mg.abs();
    final vori = rem ~/ mgPerVori;
    rem %= mgPerVori;
    final ana = rem ~/ mgPerAna;
    rem %= mgPerAna;
    final halfMg = rem * 2; // work in half-milligrams so a rati (243) is whole
    final rati = halfMg ~/ 243;
    final leftoverMg = (halfMg - rati * 243) ~/ 2;
    return VoriParts(vori: vori, ana: ana, rati: rati, leftoverMg: leftoverMg);
  }

  @override
  int compareTo(Weight other) => mg.compareTo(other.mg);

  @override
  bool operator ==(Object other) => other is Weight && other.mg == mg;

  @override
  int get hashCode => mg.hashCode;

  @override
  String toString() => '${grams()} g';
}

final class VoriParts {
  const VoriParts({
    required this.vori,
    required this.ana,
    required this.rati,
    required this.leftoverMg,
  });

  final int vori;
  final int ana;
  final int rati;
  final int leftoverMg;

  /// `4 vori 6 ana 2 rati`, skipping zero parts. [bangla] uses ভরি, আনা, রতি
  /// and Bangla digits.
  String format({bool bangla = false}) {
    final parts = <String>[];
    void add(int n, String en, String bn) {
      if (n == 0) return;
      parts.add(bangla ? '${_bn('$n')} $bn' : '$n $en');
    }

    add(vori, 'vori', 'ভরি');
    add(ana, 'ana', 'আনা');
    add(rati, 'rati', 'রতি');
    if (parts.isEmpty) return bangla ? '০ রতি' : '0 rati';
    return parts.join(' ');
  }

  static String _bn(String s) => s.replaceAllMapped(
    RegExp(r'\d'),
    (m) => String.fromCharCode(0x09E6 + int.parse(m[0]!)),
  );
}
