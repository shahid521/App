import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models.dart';
import 'google_sign_in_service.dart';

class SecureKeyManager {
  SecureKeyManager({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _secureStorage = storage;

  static const _aesKeyName = 'secret_aes_key';

  final FlutterSecureStorage _secureStorage;

  Future<void> saveDecryptionKey(String key) async {
    final keyLength = utf8.encode(key).length;
    if (keyLength != 16 && keyLength != 24 && keyLength != 32) {
      throw const OfflineQuizCacheException(
        'Use an AES key that is 16, 24, or 32 UTF-8 bytes long.',
      );
    }
    try {
      await _secureStorage.write(key: _aesKeyName, value: key);
    } on PlatformException catch (error) {
      throw OfflineQuizCacheException(
        'Could not save the key in secure device storage: ${error.message}',
      );
    }
  }

  Future<String?> getDecryptionKey() async {
    try {
      return await _secureStorage.read(key: _aesKeyName);
    } on PlatformException catch (error) {
      throw OfflineQuizCacheException(
        'Could not read the key from secure device storage: ${error.message}',
      );
    }
  }
}

class OfflineQuizCacheService {
  OfflineQuizCacheService({
    GoogleSignInService? googleSignInService,
    SecureKeyManager? keyManager,
    http.Client? httpClient,
  }) : _googleSignInService = googleSignInService ?? GoogleSignInService(),
       _keyManager = keyManager ?? SecureKeyManager(),
       _httpClient = httpClient ?? http.Client();

  static const _driveReadOnlyScope =
      'https://www.googleapis.com/auth/drive.readonly';
  static const _maxEncryptedFileBytes = 10 * 1024 * 1024;
  static final _zeroIv = encrypt.IV.fromLength(16);

  final GoogleSignInService _googleSignInService;
  final SecureKeyManager _keyManager;
  final http.Client _httpClient;

  Future<void> saveDecryptionKey(String key) =>
      _keyManager.saveDecryptionKey(key);

  Future<void> downloadAndSaveQuiz({
    required String fileId,
    required String subject,
  }) async {
    if (!_googleSignInService.isConfigured) {
      throw const OfflineQuizCacheException(
        'Set GOOGLE_SERVER_CLIENT_ID to enable Google Drive downloads.',
      );
    }
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(fileId)) {
      throw const OfflineQuizCacheException(
        'Enter a valid Google Drive file ID.',
      );
    }

    try {
      final account = await _googleSignInService.authenticate(
        scopeHint: const [_driveReadOnlyScope],
      );
      if (account == null) {
        throw const OfflineQuizCacheException(
          'Google Drive download was canceled.',
        );
      }
      final authorization =
          await account.authorizationClient.authorizationForScopes(const [
            _driveReadOnlyScope,
          ]) ??
          await account.authorizationClient.authorizeScopes(const [
            _driveReadOnlyScope,
          ]);

      final request =
          http.Request(
              'GET',
              Uri.https('www.googleapis.com', '/drive/v3/files/$fileId', {
                'alt': 'media',
              }),
            )
            ..headers[HttpHeaders.authorizationHeader] =
                'Bearer ${authorization.accessToken}';
      final response = await _httpClient.send(request);
      if (response.statusCode != HttpStatus.ok) {
        await response.stream.drain<void>();
        throw OfflineQuizCacheException(
          'Google Drive returned HTTP ${response.statusCode}.',
        );
      }
      final encryptedBytes = BytesBuilder(copy: false);
      await for (final chunk in response.stream) {
        if (encryptedBytes.length + chunk.length > _maxEncryptedFileBytes) {
          throw const OfflineQuizCacheException(
            'The encrypted quiz file is too large.',
          );
        }
        encryptedBytes.add(chunk);
      }
      final bodyBytes = encryptedBytes.takeBytes();
      if (bodyBytes.isEmpty) {
        throw const OfflineQuizCacheException(
          'The encrypted quiz file is empty.',
        );
      }

      final encryptedContent = utf8.decode(bodyBytes).trim();
      try {
        base64Decode(encryptedContent);
      } on FormatException {
        throw const OfflineQuizCacheException(
          'The Drive file is not a base64-encoded encrypted quiz.',
        );
      }
      final secretKey = await _keyManager.getDecryptionKey();
      if (secretKey == null) {
        throw const OfflineQuizCacheException(
          'Set an offline decryption key before downloading a quiz.',
        );
      }
      _decryptQuiz(encryptedContent, secretKey, subject);
      final file = await _getLocalFile(subject);
      await file.writeAsString(encryptedContent, flush: true);
    } on OfflineQuizCacheException {
      rethrow;
    } on GoogleSignInException catch (error) {
      throw OfflineQuizCacheException(
        'Google Drive authorization failed: ${error.description ?? error.code.name}.',
      );
    } on http.ClientException catch (error) {
      throw OfflineQuizCacheException(
        'Could not download the quiz from Google Drive: ${error.message}',
      );
    } on FileSystemException catch (error) {
      throw OfflineQuizCacheException(
        'Could not save the offline quiz: ${error.message}',
      );
    } on FormatException {
      throw const OfflineQuizCacheException(
        'The Drive file is not valid UTF-8 text.',
      );
    }
  }

  Future<List<QuizQuestion>> loadQuizOffline(String subject) async {
    final file = await _getLocalFile(subject);
    if (!await file.exists()) return const [];

    final secretKey = await _keyManager.getDecryptionKey();
    if (secretKey == null) {
      throw const OfflineQuizCacheException(
        'Set an offline decryption key from Profile first.',
      );
    }

    try {
      final encryptedContent = (await file.readAsString()).trim();
      return _decryptQuiz(encryptedContent, secretKey, subject);
    } on FileSystemException catch (error) {
      throw OfflineQuizCacheException(
        'Could not read the offline quiz: ${error.message}',
      );
    }
  }

  static List<QuizQuestion> _decryptQuiz(
    String encryptedContent,
    String secretKey,
    String subject,
  ) {
    try {
      final key = encrypt.Key.fromUtf8(secretKey);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decryptedCsv = encrypter.decrypt64(encryptedContent, iv: _zeroIv);
      return parseDecryptedCsv(decryptedCsv, subject);
    } on OfflineQuizCacheException {
      rethrow;
    } on FormatException {
      throw const OfflineQuizCacheException(
        'The offline quiz is corrupted or uses an unsupported format.',
      );
    } on ArgumentError {
      throw const OfflineQuizCacheException(
        'The offline quiz could not be decrypted with the saved key.',
      );
    }
  }

  static List<QuizQuestion> parseDecryptedCsv(String csvText, String subject) {
    final rows = csv.decode(csvText);
    if (rows.isEmpty) {
      throw const OfflineQuizCacheException(
        'The encrypted CSV does not contain a header row.',
      );
    }
    final columns = <String, int>{
      for (var index = 0; index < rows.first.length; index++)
        rows.first[index].toString().trim().toLowerCase(): index,
    };
    final questions = <QuizQuestion>[];
    for (var index = 1; index < rows.length; index++) {
      final row = rows[index];
      if (row.every((value) => value.toString().trim().isEmpty)) continue;
      if (row.length < 7) {
        throw OfflineQuizCacheException(
          'CSV row ${index + 1} must contain an ID, question, four options, '
          'and correct-answer letter.',
        );
      }

      final answers = row
          .sublist(2, 6)
          .map((value) => value.toString().trim())
          .toList();
      final correctIndex = switch (row[6].toString().trim().toUpperCase()) {
        'A' => 0,
        'B' => 1,
        'C' => 2,
        'D' => 3,
        _ => -1,
      };
      final prompt = row[1].toString().trim();
      if (prompt.isEmpty || answers.any((answer) => answer.isEmpty)) {
        throw OfflineQuizCacheException(
          'CSV row ${index + 1} has an empty question or answer.',
        );
      }
      if (correctIndex < 0) {
        throw OfflineQuizCacheException(
          'CSV row ${index + 1} must use A, B, C, or D for the correct answer.',
        );
      }

      final id = row[0].toString().trim();
      final translations = <String, QuestionTranslation>{};
      for (final language in const ['ps', 'prs']) {
        final localizedTopic = _translatedCell(
          row,
          columns,
          '${language}_topic',
        );
        final localizedPrompt = _translatedCell(
          row,
          columns,
          '${language}_prompt',
        );
        final localizedAnswers = [
          for (final letter in const ['a', 'b', 'c', 'd'])
            _translatedCell(row, columns, '${language}_option_$letter'),
        ];
        final localizedExplanation = _translatedCell(
          row,
          columns,
          '${language}_explanation',
        );
        if (localizedTopic.isNotEmpty ||
            localizedPrompt.isNotEmpty ||
            localizedAnswers.any((answer) => answer.isNotEmpty) ||
            localizedExplanation.isNotEmpty) {
          translations[language] = QuestionTranslation(
            topic: localizedTopic,
            prompt: localizedPrompt,
            answers: localizedAnswers,
            explanation: localizedExplanation,
          );
        }
      }
      questions.add(
        QuizQuestion(
          id: id.isEmpty ? null : id,
          topic: subject,
          prompt: prompt,
          answers: answers,
          correctIndex: correctIndex,
          explanation: 'No explanation is available for this question.',
          translations: translations,
        ),
      );
    }
    if (questions.isEmpty) {
      throw const OfflineQuizCacheException(
        'The encrypted CSV contains no quiz questions.',
      );
    }
    return questions;
  }

  static String _translatedCell(
    List<dynamic> row,
    Map<String, int> columns,
    String name,
  ) {
    final column = columns[name];
    if (column == null || column >= row.length) return '';
    return row[column].toString().trim();
  }

  Future<File> _getLocalFile(String subject) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      return File(
        '${directory.path}/encrypted_quiz_${Uri.encodeComponent(subject)}.txt',
      );
    } on MissingPluginException {
      throw const OfflineQuizCacheException(
        'Offline quiz storage is unavailable on this device.',
      );
    } on PlatformException catch (error) {
      throw OfflineQuizCacheException(
        'Could not locate offline quiz storage: ${error.message}',
      );
    }
  }

  void dispose() => _httpClient.close();
}

class OfflineQuizCacheException implements Exception {
  const OfflineQuizCacheException(this.message);

  final String message;

  @override
  String toString() => message;
}
