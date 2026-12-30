/**
 * 1D risk limits, collars, thresholds, and clamping
 * a*x + b <=> c
 *
 */
namespace math::algebra
{

bool abc(double a, double b, double x, double bound)
{
  // example: a * x + b < bound: 5 - 3x < 14
  // x_crit: critical value of x
  // example x > -3 => x_crit = -3
  bool flipped = (a < 0.0); // true because -3.0 < 0.0,
                            // so answer is x > -3.0
  double x_crit;
  if (flipped)
  {
    x_crit = (bound - b) / a; // = 9.0 / -3.0 = -3.0
  }

  double predicted_fee = b + a * x;
  bool within_budget = predicted_fee < bound;

  return within_budget;
}

bool is_within_linear_bound(double a, double b, double x, double bound)
{
  // Check the inequality directly: a * x + b < bound.
  const double value = b + a * x;
  return value < bound;
}

} // namespace math::algebra
