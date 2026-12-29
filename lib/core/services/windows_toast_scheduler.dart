import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

typedef WindowsScheduledToastEntry = ({
  int id,
  String title,
  String body,
  DateTime scheduledAt,
  bool isAlarm,
});

class WindowsToastScheduler {
  WindowsToastScheduler({this.aumid = defaultAumid});

  static const String defaultAumid = 'com.rawat.rawat.desktop';

  final String aumid;
  bool _initialized = false;

  static String escapeXml(String raw) {
    return raw
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String toastIdFor(int id) => 'rw_$id';

  static String buildToastXml({
    required String title,
    required String body,
    bool isAlarm = false,
    String dismissLabel = 'OK',
  }) {
    final safeTitle = escapeXml(title);
    final safeBody = escapeXml(body);
    final safeDismiss = escapeXml(dismissLabel);
    final scenarioAttr = isAlarm ? " scenario='alarm'" : '';
    final actionsXml = isAlarm
        ? "<actions><action content='$safeDismiss' arguments='dismiss' activationType='foreground'/></actions>"
        : '';
    return "<toast$scenarioAttr><visual><binding template='ToastGeneric'>"
        '<text>$safeTitle</text>'
        '<text>$safeBody</text>'
        '</binding></visual>$actionsXml</toast>';
  }

  static String encodePowerShellCommand(String script) {
    final units = script.codeUnits;
    final bytes = Uint8List(units.length * 2);
    for (var i = 0; i < units.length; i++) {
      final code = units[i];
      bytes[i * 2] = code & 0xFF;
      bytes[i * 2 + 1] = (code >> 8) & 0xFF;
    }
    return base64Encode(bytes);
  }

  String _preambleScript() {
    return '''
\$ProgressPreference = 'SilentlyContinue'
\$aumid = '$aumid'
\$regPath = "HKCU:\\Software\\Classes\\AppUserModelId\\\$aumid"
if (-not (Test-Path \$regPath)) { New-Item -Path \$regPath -Force | Out-Null }
Set-ItemProperty -Path \$regPath -Name 'DisplayName' -Value 'RawatRutin'
\$pushPath = "HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\PushNotifications\\Backup\\\$aumid"
if (-not (Test-Path \$pushPath)) { New-Item -Path \$pushPath -Force | Out-Null }
Set-ItemProperty -Path \$pushPath -Name 'appType' -Value 'app:desktop'
Set-ItemProperty -Path \$pushPath -Name 'Setting' -Value 's:banner,s:toast,s:audio,c:toast,c:ringing'
Set-ItemProperty -Path \$pushPath -Name 'wnsId' -Value 'NonImmersivePackage'
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
\$notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier(\$aumid)
''';
  }

  Future<String?> _runScript(String bodyScript) async {
    final fullScript = '${_preambleScript()}\n$bodyScript';
    final encoded = encodePowerShellCommand(fullScript);
    try {
      final result = await Process.run(
        'powershell.exe',
        <String>[
          '-NoProfile',
          '-NonInteractive',
          '-WindowStyle',
          'Hidden',
          '-EncodedCommand',
          encoded,
        ],
      );
      if (result.exitCode != 0) {
        debugPrint(
          'WindowsToastScheduler exit ${result.exitCode}: ${result.stderr}',
        );
        return null;
      }
      return (result.stdout as String?)?.trim();
    } on Object catch (e) {
      debugPrint('WindowsToastScheduler failed: $e');
      return null;
    }
  }

  Future<bool> ensureInitialized() async {
    if (_initialized) {
      return true;
    }
    final out = await _runScript("Write-Output 'ok'");
    _initialized = out != null;
    return _initialized;
  }

  Future<bool> showToast({
    required int id,
    required String title,
    required String body,
  }) async {
    final xml = buildToastXml(title: title, body: body);
    final b64Xml = base64Encode(utf8.encode(xml));
    final out = await _runScript('''
\$xmlText = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$b64Xml'))
\$doc = [Windows.Data.Xml.Dom.XmlDocument]::new()
\$doc.LoadXml(\$xmlText)
\$toast = [Windows.UI.Notifications.ToastNotification]::new(\$doc)
\$notifier.Show(\$toast)
Write-Output 'shown'
''');
    return out == 'shown';
  }

  Future<bool> scheduleToast({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    bool isAlarm = false,
    String dismissLabel = 'OK',
  }) async {
    final xml = buildToastXml(
      title: title,
      body: body,
      isAlarm: isAlarm,
      dismissLabel: dismissLabel,
    );
    final b64Xml = base64Encode(utf8.encode(xml));
    final toastId = toastIdFor(id);
    final epochMs = scheduledAt.millisecondsSinceEpoch;
    final out = await _runScript('''
foreach (\$item in @(\$notifier.GetScheduledToastNotifications())) {
  if (\$item.Id -eq '$toastId') { \$notifier.RemoveFromSchedule(\$item) }
}
\$xmlText = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$b64Xml'))
\$doc = [Windows.Data.Xml.Dom.XmlDocument]::new()
\$doc.LoadXml(\$xmlText)
\$due = [DateTimeOffset]::FromUnixTimeMilliseconds($epochMs)
if (\$due -gt [DateTimeOffset]::Now) {
  \$sched = [Windows.UI.Notifications.ScheduledToastNotification]::new(\$doc, \$due)
  \$sched.Id = '$toastId'
  \$notifier.AddToSchedule(\$sched)
}
Write-Output 'scheduled'
''');
    return out == 'scheduled';
  }

  Future<void> cancelIds(List<int> ids) async {
    if (ids.isEmpty) {
      return;
    }
    final targetIds = ids.map((id) => "'${toastIdFor(id)}'").join(', ');
    await _runScript('''
\$targets = @($targetIds)
foreach (\$item in @(\$notifier.GetScheduledToastNotifications())) {
  if (\$targets -contains \$item.Id) { \$notifier.RemoveFromSchedule(\$item) }
}
''');
  }

  Future<void> reconcileBatch(List<WindowsScheduledToastEntry> entries) async {
    final buffer = StringBuffer()
      ..writeln(r'foreach ($item in @($notifier.GetScheduledToastNotifications())) {')
      ..writeln(r'  $notifier.RemoveFromSchedule($item)')
      ..writeln('}');
    for (final entry in entries) {
      final xml = buildToastXml(
        title: entry.title,
        body: entry.body,
        isAlarm: entry.isAlarm,
      );
      final b64Xml = base64Encode(utf8.encode(xml));
      final toastId = toastIdFor(entry.id);
      final epochMs = entry.scheduledAt.millisecondsSinceEpoch;
      buffer
        ..writeln("\$xmlText = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$b64Xml'))")
        ..writeln(r'$doc = [Windows.Data.Xml.Dom.XmlDocument]::new()')
        ..writeln(r'$doc.LoadXml($xmlText)')
        ..writeln('\$due = [DateTimeOffset]::FromUnixTimeMilliseconds($epochMs)')
        ..writeln(r'if ($due -gt [DateTimeOffset]::Now) {')
        ..writeln(r'  $sched = [Windows.UI.Notifications.ScheduledToastNotification]::new($doc, $due)')
        ..writeln("  \$sched.Id = '$toastId'")
        ..writeln(r'  $notifier.AddToSchedule($sched)')
        ..writeln('}');
    }
    await _runScript(buffer.toString());
  }

  Future<int> pendingCount() async {
    final out = await _runScript(
      r'Write-Output @($notifier.GetScheduledToastNotifications()).Count',
    );
    return int.tryParse(out ?? '') ?? 0;
  }
}
