// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_survey_responses200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubmitSurveyResponses200ResponseSuccessEnum
    _$submitSurveyResponses200ResponseSuccessEnum_true_ =
    const SubmitSurveyResponses200ResponseSuccessEnum._('true_');

SubmitSurveyResponses200ResponseSuccessEnum
    _$submitSurveyResponses200ResponseSuccessEnumValueOf(String name) {
  switch (name) {
    case 'true_':
      return _$submitSurveyResponses200ResponseSuccessEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubmitSurveyResponses200ResponseSuccessEnum>
    _$submitSurveyResponses200ResponseSuccessEnumValues = BuiltSet<
        SubmitSurveyResponses200ResponseSuccessEnum>(const <SubmitSurveyResponses200ResponseSuccessEnum>[
  _$submitSurveyResponses200ResponseSuccessEnum_true_,
]);

Serializer<SubmitSurveyResponses200ResponseSuccessEnum>
    _$submitSurveyResponses200ResponseSuccessEnumSerializer =
    _$SubmitSurveyResponses200ResponseSuccessEnumSerializer();

class _$SubmitSurveyResponses200ResponseSuccessEnumSerializer
    implements
        PrimitiveSerializer<SubmitSurveyResponses200ResponseSuccessEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[
    SubmitSurveyResponses200ResponseSuccessEnum
  ];
  @override
  final String wireName = 'SubmitSurveyResponses200ResponseSuccessEnum';

  @override
  Object serialize(Serializers serializers,
          SubmitSurveyResponses200ResponseSuccessEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SubmitSurveyResponses200ResponseSuccessEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SubmitSurveyResponses200ResponseSuccessEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SubmitSurveyResponses200Response
    extends SubmitSurveyResponses200Response {
  @override
  final SuccessEnvelopeSuccessEnum success;
  @override
  final JsonObject? data;
  @override
  final DateTime timestamp;
  @override
  final JsonObject? error;

  factory _$SubmitSurveyResponses200Response(
          [void Function(SubmitSurveyResponses200ResponseBuilder)? updates]) =>
      (SubmitSurveyResponses200ResponseBuilder()..update(updates))._build();

  _$SubmitSurveyResponses200Response._(
      {required this.success, this.data, required this.timestamp, this.error})
      : super._();
  @override
  SubmitSurveyResponses200Response rebuild(
          void Function(SubmitSurveyResponses200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubmitSurveyResponses200ResponseBuilder toBuilder() =>
      SubmitSurveyResponses200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubmitSurveyResponses200Response &&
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
    return (newBuiltValueToStringHelper(r'SubmitSurveyResponses200Response')
          ..add('success', success)
          ..add('data', data)
          ..add('timestamp', timestamp)
          ..add('error', error))
        .toString();
  }
}

class SubmitSurveyResponses200ResponseBuilder
    implements
        Builder<SubmitSurveyResponses200Response,
            SubmitSurveyResponses200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$SubmitSurveyResponses200Response? _$v;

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

  SubmitSurveyResponses200ResponseBuilder() {
    SubmitSurveyResponses200Response._defaults(this);
  }

  SubmitSurveyResponses200ResponseBuilder get _$this {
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
  void replace(covariant SubmitSurveyResponses200Response other) {
    _$v = other as _$SubmitSurveyResponses200Response;
  }

  @override
  void update(void Function(SubmitSurveyResponses200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubmitSurveyResponses200Response build() => _build();

  _$SubmitSurveyResponses200Response _build() {
    final _$result = _$v ??
        _$SubmitSurveyResponses200Response._(
          success: BuiltValueNullFieldError.checkNotNull(
              success, r'SubmitSurveyResponses200Response', 'success'),
          data: data,
          timestamp: BuiltValueNullFieldError.checkNotNull(
              timestamp, r'SubmitSurveyResponses200Response', 'timestamp'),
          error: error,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
