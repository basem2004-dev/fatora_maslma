import 'customer_model.dart';
import 'transaction_type.dart';

class VoiceTransaction {
  const VoiceTransaction({
    required this.customer,
    required this.type,
    required this.amount,
  });

  final CustomerModel customer;
  final TransactionType type;
  final String amount;
}

typedef VoiceResult = ({VoiceTransaction draft, bool confirmed});
