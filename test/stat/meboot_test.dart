import 'package:dama/stat/meboot.dart';
import 'package:test/test.dart';

void main() {
  group('Maximum entropy bootstrap', () {
    // https://cran.r-project.org/web/packages/meboot/vignettes/Toy_Example_Exposition.pdf
    final xs = [4, 12, 36, 20, 8];
    final draws = [0.12, 0.83, 0.53, 0.59, 0.11];

    test('reproduces the example in the original time order', () {
      var sample = MeBoot(xs).sample(uniforms: draws);
      expect(sample,
          [5.85, 13.90, 23.95, 15.70, 6.70].map((x) => closeTo(x, 1e-12)));
    });

    test('the tails can also reach the unadjusted bounds', () {
      var sample = MeBoot(xs, reachBounds: true).sample(uniforms: draws);
      expect(sample,
          [-1.65, 13.90, 31.45, 15.70, -0.80].map((x) => closeTo(x, 1e-12)));
    });

    test('orders the draws after adjusting the two tails', () {
      var sample =
          MeBoot([0, 10, 20, 30]).sample(uniforms: [0.25, 0.26, 0.75, 0.76]);
      expect(sample, [closeTo(5.4, 1e-12), 10, closeTo(20.6, 1e-12), 25]);
    });

    test('trims the gaps between successive observations', () {
      var series = [0, 1, 3, 6, 10, 110];
      var p = [0, 0.1, 0.2, 0.6, 0.8, 1];
      var trimmed = MeBoot(series, trimPercentage: 0.2, reachBounds: true);
      var untrimmed = MeBoot(series, trimPercentage: 0, reachBounds: true);
      var a = trimmed.sample(uniforms: p);
      var b = untrimmed.sample(uniforms: p);
      expect([a.first, a.last], [-3, 113]);
      expect([b.first, b.last], [-22, 132]);
    });

    test('breaks ties in time order and handles constant series', () {
      var sample = MeBoot([5, 2, 5, 2], reachBounds: true)
          .sample(uniforms: [0.75, 0.5, 0.25, 0]);
      expect(sample, [3.5, -1, 5, 2]);
      expect(MeBoot([7, 7, 7]).sample(), [7, 7, 7]);
      expect(MeBoot([3, 1]).sample(uniforms: [0.5, 0]), [2, 0]);
    });

    test('repeated samples advance a reproducible random sequence', () {
      var input = [...xs];
      var a = MeBoot(input, seed: 42);
      expect(input, xs);
      input.clear();
      var b = MeBoot(xs, seed: 42);
      var first = a.sample();
      expect(b.sample(), first);
      a.sample(uniforms: draws);
      var second = a.sample();
      expect(second, isNot(first));
      expect(b.sample(), second);
    });

    test('rejects invalid series, trim fractions and draws', () {
      expect(() => MeBoot([]), throwsArgumentError);
      expect(() => MeBoot([1]), throwsArgumentError);
      expect(() => MeBoot([1, double.infinity]), throwsArgumentError);
      for (var trim in [-0.1, 0.5, double.nan]) {
        expect(() => MeBoot(xs, trimPercentage: trim), throwsArgumentError);
      }
      var boot = MeBoot([1, 2]);
      expect(() => boot.sample(uniforms: [0]), throwsArgumentError);
      for (var p in [-0.1, 1.1, double.nan]) {
        expect(() => boot.sample(uniforms: [0, p]), throwsArgumentError);
      }
    });
  });
}
