import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/gem_content.dart';
import '../../../l10n/app_localizations.dart';

/// Article details: image, title and the full localized article body.
class ArticleDetailsPage extends StatelessWidget {
  const ArticleDetailsPage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final article = GemArticle.byId(articleId);

    if (article == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            l10n.homeArticles,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontWeight: FontWeight.w700,
              color: AppColors.textMain,
            ),
          ),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textMain,
          elevation: 0,
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.articleNotFound,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    final isMask = article.cardStyle == GemArticleCardStyle.mask;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.homeArticles,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textMain,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              image: true,
              label: article.imageLabel(l10n),
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 260,
                  color: isMask ? AppColors.background : Colors.black,
                  child: isMask
                      ? Image.asset(
                          article.assetPath,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        )
                      : Image.asset(
                          article.assetPath,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              article.title(l10n),
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              article.body(l10n),
              style: const TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textMain,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
