/// Small helpers for cleaning up text that comes back from the news API.
class TextUtils {
  TextUtils._();

  static final RegExp _tags = RegExp(r'<[^>]*>');
  static final RegExp _spaces = RegExp(r'\s+');

  static const Map<String, String> _entities = {
    '&amp;': '&',
    '&quot;': '"',
    '&#39;': "'",
    '&#x27;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&ndash;': '–',
    '&mdash;': '—',
    '&hellip;': '…',
    '&lsquo;': '‘',
    '&rsquo;': '’',
    '&ldquo;': '“',
    '&rdquo;': '”',
  };

  /// Removes HTML tags and decodes the common entities, so that trail text
  /// such as `A <strong>deal</strong> &amp; more` reads `A deal & more`.
  static String stripHtml(String? input) {
    if (input == null || input.isEmpty) return '';
    var text = input.replaceAll(_tags, ' ');
    _entities.forEach((entity, value) {
      text = text.replaceAll(entity, value);
    });
    return text.replaceAll(_spaces, ' ').trim();
  }

  /// Turns an API section id such as `uk-news` into `Uk news`.
  static String humanize(String id) {
    final cleaned = id.replaceAll(RegExp(r'[-_]+'), ' ').trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}
