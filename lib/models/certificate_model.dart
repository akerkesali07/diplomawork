class CertificateModel {
  final String id;
  final String courseId;
  final String courseTitle;
  final String userName;
  final DateTime issuedDate;
  final String certificateNumber;
  final double grade;

  const CertificateModel({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.userName,
    required this.issuedDate,
    required this.certificateNumber,
    this.grade = 0.0,
  });

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    return CertificateModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      courseId: (json['courseId'] ?? '').toString(),
      courseTitle: json['courseTitle'] ?? '',
      userName: json['userName'] ?? '',
      issuedDate:
          DateTime.tryParse(json['issuedDate']?.toString() ?? '') ??
              DateTime.now(),
      certificateNumber: json['certificateNumber'] ?? '',
      grade: (json['grade'] ?? 0).toDouble(),
    );
  }
}
