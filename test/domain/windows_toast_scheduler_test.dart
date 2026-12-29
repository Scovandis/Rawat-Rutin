import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/services/windows_toast_scheduler.dart';

void main() {
  group('WindowsToastScheduler', () {
    test('buildToastXml escapes special XML chars and adds alarm scenario/action', () {
      final xml = WindowsToastScheduler.buildToastXml(
        title: 'Oli & Filter <Urgent>',
        body: 'Cek "Honda" \'Beat\'',
        isAlarm: true,
        dismissLabel: 'Selesai',
      );

      expect(xml, contains("scenario='alarm'"));
      expect(xml, contains('Oli &amp; Filter &lt;Urgent&gt;'));
      expect(xml, contains('Cek &quot;Honda&quot; &apos;Beat&apos;'));
      expect(xml, contains("content='Selesai'"));
    });

    test('toastIdFor stays within Windows 16-char ScheduledToastNotification limit', () {
      expect(WindowsToastScheduler.toastIdFor(2000000002).length, lessThanOrEqualTo(16));
      expect(WindowsToastScheduler.toastIdFor(1800000001).length, lessThanOrEqualTo(16));
    });
  });
}
