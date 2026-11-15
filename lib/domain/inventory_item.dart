import '../data/app_database.dart';

class InventoryItem {
  final Component component;
  final int used; // units assigned across all builds

  const InventoryItem(this.component, this.used);

  int get total => component.quantity;
  int get remaining => total - used;
  bool get isAvailable => remaining > 0;
}