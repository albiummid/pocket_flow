/// The digits typed on the keypad. Pure state: at most two decimals and no
/// leading zeros, the same rules as the design's keypad.
final class AmountEntry {
  const AmountEntry([this.text = '']);

  final String text;

  bool get isEmpty => text.isEmpty || double.tryParse(text) == 0;

  AmountEntry press(String key) {
    switch (key) {
      case '⌫':
        return AmountEntry(
          text.isEmpty ? text : text.substring(0, text.length - 1),
        );
      case '.':
        if (text.contains('.')) return this;
        return AmountEntry('${text.isEmpty ? '0' : text}.');
      default:
        if (!RegExp(r'^\d$').hasMatch(key)) return this;
        if (text.contains('.') && text.split('.')[1].length >= 2) return this;
        return AmountEntry('${text == '0' ? '' : text}$key');
    }
  }

  /// A plain decimal for `Money.parse`, or null when nothing useful is typed.
  String? get plain {
    if (isEmpty) return null;
    return text.endsWith('.') ? text.substring(0, text.length - 1) : text;
  }
}
