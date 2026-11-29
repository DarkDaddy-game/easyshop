String formatPrice(num value) {
  final digits = value.toInt().toString();
  final result = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    result.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      result.write('.');
    }
  }

  return '${result.toString()} đ';
}

String formatCompactCurrency(num value) {
  if (value >= 1000000) {
    final millions = value / 1000000;
    return '${millions.toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    final thousands = value / 1000;
    return '${thousands.toStringAsFixed(0)}K';
  }
  return '${value.toInt()}';
}
