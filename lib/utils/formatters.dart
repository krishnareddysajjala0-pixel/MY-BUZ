import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _indianCurrency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _indianCurrencyNoDec = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _indianNumber = NumberFormat.decimalPattern('en_IN');

  static String currency(double amount, {bool decimals = true}) {
    if (amount.isNaN || amount.isInfinite) return '₹0.00';
    if (!decimals) return _indianCurrencyNoDec.format(amount);
    return _indianCurrency.format(amount);
  }

  static String compactCurrency(double amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 10000000) {
      return '$sign₹${(abs / 10000000).toStringAsFixed(2)}Cr';
    }
    if (abs >= 100000) {
      return '$sign₹${(abs / 100000).toStringAsFixed(2)}L';
    }
    if (abs >= 1000) {
      return '$sign₹${(abs / 1000).toStringAsFixed(1)}K';
    }
    return '$sign₹${abs.toStringAsFixed(0)}';
  }

  static String number(double value, {int decimals = 2}) {
    if (value == value.roundToDouble()) {
      return _indianNumber.format(value.toInt());
    }
    return value.toStringAsFixed(decimals);
  }

  static String qty(double value, String unit) {
    final formatted = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }

  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  static String shortDate(DateTime d) => DateFormat('dd/MM/yy').format(d);
  static String dateTime(DateTime d) => DateFormat('dd MMM yy, hh:mm a').format(d);
  static String monthYear(DateTime d) => DateFormat('MMM yyyy').format(d);

  static const Map<String, String> indianStates = {
    '01': 'Jammu & Kashmir',
    '02': 'Himachal Pradesh',
    '03': 'Punjab',
    '04': 'Chandigarh',
    '05': 'Uttarakhand',
    '06': 'Haryana',
    '07': 'Delhi',
    '08': 'Rajasthan',
    '09': 'Uttar Pradesh',
    '10': 'Bihar',
    '11': 'Sikkim',
    '12': 'Arunachal Pradesh',
    '13': 'Nagaland',
    '14': 'Manipur',
    '15': 'Mizoram',
    '16': 'Tripura',
    '17': 'Meghalaya',
    '18': 'Assam',
    '19': 'West Bengal',
    '20': 'Jharkhand',
    '21': 'Odisha',
    '22': 'Chhattisgarh',
    '23': 'Madhya Pradesh',
    '24': 'Gujarat',
    '26': 'Dadra & Nagar Haveli and Daman & Diu',
    '27': 'Maharashtra',
    '28': 'Andhra Pradesh (Old)',
    '29': 'Karnataka',
    '30': 'Goa',
    '31': 'Lakshadweep',
    '32': 'Kerala',
    '33': 'Tamil Nadu',
    '34': 'Puducherry',
    '35': 'Andaman & Nicobar Islands',
    '36': 'Telangana',
    '37': 'Andhra Pradesh',
    '38': 'Ladakh',
  };

  static String stateCodeForName(String name) {
    for (final entry in indianStates.entries) {
      if (entry.value.toLowerCase() == name.trim().toLowerCase()) {
        return entry.key;
      }
    }
    return '27';
  }

  static String? stateFromGstin(String gstin) {
    final clean = gstin.trim().toUpperCase();
    if (clean.length < 2) return null;
    final code = clean.substring(0, 2);
    return indianStates[code];
  }

  static bool isValidGstin(String gstin) {
    final clean = gstin.trim().toUpperCase();
    if (clean.isEmpty) return true;
    final reg = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');
    return reg.hasMatch(clean);
  }

  static String amountInWords(double amount) {
    if (amount <= 0) return 'Zero Rupees Only';
    final rupees = amount.floor();
    final paise = ((amount - rupees) * 100).round();

    String convertBelowThousand(int n) {
      const ones = [
        '',
        'One',
        'Two',
        'Three',
        'Four',
        'Five',
        'Six',
        'Seven',
        'Eight',
        'Nine',
        'Ten',
        'Eleven',
        'Twelve',
        'Thirteen',
        'Fourteen',
        'Fifteen',
        'Sixteen',
        'Seventeen',
        'Eighteen',
        'Nineteen',
      ];
      const tens = [
        '',
        '',
        'Twenty',
        'Thirty',
        'Forty',
        'Fifty',
        'Sixty',
        'Seventy',
        'Eighty',
        'Ninety',
      ];
      final sb = StringBuffer();
      if (n >= 100) {
        sb.write('${ones[n ~/ 100]} Hundred');
        n %= 100;
        if (n > 0) sb.write(' ');
      }
      if (n >= 20) {
        sb.write(tens[n ~/ 10]);
        n %= 10;
        if (n > 0) sb.write(' ${ones[n]}');
      } else if (n > 0) {
        sb.write(ones[n]);
      }
      return sb.toString();
    }

    String convertIndian(int n) {
      if (n == 0) return 'Zero';
      final parts = <String>[];
      final crore = n ~/ 10000000;
      n %= 10000000;
      final lakh = n ~/ 100000;
      n %= 100000;
      final thousand = n ~/ 1000;
      n %= 1000;
      if (crore > 0) parts.add('${convertIndian(crore)} Crore');
      if (lakh > 0) parts.add('${convertBelowThousand(lakh)} Lakh');
      if (thousand > 0) parts.add('${convertBelowThousand(thousand)} Thousand');
      if (n > 0) parts.add(convertBelowThousand(n));
      return parts.join(' ');
    }

    final rText = '${convertIndian(rupees)} Rupees';
    if (paise > 0) {
      return '$rText and ${convertBelowThousand(paise)} Paise Only';
    }
    return '$rText Only';
  }

  static String csvEscape(String raw) {
    if (raw.contains(',') || raw.contains('"') || raw.contains('\n')) {
      return '"${raw.replaceAll('"', '""')}"';
    }
    return raw;
  }
}
