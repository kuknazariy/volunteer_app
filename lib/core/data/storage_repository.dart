import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Абстракція хмарного файлового сховища: UI і менеджери стану не знають,
/// де саме лежать файли (Firebase Storage чи Supabase Storage).
abstract class StorageRepository {
  /// Завантажує файл і повертає публічне посилання на нього.
  Future<String> uploadImage({required String path, required Uint8List bytes, required String contentType});
}

class FirebaseStorageRepository implements StorageRepository {
  FirebaseStorageRepository({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;
  final FirebaseStorage _storage;

  @override
  Future<String> uploadImage({required String path, required Uint8List bytes, required String contentType}) async {
    final ref = _storage.ref(path); // ніколи не пишемо в корінь bucket - лише у вкладені «папки»
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }
}

/// Альтернатива без Blaze-плану: публічний bucket у Supabase Storage (REST API).
class SupabaseStorageRepository implements StorageRepository {
  @override
  Future<String> uploadImage({required String path, required Uint8List bytes, required String contentType}) async {
    final base = '${AppConfig.supabaseUrl}/storage/v1/object';
    final res = await http.post(
      Uri.parse('$base/${AppConfig.supabaseBucket}/$path'),
      headers: {
        'apikey': AppConfig.supabaseKey,
        'Authorization': 'Bearer ${AppConfig.supabaseKey}',
        'Content-Type': contentType,
        'x-upsert': 'true',
      },
      body: bytes,
    );
    if (res.statusCode >= 300) throw Exception('Upload failed: ${res.statusCode} ${res.body}');
    return '$base/public/${AppConfig.supabaseBucket}/$path';
  }
}

StorageRepository createStorageRepository() =>
    AppConfig.storage == 'supabase' ? SupabaseStorageRepository() : FirebaseStorageRepository();
