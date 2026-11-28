import '../../server_config.dart';

class CasePhoto {
  final String url;
  final String? role;
  final String? uploadedAt;

  const CasePhoto({required this.url, this.role, this.uploadedAt});

  static CasePhoto? tryParse(dynamic json) {
    if (json is! Map) return null;
    final url = ServerConfig.fixUrl(json['url']?.toString());
    if (url == null || url.isEmpty) return null;
    return CasePhoto(
      url: url,
      role: json['role']?.toString(),
      uploadedAt: json['uploaded_at']?.toString(),
    );
  }
}

class CasePhotos {
  CasePhoto? before;
  CasePhoto? after;

  CasePhotos({this.before, this.after});

  bool get hasBefore => before != null;
  bool get hasAfter => after != null;

  factory CasePhotos.fromJson(Map json) => CasePhotos(
    before: CasePhoto.tryParse(json['before']),
    after: CasePhoto.tryParse(json['after']),
  );
}

class RetakeRequest {
  final String which;
  final String? note;
  final String? date;

  const RetakeRequest({required this.which, this.note, this.date});

  static RetakeRequest? tryParse(dynamic json) {
    if (json is! Map) return null;
    final which = json['which']?.toString();
    if (which != 'before' && which != 'after') return null;
    return RetakeRequest(
      which: which!,
      note: json['note']?.toString(),
      date: json['date']?.toString(),
    );
  }

  String get whichLabel => which == 'before' ? 'قبل المعالجة' : 'بعد المعالجة';
}

class CasePhotosUpdate {
  final CasePhotos photos;
  final RetakeRequest? retake;

  const CasePhotosUpdate({required this.photos, this.retake});
}
