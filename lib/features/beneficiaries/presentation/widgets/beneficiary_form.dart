import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/app_validator.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Collects and validates beneficiary form input.
class BeneficiaryForm extends StatefulWidget {
  final bool isSubmitting;
  final bool isAtCapacity;
  final String? submissionError;
  final ValueChanged<Beneficiary> onSubmit;

  const BeneficiaryForm({
    super.key,
    required this.isSubmitting,
    required this.isAtCapacity,
    required this.onSubmit,
    this.submissionError,
  });

  @override
  State<BeneficiaryForm> createState() => _BeneficiaryFormState();
}

/// Manages beneficiary form controllers and local state.
class _BeneficiaryFormState extends State<BeneficiaryForm> {
  final _nicknameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _nicknameController.addListener(_onChanged);
    _phoneController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _nicknameController
      ..removeListener(_onChanged)
      ..dispose();
    _phoneController
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nicknameError = _nicknameError;
    final phoneError = _phoneError;
    final isValid = nicknameError == null && phoneError == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Nickname', style: Theme.of(context).textTheme.labelLarge),
            Text(
              'Required',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            TextField(
              controller: _nicknameController,
              textAlignVertical: TextAlignVertical.center,
              maxLength: 20,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              decoration: InputDecoration(
                hintText: 'e.g. Mum, Sarah',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                counterText: '',
                errorText: _submitted || _nicknameController.text.isNotEmpty
                    ? nicknameError
                    : null,
              ),
              textInputAction: TextInputAction.next,
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 13),
                    child: Text(
                      '${_nicknameController.text.length}/20',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Choose a name up to 20 characters.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        Text(
          'UAE mobile number',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 13, right: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🇦🇪'),
                  const SizedBox(width: 5),
                  Text(
                    '+971',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.primaryDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            hintText: '50 123 4567',
            errorText: _submitted || _phoneController.text.isNotEmpty
                ? phoneError
                : null,
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(isValid),
        ),
        const SizedBox(height: 4),
        Text(
          'Use a 9-digit UAE mobile number.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
        if (widget.submissionError != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.submissionError!,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.danger),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          height: 48,
          child: CustomButtonWidget(
            label: 'Save beneficiary',
            isLoading: widget.isSubmitting,
            onPressed: isValid && !widget.isAtCapacity && !widget.isSubmitting
                ? () => _submit(true)
                : null,
          ),
        ),
      ],
    );
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _submit(bool isValid) {
    setState(() => _submitted = true);
    if (!isValid || widget.isAtCapacity || widget.isSubmitting) {
      return;
    }
    final phone = _phoneController.text.toNormalizedUaePhone();
    if (phone == null) {
      return;
    }
    widget.onSubmit(
      Beneficiary(
        id: '',
        name: _nicknameController.text.trim(),
        phoneNumber: phone,
      ),
    );
  }

  String? get _nicknameError {
    return AppValidator.required(
          _nicknameController.text,
          message: 'Nickname is required.',
        ) ??
        AppValidator.maxLength(
          _nicknameController.text.trim(),
          20,
          message: 'Nickname must be 20 characters or fewer.',
        );
  }

  String? get _phoneError => AppValidator.uaeMobile(_phoneController.text);
}
