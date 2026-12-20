import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:proxy/proxy.dart';

void main() {
  group('Linux proxy command builders', () {
    test('builds GNOME commands without duplicate port writes', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost', '127.0.0.1'],
        desktop: 'GNOME',
        homeDir: '/home/user',
      );

      final portCommands = commands.where(
        (command) => command.args.length == 4 && command.args[2] == 'port',
      );
      final hostCommands = commands.where(
        (command) => command.args.length == 4 && command.args[2] == 'host',
      );

      expect(portCommands, hasLength(3));
      expect(hostCommands, hasLength(3));
      // Manual mode must be enabled last so apps never see partial config.
      expect(
        commands.last.args,
        ['set', 'org.gnome.system.proxy', 'mode', 'manual'],
      );
      expect(
        commands
            .singleWhere(
              (command) =>
                  command.args.contains('org.gnome.system.proxy') &&
                  command.args.contains('ignore-hosts'),
            )
            .args
            .last,
        "['localhost', '127.0.0.1']",
      );
    });

    test('builds empty GNOME ignore-hosts as an empty list', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: const [],
        desktop: 'GNOME',
        homeDir: '/home/user',
      );

      expect(
        commands
            .singleWhere(
              (command) =>
                  command.args.contains('org.gnome.system.proxy') &&
                  command.args.contains('ignore-hosts'),
            )
            .args
            .last,
        '[]',
      );
    });

    test('builds MATE commands with MATE proxy schema', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'MATE',
        homeDir: '/home/user',
      );

      expect(
        commands.any(
          (command) => command.args.contains('org.mate.system.proxy'),
        ),
        isTrue,
      );
      expect(
        commands.any(
          (command) => command.args.contains('org.gnome.system.proxy'),
        ),
        isFalse,
      );
    });

    test('falls back to GNOME gsettings commands for XFCE when available', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'XFCE',
        homeDir: '/home/user',
        availableExecutables: {'gsettings'},
      );

      expect(commands.map((command) => command.executable).toSet(), {
        'gsettings',
      });
      expect(
        commands.any(
          (command) =>
              command.args.contains('org.gnome.system.proxy') &&
              command.args.contains('manual'),
        ),
        isTrue,
      );
    });

    test('prefers kwriteconfig6 for KDE when available', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'KDE',
        homeDir: '/home/user',
        availableExecutables: {'kwriteconfig6', 'kwriteconfig5'},
      );

      expect(commands.map((command) => command.executable).toSet(), {
        'kwriteconfig6',
      });
      // Mihomo mixed-port serves plain HTTP CONNECT for both http and https.
      String kdeValueFor(String key) {
        final cmd = commands.singleWhere((c) => c.args.contains(key));
        return cmd.args.last;
      }

      expect(kdeValueFor('httpProxy'), 'http://127.0.0.1:7890');
      expect(kdeValueFor('httpsProxy'), 'http://127.0.0.1:7890');
      expect(kdeValueFor('socksProxy'), 'socks://127.0.0.1:7890');
      // ProxyType=1 must be written last.
      expect(commands.last.args.sublist(commands.last.args.length - 2), [
        'ProxyType',
        '1',
      ]);
    });

    test('falls back to kwriteconfig5 for KDE when kwriteconfig6 is missing',
        () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'KDE',
        homeDir: '/home/user',
        availableExecutables: {'kwriteconfig5'},
      );

      expect(commands.map((command) => command.executable).toSet(), {
        'kwriteconfig5',
      });
    });

    test('uses available backend for unknown desktops', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'UNKNOWN',
        homeDir: '/home/user',
        availableExecutables: {'kwriteconfig5'},
      );

      expect(commands.map((command) => command.executable).toSet(), {
        'kwriteconfig5',
      });
    });
  });

  group('macOS proxy command builders', () {
    test(
        'filters networksetup service list headers, disabled services, and blanks',
        () {
      final services = Proxy.parseMacosNetworkServicesForTest('''
An asterisk (*) denotes that a network service is disabled.
Wi-Fi
*Thunderbolt Bridge
USB 10/100/1000 LAN

''');

      expect(services, ['Wi-Fi', 'USB 10/100/1000 LAN']);
    });

    test('passes bypass domains as separate networksetup arguments', () {
      final command = Proxy.buildMacosProxyBypassCommandForTest(
        'Wi-Fi',
        ['localhost', '127.0.0.1'],
      );

      expect(command.executable, '/usr/sbin/networksetup');
      expect(command.args, [
        '-setproxybypassdomains',
        'Wi-Fi',
        'localhost',
        '127.0.0.1',
      ]);
    });

    test('uses Empty when clearing bypass domains', () {
      final command = Proxy.buildMacosProxyBypassCommandForTest(
        'Wi-Fi',
        const [],
      );

      expect(command.args, ['-setproxybypassdomains', 'Wi-Fi', 'Empty']);
    });

    test('sets bypass domains before enabling proxy states on macOS', () {
      final commands = Proxy.buildMacosStartCommandsForTest(
        'Wi-Fi',
        7890,
        const ['localhost', '127.0.0.0/8'],
      );

      expect(commands.first.args.first, '-setproxybypassdomains');
      final firstEnableIndex = commands.indexWhere(
        (c) => c.args.last == 'on' && c.args.first.endsWith('state'),
      );
      expect(firstEnableIndex, greaterThan(0));
    });
  });

  group('stopping only ever undoes our own proxy', () {
    const ours = '''
Enabled: Yes
Server: 127.0.0.1
Port: 7890
Authenticated Proxy Enabled: 0
''';
    const clashVerge = '''
Enabled: Yes
Server: 127.0.0.1
Port: 7897
Authenticated Proxy Enabled: 0
''';
    const off = '''
Enabled: No
Server: 127.0.0.1
Port: 7890
Authenticated Proxy Enabled: 0
''';

    test('macOS: reads networksetup output', () {
      expect(Proxy.isOurMacosProxyForTest(ours, {7890}), isTrue);
      expect(Proxy.isOurMacosProxyForTest(clashVerge, {7890}), isFalse);
      expect(Proxy.isOurMacosProxyForTest(off, {7890}), isFalse);
      expect(
        Proxy.isOurMacosProxyForTest(
          'Enabled: Yes\nServer: proxy.corp.example\nPort: 7890\n',
          {7890},
        ),
        isFalse,
      );
    });

    test("macOS: leaves another app's proxy and PAC alone", () async {
      final fake = _FakeSystem({
        '/usr/sbin/networksetup -listallnetworkservices':
            'An asterisk (*) denotes that a network service is disabled.\n'
                'Wi-Fi\n',
        '/usr/sbin/networksetup -getwebproxy Wi-Fi': clashVerge,
        '/usr/sbin/networksetup -getsecurewebproxy Wi-Fi': clashVerge,
        '/usr/sbin/networksetup -getsocksfirewallproxy Wi-Fi': clashVerge,
      });

      expect(await fake.proxy.stopMacosProxy(7890), isTrue);
      expect(fake.writes, isEmpty);
    });

    test('macOS: switches off only what points at us, never PAC', () async {
      final fake = _FakeSystem({
        '/usr/sbin/networksetup -listallnetworkservices': 'Wi-Fi\nEthernet\n',
        '/usr/sbin/networksetup -getwebproxy Wi-Fi': ours,
        '/usr/sbin/networksetup -getsecurewebproxy Wi-Fi': ours,
        '/usr/sbin/networksetup -getsocksfirewallproxy Wi-Fi': off,
        '/usr/sbin/networksetup -getwebproxy Ethernet': clashVerge,
        '/usr/sbin/networksetup -getsecurewebproxy Ethernet': clashVerge,
        '/usr/sbin/networksetup -getsocksfirewallproxy Ethernet': clashVerge,
      });

      expect(await fake.proxy.stopMacosProxy(7890), isTrue);
      expect(fake.writes, [
        '/usr/sbin/networksetup -setwebproxystate Wi-Fi off',
        '/usr/sbin/networksetup -setsecurewebproxystate Wi-Fi off',
        '/usr/sbin/networksetup -setproxybypassdomains Wi-Fi *.local 169.254/16',
      ]);
      expect(fake.writes.any((w) => w.contains('autoproxy')), isFalse);
    });

    test('normalizes Windows IPv4 globs to CIDR and strips <local> for POSIX',
        () {
      final normalized = Proxy.normalizeBypassDomainsForPosix([
        'localhost',
        '*.local',
        '127.*',
        '10.*',
        '169.254.*',
        '172.16.*',
        '172.20.*',
        '172.31.*',
        '192.168.*',
        '<local>',
        '::1',
      ]);
      expect(normalized, [
        'localhost',
        '*.local',
        '127.0.0.0/8',
        '10.0.0.0/8',
        '169.254.0.0/16',
        '172.16.0.0/12',
        '192.168.0.0/16',
        '::1',
      ]);
    });

    test('macOS: a failed query counts as not ours', () async {
      final fake = _FakeSystem({
        '/usr/sbin/networksetup -listallnetworkservices': 'Wi-Fi\n',
      });

      expect(await fake.proxy.stopMacosProxy(7890), isTrue);
      expect(fake.writes, isEmpty);
    });

    test('macOS: with no port to go on, touches nothing', () async {
      final fake = _FakeSystem({
        '/usr/sbin/networksetup -listallnetworkservices': 'Wi-Fi\n',
        '/usr/sbin/networksetup -getwebproxy Wi-Fi': ours,
        '/usr/sbin/networksetup -getsecurewebproxy Wi-Fi': off,
        '/usr/sbin/networksetup -getsocksfirewallproxy Wi-Fi': off,
      });

      expect(await fake.proxy.stopMacosProxy(null), isTrue);
      expect(fake.writes, isEmpty);

      expect(await fake.proxy.stopMacosProxy(7891), isTrue);
      expect(fake.writes, isEmpty);
    });

    test('GNOME: resets the mode only when it is our manual proxy', () async {
      Map<String, String> gnome(String mode, String host, String port) => {
            'gsettings get org.gnome.system.proxy mode': mode,
            'gsettings get org.gnome.system.proxy.http host': host,
            'gsettings get org.gnome.system.proxy.http port': port,
          };

      final mine = _FakeSystem(gnome("'manual'\n", "'127.0.0.1'\n", '7890\n'));
      expect(
        await mine.proxy
            .stopLinuxProxy(7890, desktop: 'GNOME', homeDir: '/home/u'),
        isTrue,
      );
      expect(mine.writes, ['gsettings set org.gnome.system.proxy mode none']);

      for (final other in [
        gnome("'manual'\n", "'127.0.0.1'\n", '7897\n'),
        gnome("'manual'\n", "'proxy.corp.example'\n", '7890\n'),
        gnome("'auto'\n", "'127.0.0.1'\n", '7890\n'),
        gnome("'none'\n", "'127.0.0.1'\n", '7890\n'),
      ]) {
        final fake = _FakeSystem(other);
        await fake.proxy
            .stopLinuxProxy(7890, desktop: 'GNOME', homeDir: '/home/u');
        expect(fake.writes, isEmpty, reason: '$other is not ours');
      }
    });

    test('KDE: reads the value back with the matching kreadconfig', () async {
      final file = join('/home/u', '.config', 'kioslaverc');
      Map<String, String> kde(String type, String http) => {
            'kreadconfig6 --file $file --group Proxy Settings --key ProxyType':
                type,
            'kreadconfig6 --file $file --group Proxy Settings --key httpProxy':
                http,
          };

      final mine = _FakeSystem(
        kde('1\n', 'http://127.0.0.1:7890\n'),
        executables: {'kwriteconfig6', 'dbus-send'},
      );
      await mine.proxy.stopLinuxProxy(7890, desktop: 'KDE', homeDir: '/home/u');
      expect(mine.writes, [
        'kwriteconfig6 --file $file --group Proxy Settings --key ProxyType 0',
        'dbus-send --type=signal /KIO/Scheduler org.kde.KIO.Scheduler.reparseSlaveConfiguration string:',
      ]);

      final theirs = _FakeSystem(
        kde('1\n', 'http://127.0.0.1 7897\n'),
        executables: {'kwriteconfig6'},
      );
      await theirs.proxy
          .stopLinuxProxy(7890, desktop: 'KDE', homeDir: '/home/u');
      expect(theirs.writes, isEmpty);
    });

    test('KDE: understands both ways the port is written', () {
      expect(
        Proxy.isOurKdeProxyForTest('http://127.0.0.1:7890', {7890}),
        isTrue,
      );
      expect(
        Proxy.isOurKdeProxyForTest('http://127.0.0.1 7890', {7890}),
        isTrue,
      );
      expect(
        Proxy.isOurKdeProxyForTest('http://10.0.0.1:7890', {7890}),
        isFalse,
      );
      expect(Proxy.isOurKdeProxyForTest('', {7890}), isFalse);
      expect(Proxy.isOurKdeProxyForTest(null, {7890}), isFalse);
    });
  });

  group('Wave 4 Linux proxy hardening', () {
    test('KDE start commands set ReversedException=false before ProxyType=1', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: ['localhost'],
        desktop: 'KDE',
        homeDir: '/home/user',
        availableExecutables: {'kwriteconfig6'},
      );
      final reversedIdx = commands.indexWhere(
        (c) => c.args.contains('ReversedException') && c.args.last == 'false',
      );
      expect(reversedIdx, greaterThanOrEqualTo(0));
      expect(reversedIdx, lessThan(commands.length - 1));
    });

    test('gsettings ignore-hosts escapes backslashes before single quotes', () {
      final commands = Proxy.buildLinuxStartCommandsForTest(
        port: 7890,
        bypassDomain: [r"a\b'c"],
        desktop: 'GNOME',
        homeDir: '/home/user',
      );
      final ignoreCmd = commands.singleWhere(
        (c) => c.args.contains('ignore-hosts'),
      );
      expect(ignoreCmd.args.last, r"['a\\b\'c']");
    });

    test('hasGSettingsSchemaForTest matches exact schema lines', () {
      const output = '''
org.gnome.desktop.interface
org.gnome.system.proxy
org.gnome.system.proxy.http
''';
      expect(
        Proxy.hasGSettingsSchemaForTest(output, 'org.gnome.system.proxy'),
        isTrue,
      );
      expect(
        Proxy.hasGSettingsSchemaForTest(output, 'org.mate.system.proxy'),
        isFalse,
      );
    });
  });

  group('Windows IPv6 bypass compatibility', () {
    test('normalizeBypassDomainsForPosix unbrackets IPv6 literals and deduplicates', () {
      expect(
        Proxy.normalizeBypassDomainsForPosix(['[::1]', '::1', '<local>']),
        ['::1'],
      );
    });
  });
}

/// Answers read-only queries from [answers] and records everything else as a
/// write. A query not in [answers] fails, as an unanswerable one would.
class _FakeSystem {
  final Map<String, String> answers;
  final Set<String> executables;
  final List<String> writes = [];

  _FakeSystem(this.answers, {this.executables = const {'gsettings'}});

  Proxy get proxy => Proxy(
        processRunner: (exe, args, {runInShell = false}) async {
          final line = [exe, ...args].join(' ');
          final answer = answers[line];
          if (answer != null) return ProcessResult(0, 0, answer, '');
          final isQuery = args.any((a) => a.startsWith('-get')) ||
              args.contains('-listallnetworkservices') ||
              (exe == 'gsettings' &&
                  (args.first == 'get' || args.first == 'list-schemas')) ||
              exe.startsWith('kreadconfig');
          if (isQuery && exe == 'gsettings' && args.first == 'list-schemas') {
            return ProcessResult(
              0,
              0,
              'org.gnome.system.proxy\norg.mate.system.proxy\n',
              '',
            );
          }
          if (isQuery) return ProcessResult(0, 1, '', 'not answered');
          writes.add(line);
          return ProcessResult(0, 0, '', '');
        },
        executableChecker: (exe) async => executables.contains(exe),
      );
}
