import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../data/models/auth_request_model.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/message_model.dart';
import '../../data/models/token_model.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @POST('/auth/token')
  Future<TokenModel> login(@Body() LoginRequest request);

  @GET('/contacts')
  Future<List<ContactModel>> getContacts({
    @Query('status') String? status,
  });

  @GET('/contacts/{id}')
  Future<ContactModel> getContact(@Path('id') int id);

  @PATCH('/contacts/{id}')
  Future<ContactModel> updateContact(
    @Path('id') int id,
    @Body() ContactUpdateRequestModel request,
  );

  @GET('/contacts/{id}/messages')
  Future<List<MessageModel>> getMessages(
    @Path('id') int contactId, {
    @Query('limit') int limit = 50,
    @Query('offset') int offset = 0,
  });
}
