import 'package:drift/drift.dart';

class Components extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get manufacturer => text()();
  TextColumn get category => text()(); // pcb, switch, keycap
  TextColumn get ownershipStatus =>
      text().withDefault(const Constant('user-owned'))(); // or catalogue
  IntColumn get quantity => integer().withDefault(const Constant(1))();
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
  IntColumn get quantity => integer().withDefault(const Constant(1))();
}

class CompatibilityRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get categoryA => text()();
  TextColumn get categoryB => text()();
  TextColumn get specKeyA => text()();
  TextColumn get specKeyB => text()();
  TextColumn get operator => text()(); // 'equals', 'contains'
  TextColumn get skipIfPresent => text().nullable()();
    // rule only applies when part a has this value for specKeyA
  TextColumn get onlyWhenValueA => text().nullable()();
  // instead of matching a to b, part b must have exactly this value for specKeyB
  TextColumn get requiredValueB => text().nullable()();
}

// options the user adds through "others". fieldId is the config id of the
// dropdown ('layout', or 'Keycap.material' for the per-category ones).
class SpecOptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fieldId => text()();
  TextColumn get value => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {fieldId, value},
      ];
}

// categories the user made, parts store the name in their category column
class CustomCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
}

// a manual check the user confirmed, tied to the two assignments it is about
// assignmentA is always the smaller id so a pair is only stored one way
class ManualConfirmations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get assignmentA =>
      integer().references(BuildComponents, #id, onDelete: KeyAction.cascade)();
  IntColumn get assignmentB =>
      integer().references(BuildComponents, #id, onDelete: KeyAction.cascade)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {assignmentA, assignmentB},
      ];
}