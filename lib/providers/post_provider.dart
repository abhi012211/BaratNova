import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/post_model.dart';

class PostState {
  final List<Post> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final String? errorMessage;
  final bool hasReachedMax;
  final String? selectedLocation;

  PostState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasError = false,
    this.errorMessage,
    this.hasReachedMax = false,
    this.selectedLocation,
  });

  PostState copyWith({
    List<Post>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    String? errorMessage,
    bool? hasReachedMax,
    String? selectedLocation,
  }) {
    return PostState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      selectedLocation: selectedLocation ?? this.selectedLocation,
    );
  }
}

class PostNotifier extends StateNotifier<PostState> {
  PostNotifier() : super(PostState());

  int _currentPage = 1;
  String? _currentLocation;

  Future<void> _fetchPosts({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      state = state.copyWith(
        isLoading: true,
        hasError: false,
        errorMessage: null,
        hasReachedMax: false,
      );
    } else {
      if (state.isLoadingMore || state.hasReachedMax) return;
      state = state.copyWith(isLoadingMore: true);
    }

    try {
      final dio = Dio();
      final response = await dio.get(
        'https://jsonplaceholder.typicode.com/posts',
        queryParameters: {'_page': _currentPage, '_limit': 10},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        List<Post> newPosts = data.map((json) => Post.fromJson(json)).toList();

        // Enhance dummy data for premium UI
        newPosts = newPosts.map((post) {
          final randomUserIndex = post.id % 10;
          return post.copyWith(
            userName: _userNames[randomUserIndex],
            userHandle: _userHandles[randomUserIndex],
            userAvatar: _avatarUrls[randomUserIndex],
            location: '${_currentLocation ?? 'Mumbai'}, India',
            postImage: post.id % 2 == 0 ? _imageUrls[post.id % 5] : null,
            likes: (post.id * 42) % 1000,
            comments: (post.id * 17) % 100,
            reposts: (post.id * 8) % 50,
            views: (post.id * 123) % 500,
            timestamp: _timeStamps[post.id % 3],
            isReposted: post.id % 7 == 0,
          );
        }).toList();

        if (isRefresh) {
          state = state.copyWith(posts: newPosts, isLoading: false);
        } else {
          final allPosts = [...state.posts, ...newPosts];
          state = state.copyWith(
            posts: allPosts,
            isLoadingMore: false,
            hasReachedMax: newPosts.length < 10,
          );
        }
        _currentPage++;
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      // Fallback to premium local data if API fails
      List<Post> fallbackPosts = List.generate(10, (index) {
        final id = (_currentPage - 1) * 10 + index + 1;
        final randomUserIndex = id % 10;
        return Post(
          id: id,
          userId: id % 10 + 1,
          title: 'BharatNova Update $id',
          body:
              'This is a premium fallback post. We are experiencing high traffic, but we want to ensure you still have a seamless experience viewing the UI.',
        ).copyWith(
          userName: _userNames[randomUserIndex],
          userHandle: _userHandles[randomUserIndex],
          userAvatar: _avatarUrls[randomUserIndex],
          location: '${_currentLocation ?? 'Mumbai'}, India',
          postImage: id % 2 == 0 ? _imageUrls[id % 5] : null,
          likes: (id * 42) % 1000,
          comments: (id * 17) % 100,
          reposts: (id * 8) % 50,
          views: (id * 123) % 500,
          timestamp: _timeStamps[id % 3],
          isReposted: id % 7 == 0,
        );
      });

      if (isRefresh) {
        state = state.copyWith(
          posts: fallbackPosts,
          isLoading: false,
          hasError: false,
        );
      } else {
        final allPosts = [...state.posts, ...fallbackPosts];
        state = state.copyWith(
          posts: allPosts,
          isLoadingMore: false,
          hasReachedMax: false, // Allow endless scrolling of fallback data
        );
      }
      _currentPage++;
    }
  }

  Future<void> refreshPosts() async {
    await _fetchPosts(isRefresh: true);
  }

  Future<void> loadMorePosts() async {
    await _fetchPosts();
  }

  void setLocation(String location) {
    _currentLocation = location;
    state = state.copyWith(selectedLocation: location);
  }

  void createPost({required String body, String? imagePath}) {
    final newPost = Post(
      id: state.posts.length + 1,
      userId: 1,
      title: 'New Post',
      body: body,
    ).copyWith(
      userName: 'Vaishnavi Gupta',
      userHandle: '@vaishnavi_v',
      userAvatar: 'https://i.pravatar.cc/150?u=me',
      location: '${_currentLocation ?? 'Mumbai'}, India',
      postImage: imagePath, // In a real app, this would be a file path or uploaded URL
      likes: 0,
      comments: 0,
      reposts: 0,
      views: 0,
      timestamp: 'Just now',
      isReposted: false,
    );

    state = state.copyWith(posts: [newPost, ...state.posts]);
  }

  // Premium Dummy Data
  static const List<String> _userNames = [
    'Revanth Reddy',
    'Priya Sharma',
    'Amit Patel',
    'Neha Gupta',
    'Rahul Kumar',
    'Anjali Singh',
    'Vikram Malhotra',
    'Kavya Reddy',
    'Arjun Nair',
    'Divya Menon',
  ];

  static const List<String> _userHandles = [
    '@Reva_reddy852',
    '@Priya_Sharma123',
    '@Amit_Patel456',
    '@Neha_Gupta789',
    '@Rahul_Kumar012',
    '@Anjali_Singh345',
    '@Vikram_Malhotra678',
    '@Kavya_Reddy901',
    '@Arjun_Nair234',
    '@Divya_Menon567',
  ];

  static const List<String> _avatarUrls = [
    'https://i.pravatar.cc/150?u=1',
    'https://i.pravatar.cc/150?u=2',
    'https://i.pravatar.cc/150?u=3',
    'https://i.pravatar.cc/150?u=4',
    'https://i.pravatar.cc/150?u=5',
    'https://i.pravatar.cc/150?u=6',
    'https://i.pravatar.cc/150?u=7',
    'https://i.pravatar.cc/150?u=8',
    'https://i.pravatar.cc/150?u=9',
    'https://i.pravatar.cc/150?u=10',
  ];

  static const List<String> _imageUrls = [
    'https://picsum.photos/seed/post1/600/400',
    'https://picsum.photos/seed/post2/600/400',
    'https://picsum.photos/seed/post3/600/400',
    'https://picsum.photos/seed/post4/600/400',
    'https://picsum.photos/seed/post5/600/400',
  ];

  static const List<String> _timeStamps = ['12m', '2h', '1h'];
}

final postProvider = StateNotifierProvider<PostNotifier, PostState>(
  (ref) => PostNotifier(),
);
