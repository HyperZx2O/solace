// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'v1_patient_chat_messages_post_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$V1PatientChatMessagesPostRequest
    extends V1PatientChatMessagesPostRequest {
  @override
  final String? conversationId;
  @override
  final String text;

  factory _$V1PatientChatMessagesPostRequest(
          [void Function(V1PatientChatMessagesPostRequestBuilder)? updates]) =>
      (V1PatientChatMessagesPostRequestBuilder()..update(updates))._build();

  _$V1PatientChatMessagesPostRequest._(
      {this.conversationId, required this.text})
      : super._();
  @override
  V1PatientChatMessagesPostRequest rebuild(
          void Function(V1PatientChatMessagesPostRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  V1PatientChatMessagesPostRequestBuilder toBuilder() =>
      V1PatientChatMessagesPostRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is V1PatientChatMessagesPostRequest &&
        conversationId == other.conversationId &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, conversationId.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'V1PatientChatMessagesPostRequest')
          ..add('conversationId', conversationId)
          ..add('text', text))
        .toString();
  }
}

class V1PatientChatMessagesPostRequestBuilder
    implements
        Builder<V1PatientChatMessagesPostRequest,
            V1PatientChatMessagesPostRequestBuilder> {
  _$V1PatientChatMessagesPostRequest? _$v;

  String? _conversationId;
  String? get conversationId => _$this._conversationId;
  set conversationId(String? conversationId) =>
      _$this._conversationId = conversationId;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  V1PatientChatMessagesPostRequestBuilder() {
    V1PatientChatMessagesPostRequest._defaults(this);
  }

  V1PatientChatMessagesPostRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _conversationId = $v.conversationId;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(V1PatientChatMessagesPostRequest other) {
    _$v = other as _$V1PatientChatMessagesPostRequest;
  }

  @override
  void update(void Function(V1PatientChatMessagesPostRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  V1PatientChatMessagesPostRequest build() => _build();

  _$V1PatientChatMessagesPostRequest _build() {
    final _$result = _$v ??
        _$V1PatientChatMessagesPostRequest._(
          conversationId: conversationId,
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'V1PatientChatMessagesPostRequest', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
