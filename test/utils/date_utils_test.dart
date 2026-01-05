import 'package:digimag/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 13, 12);

  test('short and long formats', () {
    expect(DateText.short(DateTime(2026, 12, 13)), '13 Dec 2026');
    expect(DateText.short(null), '');
    expect(DateText.long(DateTime(2026, 12, 13)), 'Sunday, 13 Dec 2026');
  });

  test('relative times', () {
    expect(DateText.relative(now, now: now), 'Just now');
    expect(DateText.relative(now.add(const Duration(minutes: 5)), now: now),
        'Just now');
    expect(DateText.relative(now.subtract(const Duration(minutes: 25)), now: now),
        '25m ago');
    expect(DateText.relative(now.subtract(const Duration(hours: 3)), now: now),
        '3h ago');
    expect(DateText.relative(now.subtract(const Duration(hours: 30)), now: now),
        'Yesterday');
    expect(DateText.relative(now.subtract(const Duration(days: 4)), now: now),
        '4d ago');
    expect(DateText.relative(DateTime(2026, 11, 1), now: now), '1 Nov 2026');
    expect(DateText.relative(null, now: now), '');
  });
}
