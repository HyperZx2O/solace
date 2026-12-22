# solace_api.api.ChatApi

## Load the API package
```dart
import 'package:solace_api/api.dart';
```

All URIs are relative to *http://localhost:3000*

Method | HTTP request | Description
------------- | ------------- | -------------
[**v1PatientChatConversationsGet**](ChatApi.md#v1patientchatconversationsget) | **GET** /v1/patient/chat/conversations | 
[**v1PatientChatConversationsIdDelete**](ChatApi.md#v1patientchatconversationsiddelete) | **DELETE** /v1/patient/chat/conversations/{id} | 
[**v1PatientChatConversationsIdGet**](ChatApi.md#v1patientchatconversationsidget) | **GET** /v1/patient/chat/conversations/{id} | 
[**v1PatientChatMessagesPost**](ChatApi.md#v1patientchatmessagespost) | **POST** /v1/patient/chat/messages | Send a patient-only information/support chat message
[**v1PatientChatSharingPost**](ChatApi.md#v1patientchatsharingpost) | **POST** /v1/patient/chat/sharing | 


# **v1PatientChatConversationsGet**
> v1PatientChatConversationsGet()



### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getChatApi();

try {
    api.v1PatientChatConversationsGet();
} catch on DioException (e) {
    print('Exception when calling ChatApi->v1PatientChatConversationsGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **v1PatientChatConversationsIdDelete**
> v1PatientChatConversationsIdDelete(id)



### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getChatApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.v1PatientChatConversationsIdDelete(id);
} catch on DioException (e) {
    print('Exception when calling ChatApi->v1PatientChatConversationsIdDelete: $e\n');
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

# **v1PatientChatConversationsIdGet**
> v1PatientChatConversationsIdGet(id)



### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getChatApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.v1PatientChatConversationsIdGet(id);
} catch on DioException (e) {
    print('Exception when calling ChatApi->v1PatientChatConversationsIdGet: $e\n');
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

# **v1PatientChatMessagesPost**
> v1PatientChatMessagesPost(v1PatientChatMessagesPostRequest)

Send a patient-only information/support chat message

### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getChatApi();
final V1PatientChatMessagesPostRequest v1PatientChatMessagesPostRequest = ; // V1PatientChatMessagesPostRequest | 

try {
    api.v1PatientChatMessagesPost(v1PatientChatMessagesPostRequest);
} catch on DioException (e) {
    print('Exception when calling ChatApi->v1PatientChatMessagesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **v1PatientChatMessagesPostRequest** | [**V1PatientChatMessagesPostRequest**](V1PatientChatMessagesPostRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **v1PatientChatSharingPost**
> v1PatientChatSharingPost(v1PatientChatSharingPostRequest)



### Example
```dart
import 'package:solace_api/api.dart';

final api = SolaceApi().getChatApi();
final V1PatientChatSharingPostRequest v1PatientChatSharingPostRequest = ; // V1PatientChatSharingPostRequest | 

try {
    api.v1PatientChatSharingPost(v1PatientChatSharingPostRequest);
} catch on DioException (e) {
    print('Exception when calling ChatApi->v1PatientChatSharingPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **v1PatientChatSharingPostRequest** | [**V1PatientChatSharingPostRequest**](V1PatientChatSharingPostRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: Not defined

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

