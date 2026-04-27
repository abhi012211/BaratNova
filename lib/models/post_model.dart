class Post {
  final int id;
  final int userId;
  final String title;
  final String body;
  final String? userName;
  final String? userHandle;
  final String? userAvatar;
  final String? location;
  final String? postImage;
  final int? likes;
  final int? comments;
  final int? reposts;
  final int? views;
  final String? timestamp;
  final bool isReposted;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.userName,
    this.userHandle,
    this.userAvatar,
    this.location,
    this.postImage,
    this.likes,
    this.comments,
    this.reposts,
    this.views,
    this.timestamp,
    this.isReposted = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  Post copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    String? userName,
    String? userHandle,
    String? userAvatar,
    String? location,
    String? postImage,
    int? likes,
    int? comments,
    int? reposts,
    int? views,
    String? timestamp,
    bool? isReposted,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      userName: userName ?? this.userName,
      userHandle: userHandle ?? this.userHandle,
      userAvatar: userAvatar ?? this.userAvatar,
      location: location ?? this.location,
      postImage: postImage ?? this.postImage,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      reposts: reposts ?? this.reposts,
      views: views ?? this.views,
      timestamp: timestamp ?? this.timestamp,
      isReposted: isReposted ?? this.isReposted,
    );
  }
}
