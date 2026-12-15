import '../../domain/models.dart';

class DashboardDto {
  DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.featuredActivity,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    final activityList = (json['featuredActivity'] as List<dynamic>? ?? [])
        .map((e) => ActivityItemDto.fromJson(e as Map<String, dynamic>))
        .toList();

    return DashboardDto(
      customer: CustomerDto.fromJson(json['customer'] as Map<String, dynamic>),
      balance: BalanceDto.fromJson(json['balance'] as Map<String, dynamic>),
      card: CardDto.fromJson(json['card'] as Map<String, dynamic>),
      featuredActivity: activityList,
    );
  }

  final CustomerDto customer;
  final BalanceDto balance;
  final CardDto card;
  final List<ActivityItemDto> featuredActivity;
}

class CustomerDto {
  CustomerDto({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.initials,
    required this.maskedPhone,
    required this.identityStatus,
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) {
    return CustomerDto(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      firstName: json['firstName'] as String,
      initials: json['initials'] as String,
      maskedPhone: json['maskedPhone'] as String,
      identityStatus: json['identityStatus'] as String,
    );
  }

  final String id;
  final String fullName;
  final String firstName;
  final String initials;
  final String maskedPhone;
  final String identityStatus;

  Customer toDomain() {
    return Customer(
      id: id,
      fullName: fullName,
      firstName: firstName,
      initials: initials,
      maskedPhone: maskedPhone,
      identityStatus: switch (identityStatus) {
        'inReview' => IdentityStatus.inReview,
        'verified' => IdentityStatus.verified,
        _ => IdentityStatus.notStarted,
      },
    );
  }
}

class BalanceDto {
  BalanceDto({
    required this.currency,
    required this.amount,
    required this.updatedLabel,
  });

  factory BalanceDto.fromJson(Map<String, dynamic> json) {
    return BalanceDto(
      currency: json['currency'] as String,
      amount: (json['amount'] as num).toDouble(),
      updatedLabel: json['updatedLabel'] as String,
    );
  }

  final String currency;
  final double amount;
  final String updatedLabel;

  Balance toDomain() => Balance(
        currency: currency,
        amount: amount,
        updatedLabel: updatedLabel,
      );
}

class CardDto {
  CardDto({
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

  factory CardDto.fromJson(Map<String, dynamic> json) {
    return CardDto(
      id: json['id'] as String,
      brand: json['brand'] as String,
      last4: json['last4'] as String,
      expiry: json['expiry'] as String,
      cardholderName: json['cardholderName'] as String,
      isFrozen: json['isFrozen'] as bool,
      contactlessEnabled: json['contactlessEnabled'] as bool,
      onlinePaymentsEnabled: json['onlinePaymentsEnabled'] as bool,
      walletStatus: json['walletStatus'] as String,
      isEligibleForWallet: json['isEligibleForWallet'] as bool,
    );
  }

  final String id;
  final String brand;
  final String last4;
  final String expiry;
  final String cardholderName;
  final bool isFrozen;
  final bool contactlessEnabled;
  final bool onlinePaymentsEnabled;
  final String walletStatus;
  final bool isEligibleForWallet;

  WiremitCard toDomain() {
    return WiremitCard(
      id: id,
      brand: brand,
      last4: last4,
      expiry: expiry,
      cardholderName: cardholderName,
      isFrozen: isFrozen,
      contactlessEnabled: contactlessEnabled,
      onlinePaymentsEnabled: onlinePaymentsEnabled,
      walletStatus: switch (walletStatus) {
        'inAppleWallet' => WalletStatus.inAppleWallet,
        'inGoogleWallet' => WalletStatus.inGoogleWallet,
        _ => WalletStatus.notAdded,
      },
      isEligibleForWallet: isEligibleForWallet,
    );
  }
}

class ActivityItemDto {
  ActivityItemDto({
    required this.id,
    required this.recipientName,
    required this.initials,
    required this.timestampLabel,
    required this.currency,
    required this.amount,
    required this.status,
  });

  factory ActivityItemDto.fromJson(Map<String, dynamic> json) {
    return ActivityItemDto(
      id: json['id'] as String,
      recipientName: json['recipientName'] as String,
      initials: json['initials'] as String,
      timestampLabel: json['timestampLabel'] as String,
      currency: json['currency'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
    );
  }

  final String id;
  final String recipientName;
  final String initials;
  final String timestampLabel;
  final String currency;
  final double amount;
  final String status;

  ActivityItem toDomain() {
    return ActivityItem(
      id: id,
      recipientName: recipientName,
      initials: initials,
      timestampLabel: timestampLabel,
      currency: currency,
      amount: amount,
      status: switch (status) {
        'paid' => ActivityStatus.paid,
        'failed' => ActivityStatus.failed,
        'cancelled' => ActivityStatus.cancelled,
        _ => ActivityStatus.pending,
      },
    );
  }
}
