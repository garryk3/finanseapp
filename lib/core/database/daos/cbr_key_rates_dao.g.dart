// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cbr_key_rates_dao.dart';

// ignore_for_file: type=lint
mixin _$CbrKeyRatesDaoMixin on DatabaseAccessor<AppDatabase> {
  $CbrKeyRatesTable get cbrKeyRates => attachedDatabase.cbrKeyRates;
  CbrKeyRatesDaoManager get managers => CbrKeyRatesDaoManager(this);
}

class CbrKeyRatesDaoManager {
  final _$CbrKeyRatesDaoMixin _db;
  CbrKeyRatesDaoManager(this._db);
  $$CbrKeyRatesTableTableManager get cbrKeyRates =>
      $$CbrKeyRatesTableTableManager(_db.attachedDatabase, _db.cbrKeyRates);
}
