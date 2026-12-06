import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/room_model.dart';
import '../repositories/peer_support_repository.dart';
import '../services/auth_service.dart';

class AppStateProvider extends ChangeNotifier {
  final PeerSupportRepository repository;
  final AuthService authService;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  List<TopicRoom> _rooms = [];

  AppStateProvider({
    required this.repository,
    required this.authService,
  }) {
    _init();
  }

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<TopicRoom> get rooms => _rooms;

  void _init() async {
    _setLoading(true);
    _currentUser = await repository.getCurrentUser();
    await fetchRooms();
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchRooms() async {
    try {
      _rooms = await repository.getRooms();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load support rooms: $e';
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await repository.updateUserProfile(_currentUser!);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    String? handle,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        anonymousHandle: handle,
      );
      await repository.updateUserProfile(_currentUser!);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInAnonymously() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await authService.signInAnonymously();
      await repository.updateUserProfile(_currentUser!);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = 'Anonymous sign-in failed: $e';
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    await authService.signOut();
    _currentUser = null;
    _setLoading(false);
  }

  Future<void> updateUserProfile(AppUser user) async {
    _currentUser = user;
    await repository.updateUserProfile(user);
    notifyListeners();
  }
}
