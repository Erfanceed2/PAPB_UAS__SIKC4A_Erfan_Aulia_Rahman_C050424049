import '../../auth/domain/user_model.dart';
import '../../toilet/domain/toilet_model.dart';

class DamageCategory {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final bool isActive;

  DamageCategory({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.isActive = true,
  });

  factory DamageCategory.fromJson(Map<String, dynamic> json) {
    return DamageCategory(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'is_active': isActive,
    };
  }
}

class ReportPhoto {
  final int id;
  final int reportId;
  final String photoPath;
  final String photoType; // before | after
  final int uploadedBy;
  final String? createdAt;

  ReportPhoto({
    required this.id,
    required this.reportId,
    required this.photoPath,
    required this.photoType,
    required this.uploadedBy,
    this.createdAt,
  });

  factory ReportPhoto.fromJson(Map<String, dynamic> json) {
    return ReportPhoto(
      id: json['id'] as int? ?? 0,
      reportId: json['report_id'] as int? ?? 0,
      photoPath: (json['photo_url'] ?? json['photo_path'] ?? '') as String,
      photoType: json['photo_type'] as String? ?? 'before',
      uploadedBy: json['uploaded_by'] as int? ?? 0,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'photo_path': photoPath,
      'photo_type': photoType,
      'uploaded_by': uploadedBy,
      'created_at': createdAt,
    };
  }
}

class Report {
  final int id;
  final String reportCode;
  final User reporter;
  final Toilet toilet;
  final DamageCategory category;
  final String title;
  final String description;
  final String status; // pending | diproses | selesai | ditolak
  final String priority; // rendah | sedang | tinggi
  final User? handledBy;
  final String? handlerNotes;
  final String? rejectionReason;
  final List<ReportPhoto> photos;
  final DateTime createdAt;
  final DateTime updatedAt;

  Report({
    required this.id,
    required this.reportCode,
    required this.reporter,
    required this.toilet,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.handledBy,
    this.handlerNotes,
    this.rejectionReason,
    required this.photos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    final reporterJson = json['user'] ?? json['reporter'];
    final userObj = reporterJson != null 
        ? User.fromJson(reporterJson) 
        : User(id: 0, name: 'Sistem', email: '', role: 'mahasiswa');

    final toiletJson = json['toilet'];
    final toiletObj = toiletJson != null 
        ? Toilet.fromJson(toiletJson) 
        : Toilet(id: 0, name: 'Toilet Umum', building: '', floor: '', type: 'umum', condition: 'baik', status: 'aktif');

    final categoryJson = json['category'] ?? json['damage_category'];
    final categoryObj = categoryJson != null 
        ? DamageCategory.fromJson(categoryJson) 
        : DamageCategory(id: 0, name: 'Lainnya');

    var photosList = <ReportPhoto>[];
    if (json['photos'] != null) {
      photosList = (json['photos'] as List).map((p) => ReportPhoto.fromJson(p)).toList();
    }

    final handledByJson = json['handler'] ?? json['handled_by'];
    final handlerObj = handledByJson != null ? User.fromJson(handledByJson) : null;

    return Report(
      id: json['id'] as int,
      reportCode: json['report_code'] as String? ?? '',
      reporter: userObj,
      toilet: toiletObj,
      category: categoryObj,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      priority: json['priority'] as String? ?? 'rendah',
      handledBy: handlerObj,
      handlerNotes: json['handler_notes'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      photos: photosList,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_code': reportCode,
      'user': reporter.toJson(),
      'toilet': toilet.toJson(),
      'category': category.toJson(),
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'handler': handledBy?.toJson(),
      'handler_notes': handlerNotes,
      'rejection_reason': rejectionReason,
      'photos': photos.map((p) => p.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
