// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'v1_patient_chat_sharing_post_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const V1PatientChatSharingPostRequestModeEnum
    _$v1PatientChatSharingPostRequestModeEnum_disabled =
    const V1PatientChatSharingPostRequestModeEnum._('disabled');
const V1PatientChatSharingPostRequestModeEnum
    _$v1PatientChatSharingPostRequestModeEnum_summaryOnly =
    const V1PatientChatSharingPostRequestModeEnum._('summaryOnly');
const V1PatientChatSharingPostRequestModeEnum
    _$v1PatientChatSharingPostRequestModeEnum_approvedExcerpts =
    const V1PatientChatSharingPostRequestModeEnum._('approvedExcerpts');

V1PatientChatSharingPostRequestModeEnum
    _$v1PatientChatSharingPostRequestModeEnumValueOf(String name) {
  switch (name) {
    case 'disabled':
      return _$v1PatientChatSharingPostRequestModeEnum_disabled;
    case 'summaryOnly':
      return _$v1PatientChatSharingPostRequestModeEnum_summaryOnly;
    case 'approvedExcerpts':
      return _$v1PatientChatSharingPostRequestModeEnum_approvedExcerpts;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<V1PatientChatSharingPostRequestModeEnum>
    _$v1PatientChatSharingPostRequestModeEnumValues = BuiltSet<
        V1PatientChatSharingPostRequestModeEnum>(const <V1PatientChatSharingPostRequestModeEnum>[
  _$v1PatientChatSharingPostRequestModeEnum_disabled,
  _$v1PatientChatSharingPostRequestModeEnum_summaryOnly,
  _$v1PatientChatSharingPostRequestModeEnum_approvedExcerpts,
]);

Serializer<V1PatientChatSharingPostRequestModeEnum>
    _$v1PatientChatSharingPostRequestModeEnumSerializer =
    _$V1PatientChatSharingPostRequestModeEnumSerializer();

class _$V1PatientChatSharingPostRequestModeEnumSerializer
    implements PrimitiveSerializer<V1PatientChatSharingPostRequestModeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'disabled': 'disabled',
    'summaryOnly': 'summary_only',
    'approvedExcerpts': 'approved_excerpts',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'disabled': 'disabled',
    'summary_only': 'summaryOnly',
    'approved_excerpts': 'approvedExcerpts',
  };

  @override
  final Iterable<Type> types = const <Type>[
    V1PatientChatSharingPostRequestModeEnum
  ];
  @override
  final String wireName = 'V1PatientChatSharingPostRequestModeEnum';

  @override
  Object serialize(Serializers serializers,
          V1PatientChatSharingPostRequestModeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  V1PatientChatSharingPostRequestModeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      V1PatientChatSharingPostRequestModeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$V1PatientChatSharingPostRequest
    extends V1PatientChatSharingPostRequest {
  @override
  final V1PatientChatSharingPostRequestModeEnum mode;

  factory _$V1PatientChatSharingPostRequest(
          [void Function(V1PatientChatSharingPostRequestBuilder)? updates]) =>
      (V1PatientChatSharingPostRequestBuilder()..update(updates))._build();

  _$V1PatientChatSharingPostRequest._({required this.mode}) : super._();
  @override
  V1PatientChatSharingPostRequest rebuild(
          void Function(V1PatientChatSharingPostRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  V1PatientChatSharingPostRequestBuilder toBuilder() =>
      V1PatientChatSharingPostRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is V1PatientChatSharingPostRequest && mode == other.mode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'V1PatientChatSharingPostRequest')
          ..add('mode', mode))
        .toString();
  }
}

class V1PatientChatSharingPostRequestBuilder
    implements
        Builder<V1PatientChatSharingPostRequest,
            V1PatientChatSharingPostRequestBuilder> {
  _$V1PatientChatSharingPostRequest? _$v;

  V1PatientChatSharingPostRequestModeEnum? _mode;
  V1PatientChatSharingPostRequestModeEnum? get mode => _$this._mode;
  set mode(V1PatientChatSharingPostRequestModeEnum? mode) =>
      _$this._mode = mode;

  V1PatientChatSharingPostRequestBuilder() {
    V1PatientChatSharingPostRequest._defaults(this);
  }

  V1PatientChatSharingPostRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mode = $v.mode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(V1PatientChatSharingPostRequest other) {
    _$v = other as _$V1PatientChatSharingPostRequest;
  }

  @override
  void update(void Function(V1PatientChatSharingPostRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  V1PatientChatSharingPostRequest build() => _build();

  _$V1PatientChatSharingPostRequest _build() {
    final _$result = _$v ??
        _$V1PatientChatSharingPostRequest._(
          mode: BuiltValueNullFieldError.checkNotNull(
              mode, r'V1PatientChatSharingPostRequest', 'mode'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
