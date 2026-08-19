import 'package:intl/intl.dart';

class DITDateUtils {
  DITDateUtils._();

  static String formatTipDateTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Today';
    }

    try {
      final timestamp = int.parse(value);
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    } catch (e) {
      return value;
    }
  }
}
