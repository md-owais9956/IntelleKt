import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

/// The persisted session. Only the token and identity fields the backend
/// actually returned (or the student typed) are stored.
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.tokenType,
    required this.studentId,
    this.fullName,
    this.email,
  });

  final String accessToken;
  final String tokenType;
  final int studentId;
  final String? fullName;
  final String? email;
}

/// Wraps flutter_secure_storage (EncryptedSharedPreferences on Android).
class SessionStorage {
  SessionStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  /// In-memory cache so the interceptor doesn't hit storage on every request.
  String? _cachedToken;
  bool _tokenLoaded = false;

  Future<String?> readToken() async {
    if (_tokenLoaded) return _cachedToken;
    _cachedToken = await _storage.read(key: StorageKeys.accessToken);
    _tokenLoaded = true;
    return _cachedToken;
  }

  Future<StoredSession?> readSession() async {
    final token = await readToken();
    final idRaw = await _storage.read(key: StorageKeys.studentId);
    final id = int.tryParse(idRaw ?? '');
    if (token == null || token.isEmpty || id == null) return null;
    return StoredSession(
      accessToken: token,
      tokenType: await _storage.read(key: StorageKeys.tokenType) ?? 'bearer',
      studentId: id,
      fullName: await _storage.read(key: StorageKeys.fullName),
      email: await _storage.read(key: StorageKeys.email),
    );
  }

  Future<void> saveSession(StoredSession session) async {
    await _storage.write(key: StorageKeys.accessToken, value: session.accessToken);
    await _storage.write(key: StorageKeys.tokenType, value: session.tokenType);
    await _storage.write(
        key: StorageKeys.studentId, value: session.studentId.toString());
    if (session.fullName != null) {
      await _storage.write(key: StorageKeys.fullName, value: session.fullName);
    }
    if (session.email != null) {
      await _storage.write(key: StorageKeys.email, value: session.email);
    }
    _cachedToken = session.accessToken;
    _tokenLoaded = true;
  }

  Future<void> saveFullName(String fullName) =>
      _storage.write(key: StorageKeys.fullName, value: fullName);

  Future<void> clear() async {
    _cachedToken = null;
    _tokenLoaded = true;
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.tokenType);
    await _storage.delete(key: StorageKeys.studentId);
    await _storage.delete(key: StorageKeys.fullName);
    await _storage.delete(key: StorageKeys.email);
  }
}
