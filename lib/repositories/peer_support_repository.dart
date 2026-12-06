import '../models/user_model.dart';
import '../models/room_model.dart';
import '../models/post_model.dart';
import '../models/reply_model.dart';
import '../models/moderation_model.dart';

abstract class PeerSupportRepository {
  // Auth & User Profile
  Future<AppUser> signInAnonymously();
  Future<AppUser?> getCurrentUser();
  Future<void> updateUserProfile(AppUser user);
  Future<void> blockUser(String currentUid, String targetUid);
  Future<void> unblockUser(String currentUid, String targetUid);

  // Topic Rooms
  Future<List<TopicRoom>> getRooms();

  // Posts
  Stream<List<Post>> streamRoomPosts(String roomId);
  Stream<List<Post>> streamUnansweredQueue();
  Stream<List<Post>> streamAnsweredPosts(String listenerUid);
  Future<Post> createPost(Post post);
  Future<void> markPostAnswered(String postId, bool isAnswered);
  Future<void> reportPost(String postId, String reporterUid, String reason);
  Future<void> deletePost(String postId);
  Future<void> updatePostStatus(String postId, PostStatus newStatus, String? reason);

  // Replies
  Stream<List<Reply>> streamPostReplies(String postId);
  Future<Reply> createReply(Reply reply);
  Future<void> reportReply(String replyId, String reporterUid, String reason);

  // Moderation Logs (Admin)
  Stream<List<ModerationLog>> streamModerationLogs();
  Future<void> logModerationDecision(ModerationLog log);
}
