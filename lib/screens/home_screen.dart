import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'profile_screen.dart';
import '../providers/post_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/skeleton_post_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;

  static const List<String> _tabs = ['Post', 'Nova', 'News', 'Article'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(postProvider.notifier).loadMorePosts();
      }
    });

    // Get location and initial posts on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).getCurrentLocation();
      ref.read(postProvider.notifier).refreshPosts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    await ref.read(postProvider.notifier).refreshPosts();
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);
    final postState = ref.watch(postProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.white : const Color(0xFF001F54);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 16,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
        centerTitle: true,
        title: RichText(
          text: TextSpan(
            style: GoogleFonts.lora(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: primaryColor,
            ),
            children: [
              const TextSpan(text: 'BHARATN'),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Icon(
                    Icons.radio_button_checked,
                    size: 17,
                    color: primaryColor,
                  ),
                ),
              ),
              const TextSpan(text: 'VA'),
            ],
          ),
        ),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: GestureDetector(
              onTap: () => _showLocationSelectionDialog(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      locationState.isLoading
                          ? 'Detecting...'
                          : (locationState.city ?? 'Mumbai'),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorColor: primaryColor,
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: isDark ? Colors.white10 : Colors.grey.shade200,
          labelColor: primaryColor,
          unselectedLabelColor: Colors.grey.shade400,
          labelStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          if (tab == 'Post') {
            return _buildPostFeed(postState);
          } else {
            return _buildPlaceholderTab(tab);
          }
        }).toList(),
      ),
      floatingActionButton: Container(
        height: 60,
        width: 60,
        margin: const EdgeInsets.only(top: 20),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF001F54).withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () async {
            HapticFeedback.mediumImpact();
            final ImagePicker picker = ImagePicker();
            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
            if (image != null && mounted) {
              _showCreatePostSheet(context, image);
            } else if (mounted) {
              _showCreatePostSheet(context, null);
            }
          },
          shape: const CircleBorder(),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF00307A), Color(0xFF001F54)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        height: 72,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1A1A1A).withOpacity(0.8)
              : Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: BottomAppBar(
              color: Colors.transparent,
              shape: const CircularNotchedRectangle(),
              notchMargin: 12.0,
              elevation: 0,
              padding: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side items
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBottomNavItem(
                            0,
                            Icons.home_filled,
                            Icons.home_outlined,
                          ),
                          _buildBottomNavItem(
                            1,
                            Icons.search,
                            Icons.search_outlined,
                          ),
                          _buildTextNavItem(2, 'BN'),
                        ],
                      ),
                    ),
                    // Space for FAB
                    const SizedBox(width: 45),
                    // Right side items
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBottomNavItem(
                            3,
                            Icons.play_circle_filled,
                            Icons.play_circle_outline,
                          ),
                          _buildBottomNavItem(
                            4,
                            Icons.notifications,
                            Icons.notifications_none,
                          ),
                          _buildProfileNavItem(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentIndex = index);
      },
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive
                  ? (isDark ? Colors.white.withOpacity(0.1) : const Color(0xFF001F54).withOpacity(0.05))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              transform: Matrix4.identity()
                ..scale(isActive ? 1.25 : 1.0)
                ..rotateZ(isActive ? -0.05 : 0),
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: isActive
                      ? [const Color(0xFF00C6FF), const Color(0xFF0072FF)]
                      : [Colors.grey.shade400, Colors.grey.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: Icon(
                  isActive ? activeIcon : inactiveIcon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextNavItem(int index, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? (isDark ? Colors.white.withOpacity(0.1) : const Color(0xFF001F54).withOpacity(0.05))
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              transform: Matrix4.identity()..scale(isActive ? 1.15 : 1.0),
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: isActive
                      ? [const Color(0xFF00C6FF), const Color(0xFF0072FF)]
                      : [Colors.grey.shade400, Colors.grey.shade400],
                ).createShader(bounds),
                child: Text(
                  text,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileNavItem() {
    bool isActive = _currentIndex == 5;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: isActive ? 30 : 26,
            height: isActive ? 30 : 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? const Color(0xFF0072FF) : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF00C6FF).withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage('https://i.pravatar.cc/150?u=me'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: isActive ? 5 : 0.0,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF001F54),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationSelectionDialog(BuildContext context) {
    final locationState = ref.read(locationProvider);
    final TextEditingController cityController = TextEditingController(
      text: locationState.city ?? 'Mumbai',
    );

    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primaryColor = isDark ? Colors.white : const Color(0xFF001F54);
        return AlertDialog(
        title: Text(
          'Select Location',
          style: GoogleFonts.outfit(
            fontSize: MediaQuery.of(context).size.width * 0.05,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter your city',
                style: GoogleFonts.inter(
                  fontSize: MediaQuery.of(context).size.width * 0.035,
                  color: isDark ? Colors.white70 : Colors.grey.shade600,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.width * 0.04),
              TextField(
                controller: cityController,
                decoration: InputDecoration(
                  hintText: 'e.g., Delhi, Mumbai, Bangalore',
                  prefixIcon: Icon(
                    Icons.location_on,
                    color: primaryColor,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: primaryColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    ref.read(locationProvider.notifier).getCurrentLocation();
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.my_location, color: primaryColor),
                  label: Text(
                    'Auto-detect My Location',
                    style: GoogleFonts.inter(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Popular Cities',
                style: GoogleFonts.inter(
                  fontSize: MediaQuery.of(context).size.width * 0.035,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.width * 0.02),
              Wrap(
                spacing: MediaQuery.of(context).size.width * 0.02,
                runSpacing: MediaQuery.of(context).size.width * 0.02,
                children: [
                  _buildCityChip('Mumbai', context),
                  _buildCityChip('Delhi', context),
                  _buildCityChip('Bangalore', context),
                  _buildCityChip('Chennai', context),
                  _buildCityChip('Kolkata', context),
                  _buildCityChip('Hyderabad', context),
                  _buildCityChip('Pune', context),
                  _buildCityChip('Ahmedabad', context),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final selectedCity = cityController.text.trim();
              if (selectedCity.isNotEmpty) {
                ref
                    .read(locationProvider.notifier)
                    .setManualLocation(selectedCity);
                ref.read(postProvider.notifier).setLocation(selectedCity);
                ref.read(postProvider.notifier).refreshPosts();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1DA1F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Confirm',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );
}

  Widget _buildCityChip(String city, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return ActionChip(
      label: Text(
        city,
        style: GoogleFonts.inter(
          fontSize: screenWidth * 0.032,
          fontWeight: FontWeight.w500,
        ),
      ),
      onPressed: () {
        ref.read(locationProvider.notifier).setManualLocation(city);
        ref.read(postProvider.notifier).setLocation(city);
        ref.read(postProvider.notifier).refreshPosts();
        Navigator.pop(context);
      },
      backgroundColor: Colors.grey.shade100,
      side: BorderSide(color: Colors.grey.shade300),
    );
  }

  Widget _buildPostFeed(PostState state) {
    return SmartRefresher(
      controller: _refreshController,
      onRefresh: _onRefresh,
      header: const ClassicHeader(
        completeText: 'Updated',
        releaseText: 'Release to refresh',
        refreshingText: 'Fetching...',
      ),
      child: state.isLoading && state.posts.isEmpty
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (_, _) => const SkeletonPostCard(),
            )
          : state.hasError
          ? Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        state.errorMessage ?? 'Failed to load posts',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _onRefresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : state.posts.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.post_add, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'No posts to show',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < state.posts.length) {
                  return PostCard(post: state.posts[index]);
                } else {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            ),
    );
  }

  Widget _buildPlaceholderTab(String tabName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            '$tabName section is coming soon',
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showCreatePostSheet(BuildContext context, XFile? image) {
    final textController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primaryColor = isDark ? Colors.white : const Color(0xFF001F54);
        return Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.outfit(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (textController.text.isNotEmpty) {
                        ref.read(postProvider.notifier).createPost(
                          body: textController.text,
                          imagePath: image?.path,
                        );
                        Navigator.pop(context);
                        HapticFeedback.lightImpact();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: Text(
                      'Post',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=me'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: textController,
                            maxLines: null,
                            autofocus: true,
                            style: GoogleFonts.inter(fontSize: 18),
                            decoration: InputDecoration(
                              hintText: "What's happening?",
                              hintStyle: GoogleFonts.inter(color: Colors.grey),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (image != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 20, left: 52),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.file(
                                File(image.path),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
}
