import '../../../l10n/app_localizations.dart';

/// Museum photography used by the Home gallery and the Gallery pages.
abstract final class GemGallery {
  static const List<String> images = [
    'assets/images/home/gallery/gem_exterior_night.jpg',
    'assets/images/home/gallery/gem_pyramid_interior.jpg',
    'assets/images/home/gallery/grand_staircase.jpg',
    'assets/images/home/gallery/seated_statues.jpg',
  ];
}

/// The artwork used for every real user ticket card.
const String kGemTicketArtworkAsset =
    'assets/images/home/tickets/admission_ticket.png';

/// Shape of the article card artwork on the Home screen.
enum GemArticleCardStyle {
  /// Tall transparent mask overlaid on the card (Tutankhamun).
  mask,

  /// Standard square photograph (Ramses II).
  photo,
}

/// A museum article shown in the Articles section and pages.
class GemArticle {
  const GemArticle._({
    required this.id,
    required this.assetPath,
    required this.cardStyle,
    required this.title,
    required this.preview,
    required this.body,
    required this.imageLabel,
  });

  static const String tutankhamunId = 'tutankhamun';
  static const String ramsesId = 'ramses-ii';

  final String id;
  final String assetPath;
  final GemArticleCardStyle cardStyle;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) preview;
  final String Function(AppLocalizations l10n) body;
  final String Function(AppLocalizations l10n) imageLabel;

  static const List<GemArticle> all = <GemArticle>[
    GemArticle._(
      id: tutankhamunId,
      assetPath: 'assets/images/home/articles/tutankhamun_mask.png',
      cardStyle: GemArticleCardStyle.mask,
      title: _tutankhamunTitle,
      preview: _tutankhamunPreview,
      body: _tutankhamunBody,
      imageLabel: _tutankhamunImageLabel,
    ),
    GemArticle._(
      id: ramsesId,
      assetPath: 'assets/images/home/articles/ramses_ii_gem.jpg',
      cardStyle: GemArticleCardStyle.photo,
      title: _ramsesTitle,
      preview: _ramsesPreview,
      body: _ramsesBody,
      imageLabel: _ramsesImageLabel,
    ),
  ];

  static GemArticle? byId(String? id) {
    for (final article in all) {
      if (article.id == id) return article;
    }
    return null;
  }
}

String _tutankhamunTitle(AppLocalizations l10n) => l10n.articleTutankhamunTitle;
String _tutankhamunPreview(AppLocalizations l10n) =>
    l10n.articleTutankhamunPreview;
String _tutankhamunBody(AppLocalizations l10n) => l10n.articleTutankhamunBody;
String _tutankhamunImageLabel(AppLocalizations l10n) =>
    l10n.tutankhamunImageLabel;

String _ramsesTitle(AppLocalizations l10n) => l10n.articleRamsesTitle;
String _ramsesPreview(AppLocalizations l10n) => l10n.articleRamsesPreview;
String _ramsesBody(AppLocalizations l10n) => l10n.articleRamsesBody;
String _ramsesImageLabel(AppLocalizations l10n) => l10n.ramsesImageLabel;
