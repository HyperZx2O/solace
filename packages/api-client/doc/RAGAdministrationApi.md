# solace_api.api.RAGAdministrationApi

## Load the API package
```dart
import 'package:solace_api/api.dart';
```

All URIs are relative to *http://localhost:3000*

Method | HTTP request | Description
------------- | ------------- | -------------
[**v1AdminRagSourcesIdDelete**](RAGAdministrationApi.md#v1adminragsourcesiddelete) | **DELETE** /v1/admin/rag/sources/{id} | Revoke an approved RAG source
[**v1AdminRagSourcesPost**](RAGAdministrationApi.md#v1adminragsourcespost) | **POST** /v1/admin/rag/sources | Add or update a clinician-approved RAG source


# **v1AdminRagSourcesIdDelete**
> v1AdminRagSourcesIdDelete(id)

Revoke an approved RAG source

### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getRAGAdministrationApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.v1AdminRagSourcesIdDelete(id);
} catch on DioException (e) {
    print('Exception when calling RAGAdministrationApi->v1AdminRagSourcesIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **v1AdminRagSourcesPost**
> v1AdminRagSourcesPost(v1AdminRagSourcesPostRequest)

Add or update a clinician-approved RAG source

### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getRAGAdministrationApi();
final V1AdminRagSourcesPostRequest v1AdminRagSourcesPostRequest = ; // V1AdminRagSourcesPostRequest | 

try {
    api.v1AdminRagSourcesPost(v1AdminRagSourcesPostRequest);
} catch on DioException (e) {
    print('Exception when calling RAGAdministrationApi->v1AdminRagSourcesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **v1AdminRagSourcesPostRequest** | [**V1AdminRagSourcesPostRequest**](V1AdminRagSourcesPostRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

