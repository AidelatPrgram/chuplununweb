import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

String formatPrice(num value) {
  return NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  ).format(value);
}
