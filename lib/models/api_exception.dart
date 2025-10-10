import 'package:folomoney/models/sca_challenge_response.dart';

class ApiException implements Exception {
  ApiException(String? message) : message = message ?? 'Something went wrong!';

  final String message;

  @override
  String toString() {
    return message;
  }
}

class ScaChallengeException implements Exception {
  final ScaChallengeData scaChallenge;
  final String transactionId;
  final String message;

  ScaChallengeException({
    required this.scaChallenge,
    required this.transactionId,
    required this.message,
  });

  @override
  String toString() {
    return message;
  }
}
