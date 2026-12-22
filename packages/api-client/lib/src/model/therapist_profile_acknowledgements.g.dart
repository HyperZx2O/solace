// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'therapist_profile_acknowledgements.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TherapistProfileAcknowledgements
    extends TherapistProfileAcknowledgements {
  @override
  final bool? dsa;
  @override
  final bool? crisisResponsibilities;
  @override
  final bool? emergencyStatement;

  factory _$TherapistProfileAcknowledgements(
          [void Function(TherapistProfileAcknowledgementsBuilder)? updates]) =>
      (TherapistProfileAcknowledgementsBuilder()..update(updates))._build();

  _$TherapistProfileAcknowledgements._(
      {this.dsa, this.crisisResponsibilities, this.emergencyStatement})
      : super._();
  @override
  TherapistProfileAcknowledgements rebuild(
          void Function(TherapistProfileAcknowledgementsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TherapistProfileAcknowledgementsBuilder toBuilder() =>
      TherapistProfileAcknowledgementsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TherapistProfileAcknowledgements &&
        dsa == other.dsa &&
        crisisResponsibilities == other.crisisResponsibilities &&
        emergencyStatement == other.emergencyStatement;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dsa.hashCode);
    _$hash = $jc(_$hash, crisisResponsibilities.hashCode);
    _$hash = $jc(_$hash, emergencyStatement.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TherapistProfileAcknowledgements')
          ..add('dsa', dsa)
          ..add('crisisResponsibilities', crisisResponsibilities)
          ..add('emergencyStatement', emergencyStatement))
        .toString();
  }
}

class TherapistProfileAcknowledgementsBuilder
    implements
        Builder<TherapistProfileAcknowledgements,
            TherapistProfileAcknowledgementsBuilder> {
  _$TherapistProfileAcknowledgements? _$v;

  bool? _dsa;
  bool? get dsa => _$this._dsa;
  set dsa(bool? dsa) => _$this._dsa = dsa;

  bool? _crisisResponsibilities;
  bool? get crisisResponsibilities => _$this._crisisResponsibilities;
  set crisisResponsibilities(bool? crisisResponsibilities) =>
      _$this._crisisResponsibilities = crisisResponsibilities;

  bool? _emergencyStatement;
  bool? get emergencyStatement => _$this._emergencyStatement;
  set emergencyStatement(bool? emergencyStatement) =>
      _$this._emergencyStatement = emergencyStatement;

  TherapistProfileAcknowledgementsBuilder() {
    TherapistProfileAcknowledgements._defaults(this);
  }

  TherapistProfileAcknowledgementsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dsa = $v.dsa;
      _crisisResponsibilities = $v.crisisResponsibilities;
      _emergencyStatement = $v.emergencyStatement;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TherapistProfileAcknowledgements other) {
    _$v = other as _$TherapistProfileAcknowledgements;
  }

  @override
  void update(void Function(TherapistProfileAcknowledgementsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TherapistProfileAcknowledgements build() => _build();

  _$TherapistProfileAcknowledgements _build() {
    final _$result = _$v ??
        _$TherapistProfileAcknowledgements._(
          dsa: dsa,
          crisisResponsibilities: crisisResponsibilities,
          emergencyStatement: emergencyStatement,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
