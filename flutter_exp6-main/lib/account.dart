class Account {
  int? id;
  String accountHolder;
  double balance;

  Account({this.id, required this.accountHolder, required this.balance});

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      accountHolder: map['accountHolder'],
      balance: map['balance'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'accountHolder': accountHolder,
      'balance': balance,
    };
  }
}
