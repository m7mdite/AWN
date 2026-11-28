import '../../server_config.dart';

class PostModel {
  String? sId;
  String? content;
  bool? isForMe;
  List<Images>? images;
  int? countLikes;
  int? countDislikes;
  int? countComments;
  String? createdAt;
  String? publisherRole;
  Publisher? publisher;

  PostModel({
    this.sId,
    this.content,
    this.isForMe,
    this.images,
    this.countLikes,
    this.countDislikes,
    this.countComments,
    this.createdAt,
    this.publisherRole,
    this.publisher,
  });

  PostModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    content = json['content'];
    isForMe = json['is_for_me'];
    if (json['images'] != null) {
      images = <Images>[];
      json['images'].forEach((v) {
        images!.add(Images.fromJson(v));
      });
    }
    countLikes = json['count_likes'];
    countDislikes = json['count_dislikes'];
    countComments = json['count_comments'];
    createdAt = json['created_at'];
    publisherRole = json['publisher_role'];
    publisher = json['publisher'] != null
        ? Publisher.fromJson(json['publisher'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['content'] = content;
    data['is_for_me'] = isForMe;
    if (images != null) {
      data['images'] = images!.map((v) => v.toJson()).toList();
    }
    data['count_likes'] = countLikes;
    data['count_dislikes'] = countDislikes;
    data['count_comments'] = countComments;
    data['created_at'] = createdAt;
    data['publisher_role'] = publisherRole;
    if (publisher != null) {
      data['publisher'] = publisher!.toJson();
    }
    return data;
  }
}

class Images {
  String? url;
  String? publicId;
  String? sId;

  Images({this.url, this.publicId, this.sId});

  Images.fromJson(Map<String, dynamic> json) {
    url = ServerConfig.fixUrl(json['url']);
    publicId = json['publicId'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['publicId'] = publicId;
    data['_id'] = sId;
    return data;
  }
}

class Publisher {
  String? sId;
  String? fullName;
  String? profilePhoto;
  String? gender;
  bool? isVerified;

  Publisher({
    this.sId,
    this.fullName,
    this.profilePhoto,
    this.gender,
    this.isVerified,
  });

  Publisher.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['full_name'];
    profilePhoto = ServerConfig.fixUrl(json['profile_photo']);

    gender = json['gender'];
    isVerified = json['is_verified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['full_name'] = fullName;
    data['profile_photo'] = profilePhoto;
    data['gender'] = gender;
    data['is_verified'] = isVerified;
    return data;
  }
}
