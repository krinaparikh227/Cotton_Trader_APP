/// Party data model (domain layer).
class PartyModel {
  final String id;
  final String name;
  final String? gstin;
  final String? phone;
  final String? email;
  final String partyType;
  final String? address;
  final String? stateCode;
  final String? city;
  final double openingBalance;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PartyModel({
    required this.id,
    required this.name,
    this.gstin,
    this.phone,
    this.email,
    this.partyType = 'both',
    this.address,
    this.stateCode,
    this.city,
    this.openingBalance = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });
}
