import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) => _db.collection('users').doc(uid);

  Future<void> register(String username, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await cred.user!.updateDisplayName(username);
    try {
      await _userRef(cred.user!.uid).set(_newUserDoc(cred.user!.uid, username, email));
    } catch (_) {
      // ensureUserDoc() дараагийн удаа дахин оролдоно
    }
  }

  Map<String, dynamic> _newUserDoc(String uid, String username, String email) => {
        'userId': uid,
        'username': username,
        'email': email,
        'profileImage': '',
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// users баримт байхгүй (эсвэл хуучин бүтэцтэй) бол нөхнө / засна
  Future<void> ensureUserDoc() async {
    final u = _auth.currentUser;
    if (u == null) return;
    final ref = _userRef(u.uid);
    final snap = await ref.get();
    final email = u.email ?? '';
    final old = snap.data() ?? {};
    final name = (u.displayName?.trim().isNotEmpty ?? false)
        ? u.displayName!.trim()
        : (old['displayName'] ?? (email.contains('@') ? email.split('@').first : 'Тоглогч')).toString();
    if (!snap.exists) {
      await ref.set(_newUserDoc(u.uid, name, email));
      return;
    }
    final patch = <String, dynamic>{
      if (old['userId'] == null) 'userId': u.uid,
      if (old['username'] == null) 'username': name,
      if (old['email'] == null) 'email': email,
      if (old['profileImage'] == null) 'profileImage': '',
      if (old['createdAt'] == null) 'createdAt': FieldValue.serverTimestamp(),
    };
    if (patch.isNotEmpty) await ref.set(patch, SetOptions(merge: true));
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> logout() => _auth.signOut();

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) => _userRef(uid).snapshots();

  Future<void> updateUsername(String name) async {
    final u = _auth.currentUser!;
    final clean = name.trim();
    if (clean.length < 2 || clean.length > 30) {
      throw ArgumentError('Нэр 2–30 тэмдэгттэй байх ёстой');
    }
    await _userRef(u.uid).set({'username': clean}, SetOptions(merge: true));
    await u.updateDisplayName(clean);
  }

  static String message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Имэйл буруу байна';
      case 'email-already-in-use':
        return 'Энэ имэйл бүртгэлтэй байна';
      case 'weak-password':
        return 'Нууц үг хамгийн багадаа 6 тэмдэгт байна';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Имэйл эсвэл нууц үг буруу байна';
      case 'too-many-requests':
        return 'Хэт олон оролдлого. Түр хүлээгээд дахин оролдоно уу';
      case 'network-request-failed':
        return 'Интернэт холболтоо шалгана уу';
      default:
        return 'Алдаа гарлаа: ${e.code}';
    }
  }
}
