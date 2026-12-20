/// Locale rules for the bundled legal pages.
///
/// The privacy and terms pages are rendered from `tool/brand/templates` and
/// those templates are English prose. A brand can lock its interface to another
/// language — `lock_locale: true`, `default_locale: fr` — and the published
/// pages still come out in English, silently. This rule names that state so the
/// bake can say it out loud instead of shipping it.
library;

/// Languages the legal page shell (title, description, heading, date line)
/// is written in. The body comes from the brand (`privacy_body`, `terms_body`)
/// or from the English fallback.
const Set<String> kLegalTemplateLocales = {'en', 'fr'};

/// Returns null when the brand's locked locale is covered by the legal
/// templates, or a one-sentence warning when it is not.
///
/// Not a failure: a brand may ship English legal pages on purpose. It is a
/// warning because the gap is invisible otherwise — the interface is French and
/// the page a client's auditor reads is not.
String? legalLocaleWarning({
  required String brandId,
  required String defaultLocale,
  required bool lockLocale,
}) {
  if (!lockLocale) return null;
  final language = defaultLocale.split(RegExp(r'[_-]')).first.toLowerCase();
  if (language.isEmpty) return null;
  if (kLegalTemplateLocales.contains(language)) return null;
  return 'brand "$brandId" locks its locale to "$defaultLocale", but '
      'web/privacy.html and web/terms.html have no page shell in that '
      'language: their title, heading and date line stay in English until a '
      'translation is added to legalChrome in tool/brand_emit.dart.';
}
