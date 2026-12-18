import 'package:intl/intl.dart';

// ignore: avoid_classes_with_only_static_members
class AppDateFormatter {
  static String format(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';

    try {
      // Try parsing automatically (handles most ISO formats)
      final dateTime = DateTime.parse(dateString);

      // Format to: 23 Mar 2026
      return DateFormat('dd MMM yyyy').format(dateTime);
    } catch (e) {
      return '';
    }
  }
}
