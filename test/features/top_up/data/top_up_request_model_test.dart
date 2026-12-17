import 'package:finance_house/features/top_up/data/models/top_up_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes a predefined option id when present', () {
    final request = const TopUpRequestModel(
      beneficiaryId: 'beneficiary-1',
      amountFils: 5000,
      optionId: 'top-up-5000',
    );

    expect(request.toJson(), {
      'beneficiary_id': 'beneficiary-1',
      'amount_fils': 5000,
      'option_id': 'top-up-5000',
    });
  });

  test('omits option id for a custom amount', () {
    final request = const TopUpRequestModel(
      beneficiaryId: 'beneficiary-1',
      amountFils: 1200,
    );

    expect(request.toJson(), {
      'beneficiary_id': 'beneficiary-1',
      'amount_fils': 1200,
    });
  });
}
