class AddressModel {
  final String id;
  final String label; // e.g., 'Home', 'Work'
  final String name;
  final String address;
  final String city;
  final String phoneNumber;

  AddressModel({
    required this.id,
    required this.label,
    required this.name,
    required this.address,
    required this.city,
    required this.phoneNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'name': name,
      'address': address,
      'city': city,
      'phoneNumber': phoneNumber,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }
}

class PaymentMethodModel {
  final String id;
  final String type; // e.g., 'Visa', 'Mastercard'
  final String cardNumber;
  final String expiryDate;
  final String cardHolder;

  PaymentMethodModel({
    required this.id,
    required this.type,
    required this.cardNumber,
    required this.expiryDate,
    required this.cardHolder,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'cardNumber': cardNumber,
      'expiryDate': expiryDate,
      'cardHolder': cardHolder,
    };
  }

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map) {
    return PaymentMethodModel(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      cardNumber: map['cardNumber'] ?? '',
      expiryDate: map['expiryDate'] ?? '',
      cardHolder: map['cardHolder'] ?? '',
    );
  }
}
