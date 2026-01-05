import 'package:digimag/utils/text_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stripHtml removes tags and decodes entities', () {
    expect(TextUtils.stripHtml('<p>Hello <b>world</b></p>'), 'Hello world');
    expect(TextUtils.stripHtml('Fish &amp; chips &quot;today&quot;'),
        'Fish & chips "today"');
    expect(TextUtils.stripHtml(null), '');
    expect(TextUtils.stripHtml('   spaced\n\nout  '), 'spaced out');
  });

  test('humanize turns section ids into labels', () {
    expect(TextUtils.humanize('uk-news'), 'Uk news');
    expect(TextUtils.humanize('world'), 'World');
    expect(TextUtils.humanize(''), '');
  });
}
