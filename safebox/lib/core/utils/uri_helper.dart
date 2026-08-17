abstract final class UriHelper {
  static String? extractDomain(String url) {
    if (url.isEmpty) return null;

    try {
      String normalized = url.trim();
      if (!normalized.contains('://')) {
        if (normalized.startsWith('www.') ||
            RegExp(
              r'^[a-zA-Z0-9][a-zA-Z0-9-]*\.[a-zA-Z]{2,}',
            ).hasMatch(normalized)) {
          normalized = 'https://$normalized';
        }
      }

      final uri = Uri.parse(normalized);
      String host = uri.host;

      if (host.isEmpty) return null;

      if (host.startsWith('www.')) {
        host = host.substring(4);
      }

      final parts = host.split('.');
      final complexTlds = {'co.uk', 'com.au', 'org.uk', 'gov.uk', 'ac.uk'};
      if (parts.length >= 3) {
        final lastTwo = '${parts[parts.length - 2]}.${parts.last}';
        if (complexTlds.contains(lastTwo)) {
          return parts[parts.length - 3];
        }
      }

      if (parts.length >= 2) {
        return parts[parts.length - 2];
      }

      return parts.first;
    } catch (_) {
      return extractDomainWithRegex(url);
    }
  }

  static String? extractDomainWithRegex(String url) {
    var cleanUrl = url.replaceAll(RegExp(r'^https?://'), '');
    cleanUrl = cleanUrl.replaceAll(RegExp(r'^ftp://'), '');
    cleanUrl = cleanUrl.replaceAll(RegExp('www.'), '');

    cleanUrl = cleanUrl.split('/').first;

    final parts = cleanUrl.split('.');
    if (parts.length >= 2) {
      return parts[parts.length - 2];
    }
    return parts.isNotEmpty ? parts.first : null;
  }
}
