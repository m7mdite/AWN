import '../../server_config.dart';
import 'case_photos_model.dart';
import 'appointment_model.dart';
import 'treatment_model.dart';

class TreatmentRequestModel {
  CasePhotos? photos;
  RetakeRequest? retakeRequest;
  AppointmentInfo? appointment;

  String? sId;
  Patient? patient;
  String? status;
  Requestion? requestion;
  Patient? overseer;
  Patient? student;
  String? dateOfAccepting;
  CaseType? caseType;
  List<StageEvaluation>? stageEvaluations;
  CourseInfo? courseInfo;
  int? rating;
  String? feedback;

  Course? courseInfoAlt;
  String? rejectionNote; 
  String? rejectedAt;
  String? completedAt;
  String? caseTypeId;

  TreatmentRequestModel({
    this.sId,
    this.patient,
    this.appointment,
this.rejectionNote,
    this.rejectedAt,
    this.completedAt,
    this.status,
    this.requestion,
    this.overseer,
    this.student,
    this.dateOfAccepting,
    this.caseType,
    this.stageEvaluations,
    this.courseInfo,
    this.courseInfoAlt,
    this.photos,
    this.retakeRequest,
    this.caseTypeId,
    this.rating,
    this.feedback,
  });

  factory TreatmentRequestModel.fromJson(Map<String, dynamic> json) {
    return TreatmentRequestModel(
      sId: json['_id'],
      photos: json['photos'] is Map
          ? CasePhotos.fromJson(json['photos'] as Map)
          : null,
      retakeRequest: RetakeRequest.tryParse(json['retake_request']),
      appointment: AppointmentInfo.tryParse(json['appointment']),

      rating: json['rating'],
      feedback: json['feedback'],
      patient: json['patient'] != null
          ? Patient.fromJson(json['patient'] as Map<String, dynamic>)
          : null,
      status: json['status'],

      requestion: json['Requestion'] != null
          ? Requestion.fromJson(json['Requestion'])
          : null,

      overseer: json['overseer'] != null
          ? Patient.fromJson(json['overseer'])
          : null,

      student: json['student'] != null
          ? Patient.fromJson(json['student'])
          : null,

      dateOfAccepting: json['date_of_accepting'],

      caseType: json['case_type'] != null && json['case_type'] is Map
          ? CaseType.fromJson(json['case_type'])
          : null,

      stageEvaluations: json['stage_evaluations'] != null
          ? (json['stage_evaluations'] as List)
                .map((v) => StageEvaluation.fromJson(v))
                .toList()
          : null,

      courseInfo: json['course_info'] != null && json['course_info'] is Map
          ? CourseInfo.fromJson(json['course_info'])
          : null,

      courseInfoAlt: json['course_info'] != null && json['course_info'] is Map
          ? Course.fromJson(json['course_info'])
          : null,
          rejectionNote: json['note']?.toString(),
      rejectedAt: json['rejected_At']?.toString(),
      completedAt: json['completedAt']?.toString(),
      caseTypeId: json['case_type'] is String ? json['case_type'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (caseType != null) data['case_type'] = caseType!.toJson();
    if (requestion!.painSeverity != null) {
      data['pain_severity'] = requestion!.painSeverity;
    }
    if (requestion!.painTime != null) data['pain_time'] = requestion!.painTime;
    if (requestion!.toothLocation != null) {
      data['tooth_location'] = requestion!.toothLocation;
    }
    if (requestion!.gender != null) data['gender'] = requestion!.gender;
    if (requestion!.isPregnant != null && requestion!.gender == "female") {
      data['is_pregnant'] = requestion!.isPregnant;
    }
    if (requestion!.chronicDiseases != null &&
        requestion!.chronicDiseases != "") {
      data['chronic_diseases'] = requestion!.chronicDiseases;
    }
    if (requestion!.medicines != null && requestion!.medicines != "") {
      data['medicines'] = requestion!.medicines;
    }
    if (requestion!.previousTreatment != null) {
      data['previous_treatment'] = requestion!.previousTreatment;
    }
    if (requestion!.notes != null) data['notes'] = requestion!.notes;
    if (requestion!.age != null) data['age'] = requestion!.age;
    if (requestion!.photo != null) data['photo'] = requestion!.photo!.toJson();

    return data;
  }

  String? getPatientFullName() {
    if (patient != null) {
      final parts = [
        patient!.firstName,
        patient!.fatherName,
        patient!.lastName,
      ].where((part) => part != null && part.isNotEmpty).join(' ');
      return parts.isNotEmpty ? parts : null;
    }
    return null;
  }

  String? getCaseTypeName() {
    return caseType?.caseType ?? caseTypeId;
  }

  String? getCourseName() {
    return courseInfo?.courseName ?? courseInfoAlt?.courseName;
  }

  String? getCourseId() {
    return courseInfo?.sId ?? courseInfoAlt?.sId;
  }

  bool isProcessingRequest() {
    return status != null || stageEvaluations != null;
  }
}

class Patient {
  String? user;
  String? firstName;
  String? fatherName;
  String? lastName;

  Patient({this.user, this.firstName, this.fatherName, this.lastName});

  Patient.fromJson(Map<String, dynamic> json) {
    user = json['user'];
    firstName = json['first_name'];
    fatherName = json['father_name'];
    lastName = json['last_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user'] = user;
    data['first_name'] = firstName;
    data['father_name'] = fatherName;
    data['last_name'] = lastName;
    return data;
  }
}

class Requestion {
  bool? allowPortfolio;
  int? painSeverity;
  String? painTime;
  String? toothLocation;
  String? gender;
  bool? isPregnant;
  String? age;
  Photo? photo;
  String? medicines;
  String? chronicDiseases;
  bool? previousTreatment;
  String? notes;
  String? createdAt;
  String? updatedAt;

  Requestion({
    this.painSeverity,
    this.painTime,
    this.toothLocation,
    this.gender,
    this.isPregnant,
    this.age,
    this.photo,
    this.medicines,
    this.chronicDiseases,
    this.previousTreatment,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  Requestion.fromJson(Map<String, dynamic> json) {
    allowPortfolio = json['allow_portfolio'] == true;

    painSeverity = json['pain_severity'];
    painTime = json['pain_time'];
    toothLocation = json['tooth_location'];
    gender = json['gender'];
    isPregnant = json['is_pregnant'];

    age = json['age'];
    photo = json['photo'] != null ? Photo.fromJson(json['photo']) : null;
    medicines = json['medicines'];
    chronicDiseases = json['chronic_diseases'];
    previousTreatment = json['previous_treatment'];
    notes = json['notes'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pain_severity'] = painSeverity;
    data['pain_time'] = painTime;
    data['tooth_location'] = toothLocation;
    data['gender'] = gender;
    if (gender == "female") {
      data['is_pregnant'] = isPregnant;
    }

    data['age'] = age;
    if (photo != null) {
      data['photo'] = photo!.toJson();
    }
    if (medicines != null) data['medicines'] = medicines;
    if (chronicDiseases != null) data['chronic_diseases'] = chronicDiseases;
    data['previous_treatment'] = previousTreatment;
    if (notes != null) data['notes'] = notes;
    return data;
  }
}

class Photo {
  String? publicId;
  String? url;

  Photo({this.publicId, this.url});

  Photo.fromJson(Map<String, dynamic> json) {
    publicId = json['publicId'];
    url = ServerConfig.fixUrl(json['url']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['publicId'] = publicId;
    data['url'] = url;
    return data;
  }
}

// class CaseType {
//   String? sId;
//   String? caseType;

//   CaseType({this.sId, this.caseType});

//   CaseType.fromJson(Map<String, dynamic> json) {
//     sId = json['_id'];
//     caseType = json['case_type'];
//   }

//   String toJson() {
//     return sId ?? "";
//   }
// }

// class CourseInfo {
//   String? sId;
//   String? courseName;

//   CourseInfo({this.sId, this.courseName});

//   CourseInfo.fromJson(Map<String, dynamic> json) {
//     sId = json['_id'];
//     courseName = json['course_name'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['_id'] = sId;
//     data['course_name'] = courseName;
//     return data;
//   }
// }

class Course {
  String? sId;
  String? courseName;

  Course({this.sId, this.courseName});

  Course.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    courseName = json['course_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['course_name'] = courseName;
    return data;
  }
}

class StageEvaluation {
  String? text;
  String? date;
  String? sId;

  StageEvaluation({this.text, this.date, this.sId});

  StageEvaluation.fromJson(Map<String, dynamic> json) {
    text = json['text'];
    date = json['date'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['text'] = text;
    data['date'] = date;
    data['_id'] = sId;
    return data;
  }
}
