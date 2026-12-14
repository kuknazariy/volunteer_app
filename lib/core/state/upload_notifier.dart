import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../data/storage_repository.dart';

enum UploadStatus { idle, uploading, success, error }

/// Менеджер стану вибору та завантаження зображення у хмарне сховище.
/// Стани: idle -> uploading -> success (url) | error (message).
class UploadNotifier extends ChangeNotifier {
  UploadNotifier(this._storage, {ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final StorageRepository _storage;
  final ImagePicker _picker;

  static const maxBytes = 10 * 1024 * 1024; // ліміт із специфікації: 10 МБ

  UploadStatus _status = UploadStatus.idle;
  String? _url;
  String? _error;
  Uint8List? _preview; // локальний перегляд до завершення завантаження

  UploadStatus get status => _status;
  bool get uploading => _status == UploadStatus.uploading;
  String? get url => _url;
  String? get error => _error;
  Uint8List? get preview => _preview;

  /// Початкове значення (редагування існуючого запису).
  void setInitial(String? url) => _url = url;

  void clear() {
    _status = UploadStatus.idle;
    _url = null;
    _error = null;
    _preview = null;
    notifyListeners();
  }

  /// [folder] - «папка» у сховищі, напр. covers/{uid} або avatars/{uid}.
  Future<void> pickAndUpload(String folder) async {
    if (uploading) return;
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      if (file == null) return; // користувач скасував вибір
      final bytes = await file.readAsBytes();
      if (bytes.length > maxBytes) {
        _fail('File is larger than 10 MB');
        return;
      }
      _preview = bytes;
      _status = UploadStatus.uploading;
      _error = null;
      notifyListeners();
      final type = file.mimeType ?? _mimeFromName(file.name);
      final name = '${DateTime.now().millisecondsSinceEpoch}_${file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')}';
      _url = await _storage.uploadImage(path: '$folder/$name', bytes: bytes, contentType: type);
      _status = UploadStatus.success;
      notifyListeners();
    } catch (_) {
      _fail('Could not upload the file. Check your connection and Storage rules.');
    }
  }

  void _fail(String message) {
    _status = UploadStatus.error;
    _error = message;
    notifyListeners();
  }

  String _mimeFromName(String n) {
    final l = n.toLowerCase();
    if (l.endsWith('.png')) return 'image/png';
    if (l.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
