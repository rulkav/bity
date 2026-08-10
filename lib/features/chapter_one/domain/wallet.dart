class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.amount,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final int amount;
  final String reason;
  final DateTime createdAt;
}

class Wallet {
  Wallet({this._balance = 0, Set<String>? processedEvents})
    : _processedEvents = processedEvents ?? <String>{};

  int _balance;
  final Set<String> _processedEvents;

  int get balance => _balance;
  Set<String> get processedEvents => Set<String>.unmodifiable(_processedEvents);

  bool grant({required String eventId, required int amount}) {
    if (_processedEvents.contains(eventId)) {
      return false;
    }
    _processedEvents.add(eventId);
    _balance += amount;
    return true;
  }

  bool purchase({required String eventId, required int cost}) {
    if (_processedEvents.contains(eventId) || cost > _balance) {
      return false;
    }
    _processedEvents.add(eventId);
    _balance -= cost;
    return true;
  }
}
