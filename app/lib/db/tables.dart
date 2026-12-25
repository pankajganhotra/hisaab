import 'package:drift/drift.dart';

class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get relation => text().withDefault(const Constant('self'))();
  TextColumn get panMasked => text().nullable()();
}

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  // folio | demat | bank | loan | deposit | retirement | physical
  TextColumn get kind => text()();
  TextColumn get provider => text().withDefault(const Constant(''))();
  TextColumn get refMasked => text().nullable()();
}

class Instruments extends Table {
  IntColumn get id => integer().autoIncrement()();
  // mf | stock | etf | fd | rd | epf | ppf | nps | gold | property | cash | other
  TextColumn get kind => text()();
  TextColumn get isin => text().nullable()();
  TextColumn get amfiCode => text().nullable()();
  TextColumn get name => text()();
  TextColumn get category => text().nullable()();
  BoolColumn get isDirect => boolean().nullable()();
}

class Holdings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get instrumentId => integer().references(Instruments, #id)();
  IntColumn get unitsMilli => integer().nullable()();
  IntColumn get manualValuePaise => integer().nullable()();
  DateTimeColumn get openedOn => dateTime()();
}

class Prices extends Table {
  IntColumn get instrumentId => integer().references(Instruments, #id)();
  DateTimeColumn get date => dateTime()();
  IntColumn get valuePaise => integer()();
  TextColumn get source => text()(); // amfi | cas | manual

  @override
  Set<Column> get primaryKey => {instrumentId, date};
}

class Liabilities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  TextColumn get kind => text()(); // home | car | personal | card | other
  TextColumn get name => text().withDefault(const Constant(''))();
  IntColumn get principalPaise => integer()();
  IntColumn get rateBp => integer()();
  IntColumn get emiPaise => integer()();
  DateTimeColumn get startOn => dateTime()();
  IntColumn get tenureMonths => integer()();
  IntColumn get manualOutstandingPaise => integer().nullable()();
}

class Recurrings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  TextColumn get kind => text()(); // sip | emi | premium | rd | rent | other
  IntColumn get amountPaise => integer()();
  TextColumn get every => text()(); // month | quarter | year
  IntColumn get day => integer()();
  IntColumn get instrumentId =>
      integer().nullable().references(Instruments, #id)();
  IntColumn get liabilityId =>
      integer().nullable().references(Liabilities, #id)();
}

class Snapshots extends Table {
  TextColumn get month => text()(); // 2026-03
  IntColumn get memberId => integer().references(Members, #id)();
  IntColumn get assetsPaise => integer()();
  IntColumn get liabilitiesPaise => integer()();
  TextColumn get byClassJson => text()();

  @override
  Set<Column> get primaryKey => {month, memberId};
}

/// The latest imported CAS, kept as checked JSON. One row; a new import replaces it.
@DataClassName('CasRow')
class CasStatements extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get importedOn => dateTime()();
  TextColumn get json => text()();
}
