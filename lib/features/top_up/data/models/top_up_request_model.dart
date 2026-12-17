/// Represents the JSON request for a top-up.
class TopUpRequestModel {
  final String beneficiaryId;
  final int amountFils;
  final String? optionId;

  const TopUpRequestModel({
    required this.beneficiaryId,
    required this.amountFils,
    this.optionId,
  });

  Map<String, dynamic> toJson() => {
    'beneficiary_id': beneficiaryId,
    'amount_fils': amountFils,
    if (optionId != null) 'option_id': optionId,
  };
}
