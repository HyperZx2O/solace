// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_task_history200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ListTaskHistory200ResponseSuccessEnum
    _$listTaskHistory200ResponseSuccessEnum_true_ =
    const ListTaskHistory200ResponseSuccessEnum._('true_');

ListTaskHistory200ResponseSuccessEnum
    _$listTaskHistory200ResponseSuccessEnumValueOf(String name) {
  switch (name) {
    case 'true_':
      return _$listTaskHistory200ResponseSuccessEnum_true_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ListTaskHistory200ResponseSuccessEnum>
    _$listTaskHistory200ResponseSuccessEnumValues = BuiltSet<
        ListTaskHistory200ResponseSuccessEnum>(const <ListTaskHistory200ResponseSuccessEnum>[
  _$listTaskHistory200ResponseSuccessEnum_true_,
]);

Serializer<ListTaskHistory200ResponseSuccessEnum>
    _$listTaskHistory200ResponseSuccessEnumSerializer =
    _$ListTaskHistory200ResponseSuccessEnumSerializer();

class _$ListTaskHistory200ResponseSuccessEnumSerializer
    implements PrimitiveSerializer<ListTaskHistory200ResponseSuccessEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'true_': 'true',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'true': 'true_',
  };

  @override
  final Iterable<Type> types = const <Type>[
    ListTaskHistory200ResponseSuccessEnum
  ];
  @override
  final String wireName = 'ListTaskHistory200ResponseSuccessEnum';

  @override
  Object serialize(
          Serializers serializers, ListTaskHistory200ResponseSuccessEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ListTaskHistory200ResponseSuccessEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ListTaskHistory200ResponseSuccessEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ListTaskHistory200Response extends ListTaskHistory200Response {
  @override
  final SuccessEnvelopeSuccessEnum success;
  @override
  final JsonObject? data;
  @override
  final DateTime timestamp;
  @override
  final JsonObject? error;

  factory _$ListTaskHistory200Response(
          [void Function(ListTaskHistory200ResponseBuilder)? updates]) =>
      (ListTaskHistory200ResponseBuilder()..update(updates))._build();

  _$ListTaskHistory200Response._(
      {required this.success, this.data, required this.timestamp, this.error})
      : super._();
  @override
  ListTaskHistory200Response rebuild(
          void Function(ListTaskHistory200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ListTaskHistory200ResponseBuilder toBuilder() =>
      ListTaskHistory200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ListTaskHistory200Response &&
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
    return (newBuiltValueToStringHelper(r'ListTaskHistory200Response')
          ..add('success', success)
          ..add('data', data)
          ..add('timestamp', timestamp)
          ..add('error', error))
        .toString();
  }
}

class ListTaskHistory200ResponseBuilder
    implements
        Builder<ListTaskHistory200Response, ListTaskHistory200ResponseBuilder>,
        SuccessEnvelopeBuilder {
  _$ListTaskHistory200Response? _$v;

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

  ListTaskHistory200ResponseBuilder() {
    ListTaskHistory200Response._defaults(this);
  }

  ListTaskHistory200ResponseBuilder get _$this {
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
  void replace(covariant ListTaskHistory200Response other) {
    _$v = other as _$ListTaskHistory200Response;
  }

  @override
  void update(void Function(ListTaskHistory200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ListTaskHistory200Response build() => _build();

  _$ListTaskHistory200Response _build() {
    final _$result = _$v ??
        _$ListTaskHistory200Response._(
          success: BuiltValueNullFieldError.checkNotNull(
              success, r'ListTaskHistory200Response', 'success'),
          data: data,
          timestamp: BuiltValueNullFieldError.checkNotNull(
              timestamp, r'ListTaskHistory200Response', 'timestamp'),
          error: error,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
