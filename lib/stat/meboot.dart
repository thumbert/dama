import 'dart:math';

import 'package:dama/analysis/interpolation/multi_linear_interpolator.dart';
import 'package:dama/stat/descriptive/summary.dart';

/// Maximum entropy bootstrap for a time series (Vinod and López-de-Lacalle,
/// https://doi.org/10.18637/jss.v029.i05).
///
/// Each call to [sample] produces one replicate, without rescaling across
/// replicates. By default the tail intervals are centered to preserve the
/// mean as in the paper. Set `reachBounds` to true to use the full tails
/// as in the R package's reachbnd option.
class MeBoot {
  final Random _random;
  late final List<int> _order;
  late final MultiLinearInterpolator _quantile;
  late final num _tailShift;

  /// [trimPercentage] is the fraction trimmed from each end of the absolute
  /// differences between consecutive observations in [xs].
  MeBoot(List<num> xs,
      {num trimPercentage = 0.1, int seed = 0, bool reachBounds = false})
      : _random = Random(seed) {
    var n = xs.length;
    if (n < 2 || xs.any((x) => !x.isFinite)) {
      throw ArgumentError('Expected at least two finite observations.');
    }
    if (!trimPercentage.isFinite ||
        trimPercentage < 0 ||
        trimPercentage >= 0.5) {
      throw ArgumentError.value(
          trimPercentage, 'trimPercentage', 'Expected a fraction in [0, 0.5).');
    }

    var gaps = [
      for (var i = 1; i < n; i++) (xs[i].toDouble() - xs[i - 1]).abs()
    ];
    var d = trimPercentage == 0
        ? mean(gaps)
        : trimmedMean(gaps, trimPercentage: trimPercentage);
    _order = List.generate(n, (i) => i)
      ..sort(
          (i, j) => xs[i] == xs[j] ? i.compareTo(j) : xs[i].compareTo(xs[j]));

    // Each interval between successive midpoints has probability 1/n.
    var knots = [
      xs[_order.first] - d,
      for (var i = 1; i < n; i++) xs[_order[i - 1]] / 2 + xs[_order[i]] / 2,
      xs[_order.last] + d,
    ];
    _quantile =
        MultiLinearInterpolator(List.generate(n + 1, (i) => i / n), knots);
    // The interior intervals already have the desired means. Extending the
    // tails by d moves their centers outwards by d/2.
    _tailShift = reachBounds ? 0 : d / 2;
  }

  /// Draws a replicate with the ranks of the input series, breaking ties in
  /// time order. Supply one probability in `[0, 1]` per observation in [uniforms]
  /// to reproduce a particular draw without advancing the random generator.
  List<num> sample({List<num>? uniforms}) {
    var n = _order.length;
    if (uniforms != null && uniforms.length != n) {
      throw ArgumentError('Expected $n uniform draws.');
    }
    var upper = (n - 1) / n;
    var values = List<num>.generate(n, (i) {
      var p = uniforms?[i] ?? _random.nextDouble();
      if (!p.isFinite || p < 0 || p > 1) {
        throw ArgumentError.value(
            p, 'uniforms[$i]', 'Expected a probability in [0, 1].');
      }
      var value = _quantile.valueAt(p);
      // The last interior knot stays fixed, even for a two-point series.
      if (p == upper) return value;
      if (p > upper) return value - _tailShift;
      if (p <= 1 / n) return value + _tailShift;
      return value;
    })
      ..sort();

    var result = List<num>.filled(n, 0);
    for (var i = 0; i < n; i++) {
      result[_order[i]] = values[i];
    }
    return result;
  }
}
