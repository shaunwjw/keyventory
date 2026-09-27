import 'package:drift/drift.dart';

class Components extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get manufacturer => text()();
  TextColumn get category => text()(); // pcb, switch, keycap
  TextColumn get ownershipStatus =>
      text().withDefault(const Constant('user-owned'))(); // or catalogue
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ComponentSpecs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get componentId =>
      integer().references(Components, #id, onDelete: KeyAction.cascade)();
  TextColumn get specKey => text()();   // such as stem_type
  TextColumn get specValue => text()(); // such as MX
}

class Builds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get status => text().withDefault(const Constant('planned'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class BuildComponents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get buildId =>
      integer().references(Builds, #id, onDelete: KeyAction.cascade)();
  IntColumn get componentId =>
      integer().references(Components, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get assignedAt => dateTime().withDefault(currentDateAndTime)();
}

class CompatibilityRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get categoryA => text()();
  TextColumn get categoryB => text()();
  TextColumn get specKeyA => text()();
  TextColumn get specKeyB => text()();
  TextColumn get operator => text()(); // 'equals', 'contains'
}