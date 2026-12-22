// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'v1_admin_rag_sources_post_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$V1AdminRagSourcesPostRequest extends V1AdminRagSourcesPostRequest {
  @override
  final String title;
  @override
  final String publisher;
  @override
  final String url;
  @override
  final String domain;
  @override
  final String? region;
  @override
  final DateTime? publicationDate;
  @override
  final DateTime reviewedAt;
  @override
  final String? license;
  @override
  final String indexVersion;
  @override
  final String text;

  factory _$V1AdminRagSourcesPostRequest(
          [void Function(V1AdminRagSourcesPostRequestBuilder)? updates]) =>
      (V1AdminRagSourcesPostRequestBuilder()..update(updates))._build();

  _$V1AdminRagSourcesPostRequest._(
      {required this.title,
      required this.publisher,
      required this.url,
      required this.domain,
      this.region,
      this.publicationDate,
      required this.reviewedAt,
      this.license,
      required this.indexVersion,
      required this.text})
      : super._();
  @override
  V1AdminRagSourcesPostRequest rebuild(
          void Function(V1AdminRagSourcesPostRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  V1AdminRagSourcesPostRequestBuilder toBuilder() =>
      V1AdminRagSourcesPostRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is V1AdminRagSourcesPostRequest &&
        title == other.title &&
        publisher == other.publisher &&
        url == other.url &&
        domain == other.domain &&
        region == other.region &&
        publicationDate == other.publicationDate &&
        reviewedAt == other.reviewedAt &&
        license == other.license &&
        indexVersion == other.indexVersion &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, publisher.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, domain.hashCode);
    _$hash = $jc(_$hash, region.hashCode);
    _$hash = $jc(_$hash, publicationDate.hashCode);
    _$hash = $jc(_$hash, reviewedAt.hashCode);
    _$hash = $jc(_$hash, license.hashCode);
    _$hash = $jc(_$hash, indexVersion.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'V1AdminRagSourcesPostRequest')
          ..add('title', title)
          ..add('publisher', publisher)
          ..add('url', url)
          ..add('domain', domain)
          ..add('region', region)
          ..add('publicationDate', publicationDate)
          ..add('reviewedAt', reviewedAt)
          ..add('license', license)
          ..add('indexVersion', indexVersion)
          ..add('text', text))
        .toString();
  }
}

class V1AdminRagSourcesPostRequestBuilder
    implements
        Builder<V1AdminRagSourcesPostRequest,
            V1AdminRagSourcesPostRequestBuilder> {
  _$V1AdminRagSourcesPostRequest? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _publisher;
  String? get publisher => _$this._publisher;
  set publisher(String? publisher) => _$this._publisher = publisher;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  String? _domain;
  String? get domain => _$this._domain;
  set domain(String? domain) => _$this._domain = domain;

  String? _region;
  String? get region => _$this._region;
  set region(String? region) => _$this._region = region;

  DateTime? _publicationDate;
  DateTime? get publicationDate => _$this._publicationDate;
  set publicationDate(DateTime? publicationDate) =>
      _$this._publicationDate = publicationDate;

  DateTime? _reviewedAt;
  DateTime? get reviewedAt => _$this._reviewedAt;
  set reviewedAt(DateTime? reviewedAt) => _$this._reviewedAt = reviewedAt;

  String? _license;
  String? get license => _$this._license;
  set license(String? license) => _$this._license = license;

  String? _indexVersion;
  String? get indexVersion => _$this._indexVersion;
  set indexVersion(String? indexVersion) => _$this._indexVersion = indexVersion;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  V1AdminRagSourcesPostRequestBuilder() {
    V1AdminRagSourcesPostRequest._defaults(this);
  }

  V1AdminRagSourcesPostRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _publisher = $v.publisher;
      _url = $v.url;
      _domain = $v.domain;
      _region = $v.region;
      _publicationDate = $v.publicationDate;
      _reviewedAt = $v.reviewedAt;
      _license = $v.license;
      _indexVersion = $v.indexVersion;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(V1AdminRagSourcesPostRequest other) {
    _$v = other as _$V1AdminRagSourcesPostRequest;
  }

  @override
  void update(void Function(V1AdminRagSourcesPostRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  V1AdminRagSourcesPostRequest build() => _build();

  _$V1AdminRagSourcesPostRequest _build() {
    final _$result = _$v ??
        _$V1AdminRagSourcesPostRequest._(
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'V1AdminRagSourcesPostRequest', 'title'),
          publisher: BuiltValueNullFieldError.checkNotNull(
              publisher, r'V1AdminRagSourcesPostRequest', 'publisher'),
          url: BuiltValueNullFieldError.checkNotNull(
              url, r'V1AdminRagSourcesPostRequest', 'url'),
          domain: BuiltValueNullFieldError.checkNotNull(
              domain, r'V1AdminRagSourcesPostRequest', 'domain'),
          region: region,
          publicationDate: publicationDate,
          reviewedAt: BuiltValueNullFieldError.checkNotNull(
              reviewedAt, r'V1AdminRagSourcesPostRequest', 'reviewedAt'),
          license: license,
          indexVersion: BuiltValueNullFieldError.checkNotNull(
              indexVersion, r'V1AdminRagSourcesPostRequest', 'indexVersion'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'V1AdminRagSourcesPostRequest', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
