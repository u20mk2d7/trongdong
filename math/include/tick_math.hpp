/**
 * Module 1 — The Structure of Numbers -> tick_math.hpp:
 * Real vs. integer representation, rounding modes, and overflow-safe
 * multiplication (int64_t + __int128) for prices in ticks and quantities in
 * lots.
 *
 * 1. Learning objectives:
 * Integer numbers versus real numbers.
 * Floating-point representation and precision limitations.
 * Why financial systems often represent prices as integer ticks.
 * How rounding modes affect price and quantity conversions.
 * How to prevent integer overflow using int64_t and __int128.
 * How to convert prices into ticks and quantities into lots safely.
 */

#pragma once

#include <cstdint>
#include <optional>

namespace math::algebra
{

struct PriceTicks
{
  std::int64_t ticks{0}; // signed so spreads/diffs/P&L offsets stay natural
};

struct QtyLots
{
  int64_t lots = 0; // signed so net positions/shorting work cleanly
};

/// Converts a currency price into integer ticks using the active rounding
/// mode (default: round-to-nearest-even via std::nearbyint).
std::optional<PriceTicks> priceToTick(double price, double tickSize);

/**
 * Floor |x| Larger int <= x
 * Used for buy limit ticks so you never snap up to a price higher than your
 * limit
 */
std::optional<PriceTicks> priceToTickFloor(double price, double tickSize);

/**
 * Ceil |x| Smallest int >= x
 * Used for sell limit ticks so you never snap down to a price lower than your
 * limit
 */
std::optional<PriceTicks> priceToTickCeil(double price, double tickSize);

double tickToPrice(PriceTicks p, double tickSize);

double notionalCurrency(PriceTicks p, QtyLots q, double tickSize,
                        double lotSize);

} // namespace math::algebra
