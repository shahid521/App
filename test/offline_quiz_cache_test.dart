import 'package:flutter_test/flutter_test.dart';
import 'package:kankor_pro/services/offline_quiz_cache.dart';

void main() {
  test('CSV questions map answer letters to quiz answer indexes', () {
    final questions = OfflineQuizCacheService.parseDecryptedCsv(
      'id,question,optionA,optionB,optionC,optionD,correct\n'
          'q1,"What, exactly?",One,Two,Three,Four,C\n',
      'Math',
    );

    expect(questions, hasLength(1));
    expect(questions.single.id, 'q1');
    expect(questions.single.topic, 'Math');
    expect(questions.single.prompt, 'What, exactly?');
    expect(questions.single.answers, ['One', 'Two', 'Three', 'Four']);
    expect(questions.single.correctIndex, 2);
  });

  test(
    'CSV can include Pashto and Dari fields without changing base columns',
    () {
      final questions = OfflineQuizCacheService.parseDecryptedCsv(
        'id,question,optionA,optionB,optionC,optionD,correct,'
            'ps_topic,ps_prompt,ps_option_a,ps_option_b,ps_option_c,ps_option_d,'
            'ps_explanation,prs_topic,prs_prompt,prs_option_a,prs_option_b,'
            'prs_option_c,prs_option_d,prs_explanation\n'
            'q1,What is 2 + 2?,3,4,5,6,B,'
            'ریاضي,۲ + ۲ څو کېږي؟,۳,۴,۵,۶,سم ځواب څلور دی.,'
            'ریاضی,۲ + ۲ چند می‌شود؟,۳,۴,۵,۶,پاسخ درست چهار است.\n',
        'Math',
      );

      final pashto = questions.single.localized('ps');
      expect(pashto.topic, 'ریاضي');
      expect(pashto.prompt, '۲ + ۲ څو کېږي؟');
      expect(pashto.answers, ['۳', '۴', '۵', '۶']);
      expect(pashto.explanation, 'سم ځواب څلور دی.');
      expect(questions.single.localized('prs').prompt, '۲ + ۲ چند می‌شود؟');
      expect(questions.single.localized('fa').prompt, 'What is 2 + 2?');
    },
  );

  test('CSV parser rejects rows without a valid correct-answer letter', () {
    expect(
      () => OfflineQuizCacheService.parseDecryptedCsv(
        'id,question,a,b,c,d,correct\nq1,Question,One,Two,Three,Four,E\n',
        'Math',
      ),
      throwsA(isA<OfflineQuizCacheException>()),
    );
  });
}
