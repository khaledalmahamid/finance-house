import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';

/// Maps top-up option data between JSON and the domain entity.
class TopUpOptionModel extends TopUpOption {
  const TopUpOptionModel({
    required super.id,
    required super.label,
    required super.amountFils,
  });

  factory TopUpOptionModel.fromJson(Map<String, dynamic> json) {
    return TopUpOptionModel(
      id: json['id'] as String,
      label: json['label'] as String,
      amountFils: json['amount_fils'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'amount_fils': amountFils,
  };
}
