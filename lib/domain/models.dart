enum IdentityStatus { notStarted, inReview, verified }

enum WalletStatus { notAdded, inAppleWallet, inGoogleWallet }

enum ActivityStatus { pending, paid, failed, cancelled }

enum ActivityKind { transfer, wallet }

enum DocumentType { passport, nationalId, licence }

enum LivenessStepType {
  lookStraight,
  blink,
  turnLeft,
  turnRight,
  smile,
}

class Customer {
  const Customer({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.initials,
    required this.maskedPhone,
    required this.identityStatus,
  });

  final String id;
  final String fullName;
  final String firstName;
  final String initials;
  final String maskedPhone;
  final IdentityStatus identityStatus;

  Customer copyWith({IdentityStatus? identityStatus}) {
    return Customer(
      id: id,
      fullName: fullName,
      firstName: firstName,
      initials: initials,
      maskedPhone: maskedPhone,
      identityStatus: identityStatus ?? this.identityStatus,
    );
  }
}

class Balance {
  const Balance({
    required this.currency,
    required this.amount,
    required this.updatedLabel,
  });

  final String currency;
  final double amount;
  final String updatedLabel;
}

class WiremitCard {
  const WiremitCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    required this.cardholderName,
    required this.isFrozen,
    required this.contactlessEnabled,
    required this.onlinePaymentsEnabled,
    required this.walletStatus,
    required this.isEligibleForWallet,
  });

  final String id;
  final String brand;
  final String last4;
  final String expiry;
  final String cardholderName;
  final bool isFrozen;
  final bool contactlessEnabled;
  final bool onlinePaymentsEnabled;
  final WalletStatus walletStatus;
  final bool isEligibleForWallet;

  bool get isInWallet => walletStatus != WalletStatus.notAdded;

  WiremitCard copyWith({
    bool? isFrozen,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    WalletStatus? walletStatus,
    bool? isEligibleForWallet,
  }) {
    return WiremitCard(
      id: id,
      brand: brand,
      last4: last4,
      expiry: expiry,
      cardholderName: cardholderName,
      isFrozen: isFrozen ?? this.isFrozen,
      contactlessEnabled: contactlessEnabled ?? this.contactlessEnabled,
      onlinePaymentsEnabled:
          onlinePaymentsEnabled ?? this.onlinePaymentsEnabled,
      walletStatus: walletStatus ?? this.walletStatus,
      isEligibleForWallet: isEligibleForWallet ?? this.isEligibleForWallet,
    );
  }
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.recipientName,
    required this.initials,
    required this.timestampLabel,
    required this.currency,
    required this.amount,
    required this.status,
    this.kind = ActivityKind.transfer,
  });

  final String id;
  final String recipientName;
  final String initials;
  final String timestampLabel;
  final String currency;
  final double amount;
  final ActivityStatus status;
  final ActivityKind kind;
}

class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activities,
  });

  final Customer customer;
  final Balance balance;
  final WiremitCard card;
  final List<ActivityItem> activities;

  DashboardData copyWith({
    Customer? customer,
    Balance? balance,
    WiremitCard? card,
    List<ActivityItem>? activities,
  }) {
    return DashboardData(
      customer: customer ?? this.customer,
      balance: balance ?? this.balance,
      card: card ?? this.card,
      activities: activities ?? this.activities,
    );
  }
}
