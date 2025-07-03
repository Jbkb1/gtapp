import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
  import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

const String groupthnkAdminUid = '0pSDcJbeete4BiRfUClD0wYCnzi2';


class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ✅ Get current user UID
  String get userId => _auth.currentUser?.uid ?? "";

  // ========================== AUTHENTICATION ==========================

 Future<User?> signUpUser(
  String email,
  String password,
  String username,
  String profileImageUrl,
  String firstName,
  String lastName,
  String dateOfBirth,
  String bio,
) async {
  try {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final newUserId = userCredential.user!.uid;

    await _firestore.collection("users").doc(newUserId).set({
      "username": username,
      "email": email,
      "bio": bio,
      "profileImage": profileImageUrl,
      "bannerImage": "",
      "blockedUsers": [],
      "tier": "Bronze",
      "firstName": firstName,
      "lastName": lastName,
      "dob": dateOfBirth,
      "preferences": {},
    });

    // Automatically follow the admin
    final timestamp = FieldValue.serverTimestamp();

    // Add admin to new user's "following"
    await _firestore
        .collection('users')
        .doc(newUserId)
        .collection('following')
        .doc(groupthnkAdminUid)
        .set({'timestamp': timestamp});

    // Add new user to admin's "followers"
    await _firestore
        .collection('users')
        .doc(groupthnkAdminUid)
        .collection('followers')
        .doc(newUserId)
        .set({'timestamp': timestamp});

    return userCredential.user;
  } catch (e) {
    print("Error signing up: $e");
    return null;
  }
}

  Future<void> updateTwoFactorStatus({required bool enabled}) async {
    if (userId.isEmpty) return;
    await _firestore.collection("twoFA").doc(userId).set({
      "userId": userId,
      "enabled": enabled,
      "updatedAt": Timestamp.now(),
    });
  }

  Future<User?> signInUser(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return userCredential.user;
    } catch (e) {
      print("Error signing in: $e");
      return null;
    }
  }

  Future<void> signOutUser() async {
    await _auth.signOut();
  }

  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> enableTwoFactorAuth() async {
    await _firestore.collection("users").doc(userId).update({"twoFactorEnabled": true});
  }

  Future<void> setTwoFA(bool enabled, String phoneNumber) async {
    await _firestore.collection("twoFA").doc(userId).set({
      "enabled": enabled,
      "phoneNumber": phoneNumber,
      "verifiedAt": Timestamp.now(),
    });
  }

  Future<void> updateUserProfile({
    required String firstName,
    required String lastName,
    required String username,
    required String bio,
    

  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'firstName': firstName,
        'lastName': lastName,
        'username': username,
        'bio': bio,
      });
    }
  }

  Future<bool> checkUsernameTaken(String username) async {
    QuerySnapshot query = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: username)
        .get();
    return query.docs.isNotEmpty;
  }


Future<UserCredential?> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  if (googleUser == null) return null;

  final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );

  return await FirebaseAuth.instance.signInWithCredential(credential);
}


  // ========================== PROFILE ==========================

  Future<Map<String, dynamic>?> getUserProfile() async {
    if (userId.isEmpty) return null;
    DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
    return userDoc.exists ? userDoc.data() as Map<String, dynamic> : null;
  }

  Future<void> updateProfile(String fullName, String bio) async {
    if (userId.isEmpty) return;
    await _firestore.collection('users').doc(userId).update({
      'fullName': fullName,
      'bio': bio,
    });
  }

  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    await _firestore.collection("users").doc(userId).update({"preferences": preferences});
  }

  Future<void> updateContactInfo(String email, String phone) async {
    await _firestore.collection("contacts").doc(userId).set({"email": email, "phoneNumber": phone});
  }
  Future<int> calculateStreak(String userId) async {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: 10));

    final query = await FirebaseFirestore.instance
        .collection('checkins')
        .where('userId', isEqualTo: userId)
        .where('timestamp', isGreaterThan: Timestamp.fromDate(start))
        .orderBy('timestamp', descending: true)
        .get();

    final dates = query.docs
        .map((doc) => (doc['timestamp'] as Timestamp).toDate())
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet(); // eliminate duplicates

    int streak = 0;
    for (int i = 0; i <= 10; i++) {
      final dateToCheck = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      if (dates.contains(dateToCheck)) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }
