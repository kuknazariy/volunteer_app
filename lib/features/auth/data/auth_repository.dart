import 'package:firebase_auth/firebase_auth.dart';
import 'app_user.dart';
import 'auth_exception.dart';

/// Уся взаємодія з Firebase Authentication зібрана в цьому класі.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  AppUser? _map(User? u) => u == null
      ? null
      : AppUser(
          uid: u.uid,
          email: u.email ?? '',
          displayName: u.displayName,
          photoUrl: u.photoURL,
          emailVerified: u.emailVerified,
        );

  AppUser? get currentUser => _map(_auth.currentUser);

  /// Емітить зміни стану входу та оновлення профілю (також відновлення сеансу).
  Stream<AppUser?> get userChanges => _auth.userChanges().map(_map);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
        await cred.user?.updateDisplayName(name.trim());
        try {
          await cred.user?.sendEmailVerification();
        } catch (_) {/* лист підтвердження не критичний */}
      });

  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  Future<void> updateProfile({required String name, String? photoUrl}) => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) throw FirebaseAuthException(code: 'no-user');
        if (name.trim().isNotEmpty && name.trim() != user.displayName) {
          await user.updateDisplayName(name.trim());
        }
        if (photoUrl != null && photoUrl.isNotEmpty && photoUrl != user.photoURL) {
          await user.updatePhotoURL(photoUrl);
        }
        await user.reload();
      });

  /// Може кинути AuthException(requires-recent-login).
  Future<void> changePassword({required String newPassword}) => _guard(() async {
        final user = _auth.currentUser;
        if (user == null) throw FirebaseAuthException(code: 'no-user');
        await user.updatePassword(newPassword);
      });

  Future<void> reauthenticate({required String currentPassword}) => _guard(() async {
        final user = _auth.currentUser;
        if (user == null || user.email == null) throw FirebaseAuthException(code: 'no-user');
        final credential = EmailAuthProvider.credential(email: user.email!, password: currentPassword);
        await user.reauthenticateWithCredential(credential);
      });
}
