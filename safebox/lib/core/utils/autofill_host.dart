String autofillHost(String raw) {
  var value = raw.trim();
  if (value.isEmpty || value.length > 2048) return '';

  final scheme = value.indexOf('://');
  if (scheme >= 0) value = value.substring(scheme + 3);

  for (final separator in const ['/', '?', '#']) {
    final index = value.indexOf(separator);
    if (index >= 0) value = value.substring(0, index);
  }

  final at = value.lastIndexOf('@');
  if (at >= 0) value = value.substring(at + 1);

  if (value.startsWith('[')) {
    final end = value.indexOf(']');
    if (end < 0) return '';
    value = value.substring(1, end);
  } else {
    final colon = value.indexOf(':');
    if (colon >= 0) value = value.substring(0, colon);
  }

  var host = value.toLowerCase();
  if (host.startsWith('www.')) host = host.substring(4);
  if (host.isEmpty || host.length > 253) return '';
  if (!RegExp(r'^[a-z0-9.\-]+$').hasMatch(host)) return '';
  if (host.startsWith('.') || host.endsWith('.') || host.contains('..')) {
    return '';
  }
  return host;
}
