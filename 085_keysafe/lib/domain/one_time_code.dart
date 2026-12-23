/// Time-based one-time passwords (RFC 6238) with SHA-1, six digits and a
/// 30-second period, the settings every common authenticator uses.
library;

const codePeriod = 30;

/// Reads a setup key as typed or as an `otpauth://` link. Returns the clean
/// base32 key, or null when it is not valid.
String? parseSetupKey(String text) {
  var key = text.trim();
  if (key.toLowerCase().startsWith('otpauth://')) {
    key = Uri.tryParse(key)?.queryParameters['secret'] ?? '';
  }
  key = key.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  key = key.replaceAll(RegExp(r'=+$'), '');
  if (key.length < 8 || !RegExp(r'^[A-Z2-7]+$').hasMatch(key)) return null;
  return key;
}

int secondsLeft(DateTime now) =>
    codePeriod - now.millisecondsSinceEpoch ~/ 1000 % codePeriod;

String oneTimeCode(String key, DateTime now) => counterCode(
  decodeBase32(key),
  now.millisecondsSinceEpoch ~/ 1000 ~/ codePeriod,
);

/// HMAC-based code (RFC 4226) for [counter].
String counterCode(List<int> key, int counter) {
  final message = List.filled(8, 0);
  var rest = counter;
  for (var i = 7; i >= 0; i--) {
    message[i] = rest % 256;
    rest ~/= 256;
  }
  final mac = _hmacSha1(key, message);
  final offset = mac.last & 0xf;
  final binary =
      (mac[offset] & 0x7f) * 0x1000000 +
      mac[offset + 1] * 0x10000 +
      mac[offset + 2] * 0x100 +
      mac[offset + 3];
  return (binary % 1000000).toString().padLeft(6, '0');
}

List<int> decodeBase32(String key) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final bytes = <int>[];
  var buffer = 0;
  var bits = 0;
  for (final character in key.split('')) {
    buffer = (buffer << 5 | alphabet.indexOf(character)) & 0xffff;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.add(buffer >> bits & 0xff);
    }
  }
  return bytes;
}

List<int> _hmacSha1(List<int> key, List<int> message) {
  final block = [...key.length > 64 ? sha1(key) : key];
  block.addAll(List.filled(64 - block.length, 0));
  final inner = sha1([for (final b in block) b ^ 0x36, ...message]);
  return sha1([for (final b in block) b ^ 0x5c, ...inner]);
}

/// SHA-1 digest. Fine inside HMAC codes; never use it to store passwords.
List<int> sha1(List<int> message) {
  final length = message.length * 8;
  final data = [...message, 0x80];
  while (data.length % 64 != 56) {
    data.add(0);
  }
  data.addAll([0, 0, 0, 0]);
  for (var shift = 24; shift >= 0; shift -= 8) {
    data.add(length >> shift & 0xff);
  }
  // Masking keeps results 32-bit on the web too.
  int rotate(int v, int n) =>
      ((v << n) & 0xffffffff | (v & 0xffffffff) >>> (32 - n)) & 0xffffffff;
  var h = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0];
  final w = List.filled(80, 0);
  for (var start = 0; start < data.length; start += 64) {
    for (var i = 0; i < 80; i++) {
      if (i < 16) {
        final at = start + i * 4;
        w[i] =
            (data[at] << 24 |
                data[at + 1] << 16 |
                data[at + 2] << 8 |
                data[at + 3]) &
            0xffffffff;
      } else {
        w[i] = rotate(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
      }
    }
    var [a, b, c, d, e] = h;
    for (var i = 0; i < 80; i++) {
      final (f, k) = switch (i) {
        < 20 => (b & c | (~b & 0xffffffff) & d, 0x5a827999),
        < 40 => (b ^ c ^ d, 0x6ed9eba1),
        < 60 => (b & c | b & d | c & d, 0x8f1bbcdc),
        _ => (b ^ c ^ d, 0xca62c1d6),
      };
      final next = (rotate(a, 5) + f + e + k + w[i]) & 0xffffffff;
      e = d;
      d = c;
      c = rotate(b, 30);
      b = a;
      a = next;
    }
    h = [
      for (final (i, v) in [a, b, c, d, e].indexed) (h[i] + v) & 0xffffffff,
    ];
  }
  return [
    for (final word in h)
      for (var shift = 24; shift >= 0; shift -= 8) word >>> shift & 0xff,
  ];
}
