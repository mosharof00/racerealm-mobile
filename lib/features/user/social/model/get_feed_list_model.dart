import 'dart:convert';

class GetFeedListModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  GetFeedListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  GetFeedListModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => GetFeedListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory GetFeedListModel.fromRawJson(String str) =>
      GetFeedListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetFeedListModel.fromJson(Map<String, dynamic> json) =>
      GetFeedListModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        timestamp: json["timestamp"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "code": code,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp,
  };
}

class Data {
  List<Post>? posts;
  Pagination? pagination;

  Data({this.posts, this.pagination});

  Data copyWith({List<Post>? posts, Pagination? pagination}) => Data(
    posts: posts ?? this.posts,
    pagination: pagination ?? this.pagination,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    posts: json["posts"] == null
        ? []
        : List<Post>.from(json["posts"]!.map((x) => Post.fromJson(x))),
    pagination: json["pagination"] == null
        ? null
        : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "posts": posts == null
        ? []
        : List<dynamic>.from(posts!.map((x) => x.toJson())),
    "pagination": pagination?.toJson(),
  };
}

class Pagination {
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  Pagination({this.currentPage, this.lastPage, this.perPage, this.total});

  Pagination copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
  }) => Pagination(
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
  );

  factory Pagination.fromRawJson(String str) =>
      Pagination.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    currentPage: json["current_page"],
    lastPage: json["last_page"],
    perPage: json["per_page"],
    total: json["total"],
  );

  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "last_page": lastPage,
    "per_page": perPage,
    "total": total,
  };
}

class Post {
  String? slug;
  PostCreator? postCreator;
  String? caption;
  List<String>? images;
  List<String>? videos;
  int? likesCount;
  int? commentsCount;
  bool? isLiked;
  String? shareLink;
  String? createdAt;

  /// The person who wrote the post, also for club posts. Used to block them.
  String? authorUsername;
  String? authorName;
  bool? isOwnPost;

  /// Club posts the club owner pinned to the top, and whether this user may pin.
  bool? isPinned;
  bool? canPin;

  Post({
    this.slug,
    this.postCreator,
    this.caption,
    this.images,
    this.videos,
    this.likesCount,
    this.commentsCount,
    this.isLiked,
    this.shareLink,
    this.createdAt,
    this.authorUsername,
    this.authorName,
    this.isOwnPost,
    this.isPinned,
    this.canPin,
  });

  Post copyWith({
    String? slug,
    PostCreator? postCreator,
    String? caption,
    List<String>? images,
    List<String>? videos,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    String? shareLink,
    String? createdAt,
    String? authorUsername,
    String? authorName,
    bool? isOwnPost,
    bool? isPinned,
    bool? canPin,
  }) => Post(
    slug: slug ?? this.slug,
    postCreator: postCreator ?? this.postCreator,
    caption: caption ?? this.caption,
    images: images ?? this.images,
    videos: videos ?? this.videos,
    likesCount: likesCount ?? this.likesCount,
    commentsCount: commentsCount ?? this.commentsCount,
    isLiked: isLiked ?? this.isLiked,
    shareLink: shareLink ?? this.shareLink,
    createdAt: createdAt ?? this.createdAt,
    authorUsername: authorUsername ?? this.authorUsername,
    authorName: authorName ?? this.authorName,
    isOwnPost: isOwnPost ?? this.isOwnPost,
    isPinned: isPinned ?? this.isPinned,
    canPin: canPin ?? this.canPin,
  );

  factory Post.fromRawJson(String str) => Post.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    slug: json["slug"],
    postCreator: json["post_creator"] == null
        ? null
        : PostCreator.fromJson(json["post_creator"]),
    caption: json["caption"],
    images: json["images"] == null
        ? []
        : List<String>.from(json["images"]!.map((x) => x)),
    videos: json["videos"] == null
        ? []
        : List<String>.from(json["videos"]!.map((x) => x)),
    likesCount: json["likes_count"],
    commentsCount: json["comments_count"],
    isLiked: json["is_liked"],
    shareLink: json["share_link"],
    createdAt: json["created_at"],
    authorUsername: json["author"] is Map ? json["author"]["username"] : null,
    authorName: json["author"] is Map ? json["author"]["name"] : null,
    isOwnPost: json["is_own_post"],
    isPinned: json["is_pinned"],
    canPin: json["can_pin"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "post_creator": postCreator?.toJson(),
    "caption": caption,
    "images": images == null ? [] : List<dynamic>.from(images!.map((x) => x)),
    "videos": videos == null ? [] : List<dynamic>.from(videos!.map((x) => x)),
    "likes_count": likesCount,
    "comments_count": commentsCount,
    "is_liked": isLiked,
    "share_link": shareLink,
    "created_at": createdAt,
  };
}

class PostCreator {
  String? slug;
  String? name;
  String? avatar;
  bool? isClub;
  bool? isFollowing;

  PostCreator({
    this.slug,
    this.name,
    this.avatar,
    this.isClub,
    this.isFollowing,
  });

  PostCreator copyWith({
    String? slug,
    String? name,
    String? avatar,
    bool? isClub,
    bool? isFollowing,
  }) => PostCreator(
    slug: slug ?? this.slug,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    isClub: isClub ?? this.isClub,
    isFollowing: isFollowing ?? this.isFollowing,
  );

  factory PostCreator.fromRawJson(String str) =>
      PostCreator.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PostCreator.fromJson(Map<String, dynamic> json) => PostCreator(
    slug: json["slug"],
    name: json["name"],
    avatar: json["avatar"],
    isClub: json["is_club"],
    isFollowing: json["is_following"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "name": name,
    "avatar": avatar,
    "is_club": isClub,
    "is_following": isFollowing,
  };
}
