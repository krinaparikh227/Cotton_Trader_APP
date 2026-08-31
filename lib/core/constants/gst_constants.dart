/// GST-related constants for Indian taxation.
///
/// Covers GST rates, state codes for intra/inter-state detection,
/// and GST type classification.
library;

/// GST type classification.
enum GstType {
  /// Intra-state: CGST + SGST
  intraState,

  /// Inter-state: IGST
  interState,

  /// GST exempt (0%)
  exempt,
}

/// Common GST rates for cotton commodities (in %).
const List<double> kGstRates = [0.0, 5.0, 12.0, 18.0, 28.0];

/// Default GST rate for cotton products.
const double kDefaultCottonGstRate = 5.0;

/// Indian state codes used for GST (first 2 digits of GSTIN).
const Map<String, String> kStateCodes = {
  '01': 'Jammu & Kashmir',
  '02': 'Himachal Pradesh',
  '03': 'Punjab',
  '04': 'Chandigarh',
  '05': 'Uttarakhand',
  '06': 'Haryana',
  '07': 'Delhi',
  '08': 'Rajasthan',
  '09': 'Uttar Pradesh',
  '10': 'Bihar',
  '11': 'Sikkim',
  '12': 'Arunachal Pradesh',
  '13': 'Nagaland',
  '14': 'Manipur',
  '15': 'Mizoram',
  '16': 'Tripura',
  '17': 'Meghalaya',
  '18': 'Assam',
  '19': 'West Bengal',
  '20': 'Jharkhand',
  '21': 'Odisha',
  '22': 'Chhattisgarh',
  '23': 'Madhya Pradesh',
  '24': 'Gujarat',
  '25': 'Daman & Diu',
  '26': 'Dadra & Nagar Haveli and Daman & Diu',
  '27': 'Maharashtra',
  '28': 'Andhra Pradesh',
  '29': 'Karnataka',
  '30': 'Goa',
  '31': 'Lakshadweep',
  '32': 'Kerala',
  '33': 'Tamil Nadu',
  '34': 'Puducherry',
  '35': 'Andaman & Nicobar Islands',
  '36': 'Telangana',
  '37': 'Andhra Pradesh (New)',
  '38': 'Ladakh',
  '97': 'Other Territory',
};

/// Extracts the 2-digit state code from a 15-character GSTIN.
///
/// Returns `null` if the GSTIN is invalid.
String? extractStateCode(String? gstin) {
  if (gstin == null || gstin.length < 2) return null;
  final code = gstin.substring(0, 2);
  if (kStateCodes.containsKey(code)) return code;
  return null;
}

/// Returns the state name for a given state code.
String? stateNameFromCode(String? code) {
  if (code == null) return null;
  return kStateCodes[code];
}
