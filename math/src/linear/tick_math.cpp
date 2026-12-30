#include "tick_math.hpp"

#include <cmath>
#include <cstdint>
#include <limits>
#include <optional>

#ifdef __SIZEOF_INT128__
namespace math::algebra
{

std::optional<PriceTicks> priceToTick(double price, double tickSize)
{
  if (!std::isfinite(price) || !std::isfinite(tickSize) || tickSize <= 0.0)
  {
    return std::nullopt;
  }

  // Largest integer power of two safely below INT64_MAX and exact in IEEE 754
  constexpr double kMax = static_cast<double>(1ULL << 62);
  constexpr double kMin = -kMax;

  double scaled = std::nearbyint(price / tickSize);

  if (scaled < kMin || scaled > kMax) { return std::nullopt; }

  return PriceTicks{static_cast<std::int64_t>(scaled)};
}

std::optional<PriceTicks> priceToTickFloor(double price, double tickSize)
{
  if (!std::isfinite(price) || !std::isfinite(tickSize))
  {
    return std::nullopt;
  }

  double scaled = price / tickSize;
  double floored = std::floor(scaled);

  return PriceTicks{static_cast<std::int64_t>(floored)};
}

std::optional<PriceTicks> priceToTickCeil(double price, double tickSize)
{
  if (!std::isfinite(price) || !std::isfinite(tickSize))
  {
    return std::nullopt;
  }

  double scaled = price / tickSize;
  double ceiled = std::ceil(scaled);

  return PriceTicks{static_cast<std::int64_t>(ceiled)};
}

double tickToPrice(PriceTicks priceTicks, double tickSize)
{
  return static_cast<double>(priceTicks.ticks) * static_cast<double>(tickSize);
}

double notionalCurrency(PriceTicks p, QtyLots q, double tickSize,
                        double lotSize)
{
  const __int128 testInt128 =
      static_cast<__int128>(p.ticks) * static_cast<__int128>(q.lots);

  const int a = std::numeric_limits<int>::max();
  const double b = std::numeric_limits<double>::max();

  const double price = tickToPrice(p, tickSize);
  const double amount =
      static_cast<double>(q.lots) * static_cast<double>(lotSize);

  return price * amount;
}

} // namespace math::algebra
#endif // __SIZEOF_INT128__
