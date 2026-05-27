import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign in with email and password
  Future<String?> signInWithEmailAndPassword(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Return null if success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'An error occurred during login.';
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }

  // Register with email and password
  Future<String?> registerWithEmailAndPassword(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      
      if (userCredential.user != null) {
        await FirestoreService().createUserProfile(UserModel(
          uid: userCredential.user!.uid,
          email: email,
          displayName: '', // user can fill later
          phone: '',
          address: '',
          city: '',
          photoUrl: '',
          createdAt: DateTime.now(),
        ));
      }
      
      return null; // Return null if success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'An error occurred during registration.';
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
  // Sign in with Google
  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return 'Google Sign-In was cancelled.';
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        final existing = await FirestoreService().getUserProfile(userCredential.user!.uid);
        if (existing == null) {
          await FirestoreService().createUserProfile(UserModel(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            displayName: userCredential.user!.displayName ?? '',
            photoUrl: userCredential.user!.photoURL ?? '',
            phone: '', 
            address: '', 
            city: '',
            createdAt: DateTime.now(),
          ));
        }
      }
      
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'An error occurred during Google Sign-In.';
    } catch (e) {
      return 'An unexpected error occurred during Google Sign-In.';
    }
  }

  // Send Password Reset Email
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Return null if success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'An error occurred while sending reset email.';
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }
}
