class ArabicNumberToWords {
  static const List<String> ones = [
    '', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة',
    'ستة', 'سبعة', 'ثمانية', 'تسعة', 'عشرة',
    'أحد عشر', 'اثنا عشر', 'ثلاثة عشر', 'أربعة عشر', 'خمسة عشر',
    'ستة عشر', 'سبعة عشر', 'ثمانية عشر', 'تسعة عشر',
  ];

  static const List<String> tens = [
    '', '', 'عشرون', 'ثلاثون', 'أربعون', 'خمسون',
    'ستون', 'سبعون', 'ثمانون', 'تسعون',
  ];

  static const List<String> hundreds = [
    '', 'مئة', 'مئتان', 'ثلاثمئة', 'أربعمئة', 'خمسمئة',
    'ستمئة', 'سبعمئة', 'ثمانمئة', 'تسعمئة',
  ];

  static String convert(double amount, {String currency = 'ريال'}) {
    if (amount == 0) return 'صفر $currency فقط لا غير';

    final intPart = amount.truncate();
    final decPart = ((amount - intPart) * 100).round();

    String result = _convertInteger(intPart);
    if (result.isNotEmpty) result += ' $currency';

    if (decPart > 0) {
      final fillsText = _convertInteger(decPart);
      if (result.isNotEmpty) {
        result += ' و$fillsText فلس';
      } else {
        result = '$fillsText فلس';
      }
    }

    return '$result فقط لا غير';
  }

  static String _convertInteger(int n) {
    if (n == 0) return '';
    if (n < 0) return 'سالب ${_convertInteger(-n)}';

    if (n < 20) return ones[n];
    if (n < 100) {
      final ten = tens[n ~/ 10];
      final one = ones[n % 10];
      return one.isEmpty ? ten : '$one و$ten';
    }
    if (n < 1000) {
      final hundred = hundreds[n ~/ 100];
      final rest = _convertInteger(n % 100);
      return rest.isEmpty ? hundred : '$hundred و$rest';
    }
    if (n < 1000000) {
      final thousands = n ~/ 1000;
      final rest = n % 1000;
      String thousandStr;
      if (thousands == 1) {
        thousandStr = 'ألف';
      } else if (thousands == 2) {
        thousandStr = 'ألفان';
      } else if (thousands < 11) {
        thousandStr = '${ones[thousands]} آلاف';
      } else {
        thousandStr = '${_convertInteger(thousands)} ألف';
      }
      final restStr = _convertInteger(rest);
      return restStr.isEmpty ? thousandStr : '$thousandStr و$restStr';
    }
    if (n < 1000000000) {
      final millions = n ~/ 1000000;
      final rest = n % 1000000;
      String millionStr;
      if (millions == 1) {
        millionStr = 'مليون';
      } else if (millions == 2) {
        millionStr = 'مليونان';
      } else {
        millionStr = '${_convertInteger(millions)} مليون';
      }
      final restStr = _convertInteger(rest);
      return restStr.isEmpty ? millionStr : '$millionStr و$restStr';
    }

    return n.toString();
  }
}
