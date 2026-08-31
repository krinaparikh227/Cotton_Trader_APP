/// Cotton-specific business constants.
///
/// HSN codes, commodity types, default weights, and conversion factors
/// used throughout the cotton trading workflow.
library;

/// Conversion factor: Candy rate × this = Quintal rate.
/// 1 Candy = 355.62 kg = 3.5562 Quintals
/// So: Quintal rate = Candy rate / 3.5562 ≈ Candy rate × 0.2812
const double kCandyToQuintalFactor = 0.2812;

/// Default weight of one cotton bale in quintals.
const double kDefaultBaleWeightQtl = 1.7;

/// Cotton commodity definitions with HSN codes and default GST rates.
class CottonCommodity {
  final String name;
  final String hsnCode;
  final double defaultGstRate;
  final String unit;

  const CottonCommodity({
    required this.name,
    required this.hsnCode,
    required this.defaultGstRate,
    required this.unit,
  });
}

/// All supported cotton commodities.
const List<CottonCommodity> kCottonCommodities = [
  CottonCommodity(
    name: 'Raw Cotton / Cotton Bales',
    hsnCode: '5201',
    defaultGstRate: 5.0,
    unit: 'Qtl',
  ),
  CottonCommodity(
    name: 'Cotton Waste',
    hsnCode: '5202',
    defaultGstRate: 5.0,
    unit: 'Qtl',
  ),
  CottonCommodity(
    name: 'Cotton Seed',
    hsnCode: '1207',
    defaultGstRate: 5.0,
    unit: 'Qtl',
  ),
  CottonCommodity(
    name: 'Cotton Yarn',
    hsnCode: '5205',
    defaultGstRate: 5.0,
    unit: 'Kg',
  ),
  CottonCommodity(
    name: 'Ginning & Pressing Job Work',
    hsnCode: '9988',
    defaultGstRate: 5.0,
    unit: 'Qtl',
  ),
  CottonCommodity(
    name: 'Cotton Seed Oil',
    hsnCode: '1512',
    defaultGstRate: 5.0,
    unit: 'Kg',
  ),
  CottonCommodity(
    name: 'Cotton Seed Cake',
    hsnCode: '2306',
    defaultGstRate: 0.0,
    unit: 'Qtl',
  ),
];

/// Quick lookup: commodity name → CottonCommodity.
final Map<String, CottonCommodity> kCommodityMap = {
  for (final c in kCottonCommodities) c.name: c,
};

/// Quick lookup: HSN code → CottonCommodity.
final Map<String, CottonCommodity> kHsnMap = {
  for (final c in kCottonCommodities) c.hsnCode: c,
};
