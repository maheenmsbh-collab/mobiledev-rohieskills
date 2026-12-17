
class TransactionModel {
  String id;
  String title;
  double amount;
  String category;
  DateTime date;
  String type;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
  });
  String get dateText => "${date.day}/${date.month}/${date.year}";
}