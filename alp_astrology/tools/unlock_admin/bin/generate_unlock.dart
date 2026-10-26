import 'dart:io';

import 'package:alp_licensing/alp_licensing.dart';

/// Generates signed offline unlock codes from purchase request keys.
///
/// Usage:
///   dart run bin/generate_unlock.dart --request-key "2.4.0::ADV6Apt:user@example.com"
///   dart run bin/generate_unlock.dart --request-key "..." --subscription-starts-at 2026-06-24
Future<void> main(List<String> args) async {
  final parsed = _parseArgs(args);
  if (parsed == null) {
    _printUsage();
    exitCode = 64;
    return;
  }

  try {
    final request = LicenseRequest.parse(parsed.requestKey);
    final subscriptionStartsAt =
        parsed.subscriptionStartsAt ?? DateTime.now().toUtc();
    final unlockCode = await SignedUnlockCodec.generateUnlockCode(
      request: request,
      subscriptionStartsAt: subscriptionStartsAt,
    );

    stdout.writeln('Request key : ${request.wireKey}');
    stdout.writeln('Plan months : ${request.planMonths}');
    stdout.writeln('Starts at   : ${subscriptionStartsAt.toIso8601String()}');
    stdout.writeln(
      'Expires at  : ${SignedUnlockCodec.decodePayload(unlockCode).expiresAt.toIso8601String()}',
    );
    stdout.writeln('');
    stdout.writeln('Unlock code:');
    stdout.writeln(unlockCode);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    exitCode = 1;
  }
}

class _ParsedArgs {
  const _ParsedArgs({
    required this.requestKey,
    this.subscriptionStartsAt,
  });

  final String requestKey;
  final DateTime? subscriptionStartsAt;
}

_ParsedArgs? _parseArgs(List<String> args) {
  String? requestKey;
  DateTime? subscriptionStartsAt;

  for (var index = 0; index < args.length; index++) {
    final arg = args[index];
    if (arg == '--request-key' && index + 1 < args.length) {
      requestKey = args[++index];
      continue;
    }
    if ((arg == '--subscription-starts-at' || arg == '--issued-at') &&
        index + 1 < args.length) {
      subscriptionStartsAt = DateTime.parse(args[++index]).toUtc();
      continue;
    }
    if (arg == '--help' || arg == '-h') {
      return null;
    }
  }

  if (requestKey == null || requestKey.trim().isEmpty) {
    return null;
  }

  return _ParsedArgs(
    requestKey: requestKey.trim(),
    subscriptionStartsAt: subscriptionStartsAt,
  );
}

void _printUsage() {
  stdout.writeln('ALP Unlock Admin');
  stdout.writeln('');
  stdout.writeln('Usage:');
  stdout.writeln(
    '  dart run bin/generate_unlock.dart --request-key "2.4.0::ADV6Apt:user@example.com"',
  );
  stdout.writeln(
    '  dart run bin/generate_unlock.dart --request-key "..." --subscription-starts-at 2026-06-24',
  );
}
