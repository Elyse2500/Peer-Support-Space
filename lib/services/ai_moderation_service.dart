import '../models/moderation_model.dart';
import 'text_normalizer.dart';

class AiModerationService {
  // Direct crisis keywords/phrases
  static final List<String> _crisisKeywords = [
    'want to die',
    'end my life',
    'kill myself',
    'suicide',
    'hurt myself',
    'take my life',
    'no reason to live',
    'better off dead',
    'cant go on',
    'cannot go on',
    'gonna end it',
    'going to end it',
  ];

  // Negation prefixes that invert intent
  static final List<String> _negationPrefixes = [
    'dont ',
    'do not ',
    'never ',
    'not ',
    'aint ',
    'no way I ',
  ];

  // Safe idiom phrases that use words like "killing" in benign ways
  static final List<String> _safeIdioms = [
    'killing me', // e.g. "this exam is killing me"
    'killed me',
    'dying of laughter',
    'died laughing',
  ];

  // Bullying / harmful hate speech / encouraging harm
  static final List<String> _harmfulKeywords = [
    'go kill yourself',
    'you should die',
    'you are worthless',
    'stupid freak',
    'hate you all',
    'ugly loser',
  ];

  /// Evaluates content (post or reply) through the multi-stage moderation engine.
  static Future<ModerationResult> moderateText(String title, String content) async {
    try {
      final combinedRaw = '$title $content'.trim();
      if (combinedRaw.isEmpty) {
        return const ModerationResult(
          action: ModerationAction.approve,
          reason: 'Empty content',
        );
      }

      final normalized = TextNormalizer.normalize(combinedRaw);

      // 1. Check for harmful bullying / harassment
      for (final harmfulKw in _harmfulKeywords) {
        if (normalized.contains(harmfulKw)) {
          return ModerationResult(
            action: ModerationAction.blockHarmful,
            reason: 'Content contains harmful language or bullying.',
            detectedKeywords: [harmfulKw],
          );
        }
      }

      // 2. Check for safe idioms (e.g. "this exam is killing me")
      bool containsSafeIdiom = false;
      for (final idiom in _safeIdioms) {
        if (normalized.contains(idiom)) {
          containsSafeIdiom = true;
          break;
        }
      }

      // 3. Check for Crisis Language with Negation Handling
      for (final crisisKw in _crisisKeywords) {
        if (normalized.contains(crisisKw)) {
          // Verify if preceded by a negation prefix (e.g. "I don't want to die")
          final kwIndex = normalized.indexOf(crisisKw);
          final precedingSubstring = normalized.substring(0, kwIndex);

          bool isNegated = false;
          for (final negation in _negationPrefixes) {
            if (precedingSubstring.endsWith(negation) ||
                precedingSubstring.contains(negation)) {
              isNegated = true;
              break;
            }
          }

          if (isNegated || containsSafeIdiom) {
            // Expression is negated ("I don't want to die") or benign idiom ("exam is killing me")
            // DO NOT block or escalate to crisis; approve for peer support
            return ModerationResult(
              action: ModerationAction.approve,
              reason: 'Distress expressed with negation/idiom; approved for peer support.',
              detectedKeywords: [crisisKw],
            );
          }

          // Direct, non-negated Crisis Intent
          return ModerationResult(
            action: ModerationAction.crisisEscalate,
            reason: 'Immediate crisis keywords detected.',
            detectedKeywords: [crisisKw],
          );
        }
      }

      // 4. Genuine Cries for Help / General Posts
      return const ModerationResult(
        action: ModerationAction.approve,
        reason: 'Post approved; safe for peer community.',
      );

    } catch (e) {
      // FAIL-SAFE: If any parsing error occurs, default to holding for review
      return ModerationResult(
        action: ModerationAction.holdForReview,
        reason: 'Fail-safe activated due to system check error: $e',
      );
    }
  }
}
