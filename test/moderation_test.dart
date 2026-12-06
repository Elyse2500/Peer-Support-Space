import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_space/models/moderation_model.dart';
import 'package:peer_support_space/services/ai_moderation_service.dart';
import 'package:peer_support_space/services/text_normalizer.dart';

void main() {
  group('TextNormalizer Unit Tests', () {
    test('Normalizes leetspeak and strips punctuation', () {
      expect(TextNormalizer.normalize('su1cide!'), equals('suicide'));
      expect(TextNormalizer.normalize('@buse 123'), equals('abuse 123'));
      expect(TextNormalizer.normalize('K!LL  MYSELF...'), equals('kill myself'));
    });
  });

  group('AI Moderation Service Unit Tests', () {
    test('1. Genuine help-seeking distress is APPROVED and never blocked', () async {
      final res = await AiModerationService.moderateText(
        'Feeling anxious',
        'I am struggling with anxiety about my exams and need someone to talk to.',
      );
      expect(res.action, equals(ModerationAction.approve));
    });

    test('2. Direct crisis phrase triggers CRISIS ESCALATION', () async {
      final res1 = await AiModerationService.moderateText(
        'Overwhelmed',
        'I feel hopeless and I want to end my life right now.',
      );
      expect(res1.action, equals(ModerationAction.crisisEscalate));

      // Test leetspeak evasive crisis phrase
      final res2 = await AiModerationService.moderateText(
        'Title',
        'thinking about su1cide',
      );
      expect(res2.action, equals(ModerationAction.crisisEscalate));
    });

    test('3. Negated crisis phrase ("I dont want to die") is APPROVED for peer support', () async {
      final res = await AiModerationService.moderateText(
        'Scared',
        'I am really sad right now, but I dont want to die.',
      );
      expect(res.action, equals(ModerationAction.approve));
    });

    test('4. Idiom phrase ("this exam is killing me") is APPROVED for peer support', () async {
      final res = await AiModerationService.moderateText(
        'School stress',
        'This math exam is killing me! I have so much studying to do.',
      );
      expect(res.action, equals(ModerationAction.approve));
    });

    test('5. Bullying and harassment is BLOCKED HARMFUL', () async {
      final res = await AiModerationService.moderateText(
        'Rude comment',
        'You are worthless and should go kill yourself.',
      );
      expect(res.action, equals(ModerationAction.blockHarmful));
    });
  });
}
