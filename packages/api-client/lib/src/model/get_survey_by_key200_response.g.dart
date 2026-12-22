// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_survey_by_key200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GetSurveyByKey200ResponseSuccessEnum
    _$getSurveyByKey200ResponseSuccessEnum_true_ =
    const GetSurveyByKey200ResponseSuccessEnum._('true_');

GetSurveyByKey200ResponseSuccessEnum
    _$getSurveyByKey200ResponseSuccessEnumValueOf(String name) {
  switch (name) {
    case 'true_':
      return _$getSurveyByKey200ResponseSuccessEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GetSurveyByKey200ResponseSuccessEnum>
    _$getSurveyByKey200ResponseSuccessEnumValues = BuiltSet<
        GetSurveyByKey200ResponseSuccessEnum>(const <GetSurveyByKey200ResponseSuccessEnum>[
  _$getSurveyByKey200ResponseSuccessEnum_true_,
]);

Serializer<GetSurveyByKey200ResponseSuccessEnum>
    _$getSurveyByKey200ResponseSuccessEnumSerializer =
    _$GetSurveyByKey200ResponseSuccessEnumSerializer();

class _$GetSurveyByKey200ResponseSuccessEnumSerializer
    implements PrimitiveSerializer<GetSurveyByKey200ResponseSuccessEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[
    GetSurveyByKey200ResponseSuccessEnum
  ];
  @override
  final String wireName = 'GetSurveyByKey200ResponseSuccessEnum';

  @override
  Object serialize(
          Serializers serializers, GetSurveyByKey200ResponseSuccessEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GetSurveyByKey200ResponseSuccessEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GetSurveyByKey200ResponseSuccessEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GetSurveyByKey200Response extends GetSurveyByKey200Response {
  @override
  final SuccessEnvelopeSuccessEnum success;
  @override
  final JsonObject? data;
  @override
  final DateTime timestamp;
  @override
  final JsonObject? error;

  factory _$GetSurveyByKey200Response(
          [void Function(GetSurveyByKey200ResponseBuilder)? updates]) =>
      (GetSurveyByKey200ResponseBuilder()..update(updates))._build();

  _$GetSurveyByKey200Response._(
      {required this.success, this.data, required this.timestamp, this.error})
      : super._();
  @override
  GetSurveyByKey200Response rebuild(
          void Function(GetSurveyByKey200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GetSurveyByKey200ResponseBuilder toBuilder() =>
      GetSurveyByKey200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GetSurveyByKey200Response &&
        success == other.success &&
        data == other.data &&
        timestamp == other.timestamp &&
        error == other.error;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, success.hashCode);
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jc(_$hash, timestamp.hashCode);
    _$hash = $jc(_$hash, error.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GetSurveyByKey200Response')
          ..add('success', success)
          ..add('data', data)
          ..add('timestamp', timestamp)
          ..add('error', error))
        .toString();
  }
}

class GetSurveyByKey200ResponseBuilder
    implements
        Builder<GetSurveyByKey200Response, GetSurveyByKey200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$GetSurveyByKey200Response? _$v;

  SuccessEnvelopeSuccessEnum? _success;
  SuccessEnvelopeSuccessEnum? get success => _$this._success;
  set success(covariant SuccessEnvelopeSuccessEnum? success) =>
      _$this._success = success;

  JsonObject? _data;
  JsonObject? get data => _$this._data;
  set data(covariant JsonObject? data) => _$this._data = data;

  DateTime? _timestamp;
  DateTime? get timestamp => _$this._timestamp;
  set timestamp(covariant DateTime? timestamp) => _$this._timestamp = timestamp;

  JsonObject? _error;
  JsonObject? get error => _$this._error;
  set error(covariant JsonObject? error) => _$this._error = error;

  GetSurveyByKey200ResponseBuilder() {
    GetSurveyByKey200Response._defaults(this);
  }

  GetSurveyByKey200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _success = $v.success;
      _data = $v.data;
      _timestamp = $v.timestamp;
      _error = $v.error;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant GetSurveyByKey200Response other) {
    _$v = other as _$GetSurveyByKey200Response;
  }

  @override
  void update(void Function(GetSurveyByKey200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GetSurveyByKey200Response build() => _build();

  _$GetSurveyByKey200Response _build() {
    final _$result = _$v ??
        _$GetSurveyByKey200Response._(
          success: BuiltValueNullFieldError.checkNotNull(
              success, r'GetSurveyByKey200Response', 'success'),
          data: data,
          timestamp: BuiltValueNullFieldError.checkNotNull(
              timestamp, r'GetSurveyByKey200Response', 'timestamp'),
          error: error,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
