import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:study_app/views/SplashScreen.dart';
import 'package:study_app/views/loginScreen.dart';
import '../models/user_model.dart';
import '../views/Admin DashBoard.dart';

class AuthController with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref().child("Users");

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// SIGN UP
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    setLoading(true);
    setError(null);

    try {
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        throw Exception("All fields are required.");
      }

      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final uid = userCredential.user!.uid;
      final now = DateTime.now().toIso8601String();

      final appUser = AppUser(
        uid: uid,
        name: name,
        email: email.trim(),
        role: 1,
        isActive: true,
        creationTimestamps: now,
      );

      await _db.child(uid).set(appUser.toJson());

      _currentUser = appUser;
      return true;
    } on FirebaseAuthException catch (e) {
      setError(e.message ?? "Authentication error.");
      return false;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// LOGIN (with role handling)
  Future<String?> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    setLoading(true);
    setError(null);

    try {
      if (email.isEmpty || password.isEmpty) {
        throw Exception("Email and password are required.");
      }

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final uid = result.user!.uid;

      final snapshot = await _db.child(uid).get();
      if (!snapshot.exists) {
        throw Exception("User profile not found.");
      }

      final userData = Map<String, dynamic>.from(snapshot.value as Map);
      final user = AppUser.fromJson(uid, userData);

      if (!user.isActive) {
        throw Exception("Account is deactivated. Contact support.");
      }

      final createdDate = DateTime.tryParse(user.creationTimestamps);
      if (createdDate == null) {
        throw Exception("Invalid account creation date.");
      }

      final now = DateTime.now();
      final duration = now.difference(createdDate);

      if (duration.inDays > 180 && user.role == 1) {
        throw Exception("Your subscription has expired. Please repurchase.");
      }

      _currentUser = user;

      // Navigate based on role
      if (user.role == 0) {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) {
          return adminDashboard();
        },), (Route<dynamic> route) => false,);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SplashScreen()),
        );
        return "user";
      }

    } on FirebaseAuthException catch (e) {
      setError(e.message ?? "Login failed.");
      showError(context, e.message ?? "Login failed.");
      return null;

    } catch (e) {
      setError(e.toString());
      showError(context, e.toString().replaceAll("Exception: ", ""));
      return null;

    } finally {
      setLoading(false);
    }
  }


  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> fetchCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _db.child(user.uid).get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        _currentUser = AppUser.fromJson(user.uid, data);
        notifyListeners();
      }
    }
  }

  void navigateToRolePage(BuildContext context, int role) {
    if (role == 0) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => adminDashboard()),
            (Route<dynamic> route) => false,
      );
    } else if (role == 1) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SplashScreen()),
            (Route<dynamic> route) => false,
      );
    } else {
      showError(context, "Invalid role detected.");
    }
  }

  Future<void> checkUserAndNavigate(BuildContext context) async {
    User? user = _auth.currentUser;

    if (user == null) {
      // User is not logged in, navigate to Login page
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginView()),
            (Route<dynamic> route) => false,
      );
      return;
    }

    // Fetch role from Firebase Database
    try {
      DatabaseEvent event = await _db.child(user.uid).child("role").once();

      if (event.snapshot.exists) {
        int role = int.tryParse(event.snapshot.value.toString()) ?? 1;
        navigateToRolePage(context, role);
      } else {
        showError(context, "User role not found.");
      }
    } catch (error) {
      showError(context, "Error fetching user role.");
    }
  }
}