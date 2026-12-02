import '../../utils/date_format_ar.dart';

class CategoryOption {
  final String id;
  final String name;
  const CategoryOption(this.id, this.name);

  /// اسم الفئة للعرض (الشرطة السفلية تُستبدل بمسافة).
  String get label => name.replaceAll('_', ' ');
}

/// حالة تغيير فئة الطالب: فئته الحالية + آخر طلب.
class CategoryChangeState {
  final String? currentCategory;
  final String? status; // pending | approved | rejected | null
  final String? toName;
  final String? reason;
  final String? adminNote;
  final DateTime? createdAt;

  const CategoryChangeState({
    this.currentCategory,
    this.status,
    this.toName,
    this.reason,
    this.adminNote,
    this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  factory CategoryChangeState.fromJson(Map<String, dynamic> j) {
    final cur = j['current_category'];
    final r = j['request'];
    return CategoryChangeState(
      currentCategory: cur is Map ? cur['category']?.toString() : null,
      status: r is Map ? r['status']?.toString() : null,
      toName: r is Map && r['to'] is Map ? r['to']['category']?.toString() : null,
      reason: r is Map ? r['reason']?.toString() : null,
      adminNote: r is Map ? r['admin_note']?.toString() : null,
      createdAt: r is Map ? parseServerDate(r['created_at']?.toString()) : null,
    );
  }
}
