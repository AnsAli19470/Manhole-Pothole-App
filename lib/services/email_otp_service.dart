import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

/// Calls Firebase HTTPS callables via HTTP + ID token (avoids the `cloud_functions`
/// Pigeon channel, which often breaks on some devices/builds).
///
/// Deploy functions to [region] (default `us-central1`) and use the same names as in `functions/index.js`.
class EmailOtpService {
  EmailOtpService({this.region = 'us-central1'});

  /// Region where functions are deployed (must match `firebase deploy`).
  final String region;

  static const _sendName = 'sendEmailVerificationOtp';
  static const _verifyName = 'verifyEmailOtp';

  Uri _callableUri(String functionName) {
    final pid = Firebase.app().options.projectId;
    if (pid.isEmpty) {
       throw StateError('Firebase projectId is missing');
    }
    return Uri.parse('https://$region-$pid.cloudfunctions.net/$functionName');
  }

  Future<void> _call(String functionName, Map<String, dynamic> payload) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Not signed in');
    }
    final token = await user.getIdToken();
    final res = await http.post(
      _callableUri(functionName),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'data': payload}),
    );

    final raw = res.body.isEmpty ? '{}' : res.body;
    Map<String, dynamic> json;
    try {
      json = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Bad response (${res.statusCode}): $raw');
    }

    final err = json['error'];
    if (err != null) {
      String msg = 'Request failed';
      if (err is Map) {
        msg = err['message']?.toString() ?? err.toString();
      } else {
        msg = err.toString();
      }
      throw Exception(msg);
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: $raw');
    }
  }

  Future<void> sendOtp() async {
    await _call(_sendName, <String, dynamic>{});
  }

  Future<void> verifyOtp(String fourDigits) async {
    final code = fourDigits.replaceAll(RegExp(r'\D'), '');
    if (code.length != 4) {
      throw ArgumentError('Enter the 4-digit code');
    }
    await _call(_verifyName, {'code': code});
  }
}
