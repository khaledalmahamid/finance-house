import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_beneficiaries_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Connects the wallet beneficiary preview to its shared BLoC.
class WalletBeneficiariesSection extends StatelessWidget {
  final VoidCallback onViewAll;
  final VoidCallback onAddBeneficiary;

  const WalletBeneficiariesSection({
    required this.onViewAll,
    required this.onAddBeneficiary,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
      buildWhen: (previous, current) =>
          previous.beneficiaries != current.beneficiaries ||
          previous.loadStatus != current.loadStatus,
      builder: (context, state) => WalletBeneficiariesWidget(
        beneficiaries: state.beneficiaries,
        onViewAll: onViewAll,
        onAddBeneficiary: onAddBeneficiary,
      ),
    );
  }
}
