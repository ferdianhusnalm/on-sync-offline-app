class DateTimeUtils {
  static DateTime parseUtc(String iso) => DateTime.parse(iso).toUtc();
  static String toIsoUtc(DateTime dt) => dt.toUtc().toIso8601String();
}