Future<void> updateUserStreak(String userId) async {
  final streak = await calculateStreak(userId);
  final tierData = getTierAndEmoji(streak);

  await FirebaseFirestore.instance.collection('users').doc(userId).update({
    'streak': streak,
    'tier': tierData['tier'],
    'tierEmoji': tierData['emoji'],
  });
}
Map<String, String> getTierAndEmoji(int streak) {
  if (streak >= 30) return {'tier': 'Elite', 'emoji': '👑'};
  if (streak >= 14) return {'tier': 'Disciplined', 'emoji': '🧘'};
  if (streak >= 7) return {'tier': 'Committed', 'emoji': '🎯'};
  if (streak >= 3) return {'tier': 'Grinder', 'emoji': '⚙️'};
  return {'tier': 'Rookie', 'emoji': '🐣'};
}




Future<void> updateUserProfileImage({
  File? profileImage,
  File? bannerImage,
}) async {
  final uid = _auth.currentUser?.uid;
  if (uid == null) return;

  Map<String, dynamic> updates = {};

  try {
    if (profileImage != null) {
      final ref = _storage.ref().child('profile_images/$uid.jpg');
      final uploadTask = ref.putFile(profileImage);
      final snapshot = await uploadTask;
      final profileUrl = await snapshot.ref.getDownloadURL();
      updates['profileImage'] = profileUrl;
    }

    if (bannerImage != null) {
      final ref = _storage.ref().child('banner_images/$uid.jpg');
      final uploadTask = ref.putFile(bannerImage);
      final snapshot = await uploadTask;
      final bannerUrl = await snapshot.ref.getDownloadURL();
      updates['bannerImage'] = bannerUrl;
    }

    if (updates.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update(updates);
    }
  } catch (e) {
    print('⚠️ Error updating images: $e');
    rethrow;
  }
}


  // ========================== BLOCKED USERS ==========================

  Future<void> blockUser(String blockedUserId) async {
    await _firestore.collection("users").doc(userId).update({
      "blockedUsers": FieldValue.arrayUnion([blockedUserId]),
    });
  }

  Future<void> unblockUser(String blockedUserId) async {
    await _firestore.collection("users").doc(userId).update({
      "blockedUsers": FieldValue.arrayRemove([blockedUserId]),
    });
  }

  // ========================== GROUPS ==========================

  Future<void> createGroup(String groupName) async {
    await _firestore.collection("groups").add({
      "name": groupName,
      "members": [userId],
      "createdBy": userId,
      "isPrivate": false,
      "createdAt": Timestamp.now(),
    });
  }

  Future<void> joinGroup(String groupId) async {
    await _firestore.collection("groups").doc(groupId).update({
      "members": FieldValue.arrayUnion([userId]),
    });
  }

  Future<List<Map<String, dynamic>>> fetchGroups() async {
    final snapshot = await _firestore.collection("groups").get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // ========================== POSTS ==========================

  Future<String?> uploadMedia(File mediaFile, String folder) async {
    try {
      Reference ref = _storage.ref().child('$folder/$userId.jpg');
      UploadTask uploadTask = ref.putFile(mediaFile);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print("Error uploading media: $e");
      return null;
    }
  }

  Future<void> createPost(String caption, String mediaUrl) async {
    await _firestore.collection("posts").add({
      "userId": userId,
      "caption": caption,
      "mediaUrl": mediaUrl,
      "timestamp": Timestamp.now(),
      "likes": [],
      "highlighted": false,
     // "isPublic": isPublic,
     // "isStory" : isStory,
    });
  }

  Stream<QuerySnapshot> getPostsStream() {
    return _firestore
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // ========================== STORIES ==========================

  Future<void> createStory(String mediaUrl) async {
    await _firestore.collection("stories").add({
      "userId": userId,
      "mediaUrl": mediaUrl,
      "timestamp": Timestamp.now(),
      "expiresAt": Timestamp.now().toDate().add(Duration(hours: 24)),
      "highlighted": false,
    });
  }

  Future<List<Map<String, dynamic>>> fetchStories() async {
    QuerySnapshot snapshot = await _firestore
        .collection("stories")
        .where("expiresAt", isGreaterThan: Timestamp.now())
        .get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // ========================== MESSAGES ==========================

  Future<void> sendMessage(String receiverId, String message) async {
    await _firestore.collection("messages").add({
      "senderId": userId,
      "receiverId": receiverId,
      "message": message,
      "timestamp": Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getMessages(String receiverId) {
    return _firestore
        .collection("messages")
        .where("senderId", isEqualTo: userId)
        .where("receiverId", isEqualTo: receiverId)
        .snapshots();
  }

  Stream<List<Map<String, dynamic>>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final chats = <Map<String, dynamic>>[];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final otherUserId = (data['participants'] as List)
            .firstWhere((id) => id != userId, orElse: () => null);

        if (otherUserId != null) {
          final userSnap = await _firestore.collection('users').doc(otherUserId).get();
          chats.add({
            'chatId': doc.id,
            'lastMessage': data['lastMessage'],
            'otherUser': userSnap.data() ?? {},
          });
        }
      }

      return chats;
    });
  }

  // ========================== NOTIFICATIONS ==========================

  Stream<QuerySnapshot> fetchNotifications() {
    return _firestore.collection("notifications").where("userId", isEqualTo: userId).snapshots();
  }

  // ========================== GOALS ==========================

  Future<void> createGoal(String description) async {
    await _firestore.collection("goals").add({
      "userId": userId,
      "description": description,
      "completed": false,
      "createdAt": Timestamp.now(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchUserGoals() async {
    final snapshot = await _firestore
        .collection('goals')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  Future<void> addGoal(String description) async {
    await _firestore.collection('goals').add({
      'userId': userId,
      'description': description,
      'completed': false,
      'createdAt': Timestamp.now(),
    });
  }

  // ========================== CALENDAR ==========================

  Future<void> addCalendarEvent(String eventTitle, DateTime eventDate) async {
    await _firestore.collection("calendar").add({
      "userId": userId,
      "type": eventTitle,
      "timestamp": Timestamp.fromDate(eventDate),
      "note": "",
    });
  }

  Stream<QuerySnapshot> getCalendarEvents() {
    return _firestore.collection("calendar").where("userId", isEqualTo: userId).snapshots();
  }

  // ========================== PERMISSIONS ==========================

  Future<void> updatePermissions(Map<String, bool> permissions) async {
    await _firestore.collection("permissions").doc(userId).set(permissions);
  }

  // ========================== TIERS ==========================

  Future<List<Map<String, dynamic>>> fetchTiers() async {
    final snapshot = await _firestore.collection("tiers").get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // ========================== ACCOUNT DELETION ==========================

  Future<void> deleteAccount() async {
    try {
      final uid = _auth.currentUser!.uid;

      // 1. Delete user data from Firestore
      await _firestore.collection('users').doc(uid).delete();

      // 2. Delete user's posts
      await _deleteUserPosts(uid);

      // 3. Delete Firebase Auth user
      await _auth.currentUser!.delete();
    } catch (e) {
      print('Error deleting account: $e');
      rethrow;
    }
  }

  Future<void> _deleteUserPosts(String uid) async {
    final posts = await _firestore.collection('posts').where('userId', isEqualTo: uid).get();
    for (final doc in posts.docs) {
      await doc.reference.delete();
    }
  }
  ///                  friends                           ////
  Future<void> followUser(String targetUserId) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null || currentUser.uid == targetUserId) return;

  final uid = currentUser.uid;
  final timestamp = FieldValue.serverTimestamp();

  await FirebaseFirestore.instance
      .collection('users')
      .doc(targetUserId)
      .collection('followers')
      .doc(uid)
      .set({'timestamp': timestamp});

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('following')
      .doc(targetUserId)
      .set({'timestamp': timestamp});
}

Future<void> unfollowUser(String targetUserId) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return;

  final uid = currentUser.uid;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(targetUserId)
      .collection('followers')
      .doc(uid)
      .delete();

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('following')
      .doc(targetUserId)
      .delete();
}

Future<bool> isFollowing(String targetUserId) async {
  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('following')
      .doc(targetUserId)
      .get();
  return doc.exists;
}

}
