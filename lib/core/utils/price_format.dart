import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Money formatting helpers matching the web app exactly.
/// `≥1e9 → ₦X.XB`, `≥1e6 → ₦X.XM`, `≥1e3 → ₦Xk`, else grouped naira.
class PriceFormat {
  PriceFormat._();

  static const String naira = '₦';

  /// Compact price used on cards and detail screens (no suffix).
  static String compact(num price) {
    if (price >= 1e9) {
      return '$naira${_trim(price / 1e9)}B';
    } else if (price >= 1e6) {
      return '$naira${_trim(price / 1e6)}M';
    } else if (price >= 1e3) {
      return '$naira${_trim(price / 1e3)}k';
    }
    return '$naira${NumberFormat.decimalPattern().format(price)}';
  }

  /// Compact price + listing-type suffix (/yr, /night).
  static String withSuffix(num price, ListingType type) {
    return '${compact(price)}${type.priceSuffix}';
  }

  /// Full grouped amount, e.g. ₦2,500,000.
  static String grouped(num price) {
    return '$naira${NumberFormat.decimalPattern().format(price)}';
  }

  /// Drops a trailing ".0" so 2.0 → "2" but 2.5 stays "2.5".
  static String _trim(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}
