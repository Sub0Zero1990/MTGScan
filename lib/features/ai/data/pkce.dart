import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Coppia PKCE (RFC 7636) per l'OAuth di OpenRouter.
class PkcePair {
  const PkcePair({required this.verifier, required this.challenge});

  /// Genera un verifier casuale (32 byte → 43 caratteri base64url, come
  /// raccomandato dalla RFC 7636 §4.1) e il relativo challenge S256.
  factory PkcePair.generate({Random? random}) {
    final verifier = generateCodeVerifier(random: random);
    return PkcePair(verifier: verifier, challenge: codeChallengeS256(verifier));
  }

  /// `code_verifier`: resta sul telefono fino allo scambio del codice.
  final String verifier;

  /// `code_challenge` = base64url(SHA-256(verifier)) senza padding.
  final String challenge;

  /// Unico metodo accettato da OpenRouter.
  static const String method = 'S256';
}

/// Caratteri ammessi nel verifier (RFC 7636 §4.1, "unreserved").
final RegExp kPkceVerifierPattern = RegExp(r'^[A-Za-z0-9\-._~]{43,128}$');

/// `code_verifier` da [byteLength] byte casuali codificati in base64url senza
/// padding. Con 32 byte (default) il risultato ha 43 caratteri.
String generateCodeVerifier({Random? random, int byteLength = 32}) {
  assert(byteLength >= 32 && byteLength <= 96, 'verifier fuori da 43..128');
  final rnd = random ?? Random.secure();
  final bytes = List<int>.generate(byteLength, (_) => rnd.nextInt(256));
  return base64UrlNoPadding(bytes);
}

/// Challenge S256: `BASE64URL-ENCODE(SHA256(ASCII(code_verifier)))`.
String codeChallengeS256(String verifier) =>
    base64UrlNoPadding(sha256.convert(ascii.encode(verifier)).bytes);

/// Base64url senza `=` finali.
String base64UrlNoPadding(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// Stringa casuale per il parametro `state` (protezione CSRF).
String generateOAuthState({Random? random}) =>
    generateCodeVerifier(random: random);
