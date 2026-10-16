import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/guest_session_service.dart';
import '../../domain/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, guest, authenticated }

class AuthState extends Equatable {
  const AuthState({required this.status, this.user});

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  const AuthState.unauthenticated()
      : this(status: AuthStatus.unauthenticated);

  const AuthState.guest() : this(status: AuthStatus.guest);

  const AuthState.authenticated(User user)
      : this(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final User? user;

  @override
  List<Object?> get props => [status, user?.uid];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this.repository,
    required this.guestSession,
  }) : super(const AuthState.unknown()) {
    _authSubscription = repository.authStateChanges.listen(_onAuthChanged);
    _loadInitial();
  }

  final AuthRepository repository;
  final GuestSessionService guestSession;
  StreamSubscription<User?>? _authSubscription;

  Future<void> _loadInitial() async {
    final user = repository.currentUser;
    if (user != null) {
      emit(AuthState.authenticated(user));
      return;
    }
    final isGuest = await guestSession.isGuest();
    if (isClosed) return;
    emit(isGuest ? const AuthState.guest() : const AuthState.unauthenticated());
  }

  void _onAuthChanged(User? user) {
    if (isClosed) return;
    if (user != null) {
      // A valid Firebase session always wins over a temporary guest flag.
      unawaited(guestSession.clear());
      emit(AuthState.authenticated(user));
      return;
    }
    unawaited(_emitSignedOutState());
  }

  Future<void> _emitSignedOutState() async {
    final isGuest = await guestSession.isGuest();
    if (isClosed) return;
    emit(isGuest ? const AuthState.guest() : const AuthState.unauthenticated());
  }

  /// Enables guest browsing without requiring account creation.
  Future<void> continueAsGuest() async {
    await guestSession.setGuest(true);
    if (isClosed) return;
    emit(const AuthState.guest());
  }

  Future<void> signOut() async {
    await guestSession.clear();
    await repository.signOut();
    if (isClosed) return;
    emit(const AuthState.unauthenticated());
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
