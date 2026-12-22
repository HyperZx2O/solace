// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signup_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SignupRequestRoleEnum _$signupRequestRoleEnum_patient =
    const SignupRequestRoleEnum._('patient');
const SignupRequestRoleEnum _$signupRequestRoleEnum_therapist =
    const SignupRequestRoleEnum._('therapist');

SignupRequestRoleEnum _$signupRequestRoleEnumValueOf(String name) {
  switch (name) {
    case 'patient':
      return _$signupRequestRoleEnum_patient;
    case 'therapist':
      return _$signupRequestRoleEnum_therapist;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SignupRequestRoleEnum> _$signupRequestRoleEnumValues =
    BuiltSet<SignupRequestRoleEnum>(const <SignupRequestRoleEnum>[
  _$signupRequestRoleEnum_patient,
  _$signupRequestRoleEnum_therapist,
]);

Serializer<SignupRequestRoleEnum> _$signupRequestRoleEnumSerializer =
    _$SignupRequestRoleEnumSerializer();

class _$SignupRequestRoleEnumSerializer
    implements PrimitiveSerializer<SignupRequestRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'patient': 'patient',
    'therapist': 'therapist',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'patient': 'patient',
    'therapist': 'therapist',
  };

  @override
  final Iterable<Type> types = const <Type>[SignupRequestRoleEnum];
  @override
  final String wireName = 'SignupRequestRoleEnum';

  @override
  Object serialize(Serializers serializers, SignupRequestRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SignupRequestRoleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SignupRequestRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SignupRequest extends SignupRequest {
  @override
  final String email;
  @override
  final String password;
  @override
  final bool ageConfirmed;
  @override
  final SignupRequestRoleEnum? role;
  @override
  final String? appVersion;

  factory _$SignupRequest([void Function(SignupRequestBuilder)? updates]) =>
      (SignupRequestBuilder()..update(updates))._build();

  _$SignupRequest._(
      {required this.email,
      required this.password,
      required this.ageConfirmed,
      this.role,
      this.appVersion})
      : super._();
  @override
  SignupRequest rebuild(void Function(SignupRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SignupRequestBuilder toBuilder() => SignupRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SignupRequest &&
        email == other.email &&
        password == other.password &&
        ageConfirmed == other.ageConfirmed &&
        role == other.role &&
        appVersion == other.appVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, ageConfirmed.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, appVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SignupRequest')
          ..add('email', email)
          ..add('password', password)
          ..add('ageConfirmed', ageConfirmed)
          ..add('role', role)
          ..add('appVersion', appVersion))
        .toString();
  }
}

class SignupRequestBuilder
    implements Builder<SignupRequest, SignupRequestBuilder> {
  _$SignupRequest? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  bool? _ageConfirmed;
  bool? get ageConfirmed => _$this._ageConfirmed;
  set ageConfirmed(bool? ageConfirmed) => _$this._ageConfirmed = ageConfirmed;

  SignupRequestRoleEnum? _role;
  SignupRequestRoleEnum? get role => _$this._role;
  set role(SignupRequestRoleEnum? role) => _$this._role = role;

  String? _appVersion;
  String? get appVersion => _$this._appVersion;
  set appVersion(String? appVersion) => _$this._appVersion = appVersion;

  SignupRequestBuilder() {
    SignupRequest._defaults(this);
  }

  SignupRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _password = $v.password;
      _ageConfirmed = $v.ageConfirmed;
      _role = $v.role;
      _appVersion = $v.appVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SignupRequest other) {
    _$v = other as _$SignupRequest;
  }

  @override
  void update(void Function(SignupRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SignupRequest build() => _build();

  _$SignupRequest _build() {
    final _$result = _$v ??
        _$SignupRequest._(
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'SignupRequest', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'SignupRequest', 'password'),
          ageConfirmed: BuiltValueNullFieldError.checkNotNull(
              ageConfirmed, r'SignupRequest', 'ageConfirmed'),
          role: role,
          appVersion: appVersion,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
