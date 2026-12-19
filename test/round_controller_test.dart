import 'package:bolo/core/painters/mithu_painter.dart';
import 'package:bolo/games/round_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hint turns on after 8 seconds without a tap (FR-17)', (tester) async {
    var idle = 0;
    final round = RoundController()..onIdle = () => idle++;
    round.start();
    await tester.pump(const Duration(seconds: 7));
    expect(round.hint, isFalse);
    round.armIdle(); // the child tapped something
    await tester.pump(const Duration(seconds: 7));
    expect(round.hint, isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(round.hint, isTrue);
    expect(idle, 1);
    round.dispose();
  });

  testWidgets('a round is 5 tasks; mistakes are counted; Mithu reacts', (tester) async {
    final round = RoundController()..start();
    round.wrong();
    expect(round.mistakes, 1);
    expect(round.mood, MithuMood.oops);
    await tester.pump(const Duration(seconds: 1));
    expect(round.mood, MithuMood.idle);
    for (var i = 0; i < 4; i++) {
      round.correct();
      expect(round.mood, MithuMood.happy);
      expect(round.advance(), isFalse);
    }
    round.correct();
    expect(round.advance(), isTrue);
    expect(round.done, isTrue);
    round.dispose();
  });
}
