import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../data/models/action_models.dart';
import '../../data/models/auth_request_model.dart';
import '../../data/models/bot_login_model.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/event_model.dart';
import '../../data/models/follower_model.dart';
import '../../data/models/memory_profile_model.dart';
import '../../data/models/message_model.dart';
import '../../data/models/status_model.dart';
import '../../data/models/token_model.dart';
import '../../data/models/user_model.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // ─── Auth ────────────────────────────────────────────
  @POST('/auth/token')
  Future<TokenModel> login(@Body() LoginRequest request);

  @POST('/auth/google')
  Future<TokenModel> loginWithGoogle(@Body() GoogleAuthRequest request);

  @POST('/auth/register')
  Future<UserModel> register(@Body() RegisterRequestModel request);

  @GET('/auth/me')
  Future<UserModel> getMe();

  // ─── Status ──────────────────────────────────────────
  @GET('/status')
  Future<StatusModel> getStatus();

  // ─── Contacts ────────────────────────────────────────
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

  @GET('/contacts/{id}/events')
  Future<List<EventModel>> getContactEvents(
    @Path('id') int id, {
    @Query('status') String? status,
  });

  @POST('/contacts/track')
  Future<TrackResponseModel> trackContact(@Body() TrackRequestModel request);

  /// 在背景從 IG 抓新私訊並重寫關係摘要，進度看 [getContactRefresh]。
  @POST('/contacts/{id}/refresh')
  Future<ContactRefreshModel> startContactRefresh(@Path('id') int id);

  @GET('/contacts/{id}/refresh')
  Future<ContactRefreshModel> getContactRefresh(@Path('id') int id);

  // ─── Messages ────────────────────────────────────────
  @GET('/contacts/{id}/messages')
  Future<HttpResponse<List<MessageModel>>> getMessages(
    @Path('id') int contactId, {
    @Query('limit') int limit = 50,
    @Query('offset') int offset = 0,
  });

  // ─── Chat ────────────────────────────────────────────
  @GET('/chat/history')
  Future<ChatHistoryModel> getChatHistory({
    @Query('contact_id') int? contactId,
    @Query('about_self') bool? aboutSelf,
    @Query('limit') int? limit,
  });

  @POST('/chat')
  Future<ChatResponseModel> chat(@Body() ChatRequestModel request);

  // ─── Followers ───────────────────────────────────────
  @GET('/followers/overview')
  Future<FollowerOverviewModel> getFollowerOverview();

  @GET('/followers/changes')
  Future<List<FollowerChangeModel>> getFollowerChanges({
    @Query('type') String? type,
    @Query('limit') int limit = 200,
    @Query('offset') int offset = 0,
  });

  /// 後端在背景掃描，進度與結果從 [getFollowerOverview] 的 scanning、scan_error 看。
  @POST('/followers/snapshot')
  Future<void> startFollowerScan();

  // ─── AI 記得的你 ─────────────────────────────────────
  @GET('/profile')
  Future<MemoryProfileModel> getMemoryProfile();

  @PUT('/profile')
  Future<MemoryProfileModel> updateMemoryProfile(@Body() MemoryProfileUpdateRequest request);

  // ─── Bot 登入（只有擁有者） ──────────────────────────
  @GET('/bot/login-status')
  Future<BotLoginStatusModel> getBotLoginStatus();

  /// 後端會等 IG 回覆登入結果才回應，最多約 90 秒。
  @POST('/bot/verification-code')
  Future<ActionResultModel> submitVerificationCode(@Body() VerificationCodeRequest request);

  @POST('/bot/login-retry')
  Future<ActionResultModel> retryBotLogin();

  // ─── 網頁推播 ────────────────────────────────────────
  @GET('/push/public-key')
  Future<PushKeyModel> getPushPublicKey();

  /// body 是瀏覽器 PushSubscription.toJSON()。
  @POST('/push/subscriptions')
  Future<void> addPushSubscription(@Body() Map<String, dynamic> subscription);

  @POST('/push/subscriptions/delete')
  Future<void> removePushSubscription(@Body() Map<String, dynamic> body);
}
