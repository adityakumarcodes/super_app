import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:milo/core/storage/preferences_service.dart';

abstract interface class NoteAuthenticator {
  Future<void> ensureAvailable();
  Future<bool> authenticate(String reason);
}

class DeviceNoteAuthenticator implements NoteAuthenticator {
  DeviceNoteAuthenticator({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<void> ensureAvailable() async {
    if (kIsWeb) {
      throw Exception('Device authentication is not supported on web.');
    }
    if (!await _localAuth.isDeviceSupported()) {
      throw Exception(
        'Set up a device passcode or biometric before locking notes.',
      );
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    await ensureAvailable();
    return _localAuth.authenticate(
      localizedReason: reason,
      biometricOnly: false,
      persistAcrossBackgrounding: true,
    );
  }
}

class NoteLockCubit extends Cubit<Set<int>> {
  NoteLockCubit({
    required PreferencesService preferences,
    NoteAuthenticator? authenticator,
  }) : _preferences = preferences,
       _authenticator = authenticator ?? DeviceNoteAuthenticator(),
       super(Set.unmodifiable(preferences.lockedNoteIds));

  final PreferencesService _preferences;
  final NoteAuthenticator _authenticator;

  bool isLocked(int noteId) => state.contains(noteId);

  Future<void> lockNote(int noteId) async {
    if (isLocked(noteId)) return;
    await _authenticator.ensureAvailable();
    await _save({...state, noteId});
  }

  Future<bool> unlockNote(int noteId) async {
    if (!isLocked(noteId)) return true;
    final authenticated = await _authenticator.authenticate(
      'Authenticate to unlock this note.',
    );
    if (!authenticated) return false;
    await _save({...state}..remove(noteId));
    return true;
  }

  Future<bool> authenticateToOpen(int noteId) async {
    if (!isLocked(noteId)) return true;
    return _authenticator.authenticate('Authenticate to open this note.');
  }

  Future<void> removeLock(int noteId) async {
    if (!isLocked(noteId)) return;
    await _save({...state}..remove(noteId));
  }

  Future<void> _save(Set<int> noteIds) async {
    if (!await _preferences.setLockedNoteIds(noteIds)) {
      throw Exception('Could not save the note lock setting.');
    }
    emit(Set.unmodifiable(noteIds));
  }
}
