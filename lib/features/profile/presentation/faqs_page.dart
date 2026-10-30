import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';

/// FAQs screen: seven localized question/answer pairs shown as accordions;
/// answers describe what the app actually does (booking flow, cancellation
/// rules, QR entry, sign-up), without inventing unshipped features.
class FaqsPage extends StatefulWidget {
  const FaqsPage({super.key});

  @override
  State<FaqsPage> createState() => _FaqsPageState();
}

class _FaqsPageState extends State<FaqsPage> {
  final Set<int> _openIndexes = <int>{};

  void _toggle(int index) {
    setState(() {
      if (_openIndexes.contains(index)) {
        _openIndexes.remove(index);
      } else {
        _openIndexes.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<(String, String)> entries = [
      (l10n.faqQ1, l10n.faqA1),
      (l10n.faqQ2, l10n.faqA2),
      (l10n.faqQ3, l10n.faqA3),
      (l10n.faqQ4, l10n.faqA4),
      (l10n.faqQ5, l10n.faqA5),
      (l10n.faqQ6, l10n.faqA6),
      (l10n.faqQ7, l10n.faqA7),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        centerTitle: true,
        title: Text(
          l10n.faqTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: AppColors.textMain,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final isOpen = _openIndexes.contains(index);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              key: ValueKey('faq_item_$index'),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isOpen ? AppColors.primary : AppColors.inputBorder,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _toggle(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entries[index].$1,
                              style: AppTextStyles.fieldText.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isOpen
                                    ? AppColors.primary
                                    : AppColors.textMain,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: isOpen ? 0.5 : 0,
                            duration: const Duration(milliseconds: 150),
                            child: const Icon(
                              Icons.expand_more,
                              size: 22,
                              color: AppColors.iconMuted,
                            ),
                          ),
                        ],
                      ),
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 150),
                        crossFadeState: isOpen
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            entries[index].$2,
                            style: AppTextStyles.fieldText.copyWith(
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
