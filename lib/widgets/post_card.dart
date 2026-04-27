import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:share_plus/share_plus.dart';
import '../screens/post_detail_screen.dart';
import '../models/post_model.dart';

class PostCard extends StatelessWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border: Border(
            bottom: BorderSide(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFFEFF3F4),
              width: 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Repost Header
            if (post.isReposted)
              Padding(
                padding: const EdgeInsets.only(left: 38, bottom: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.repeat,
                      size: 14,
                      color: Color(0xFF536471),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'You Reposted',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF536471),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with Hero
                  Hero(
                    tag: 'avatar_${post.id}_${post.userName}',
                    child: _buildAvatar(),
                  ),
                  const SizedBox(width: 12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Info Row
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                post.userName ?? 'User',
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 16,
                              color: Color(0xFF001F54),
                            ),
                            const Spacer(),
                            Text(
                              post.timestamp ?? '1d',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF536471),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.more_vert,
                              size: 18,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF536471),
                            ),
                          ],
                        ),

                        // Handle
                        Text(
                          post.userHandle ?? '@user',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF536471),
                            fontSize: 14,
                          ),
                        ),

                        // Location
                        if (post.location != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 14,
                                  color: Color(0xFF536471),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  post.location!,
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF536471),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 8),

                        // Post Body
                        Text(
                          post.body,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: isDark
                                ? Colors.white.withOpacity(0.9)
                                : Colors.black87,
                            height: 1.4,
                          ),
                        ),

                        // Post Image with Hero and Carousel Indicator
                        if (post.postImage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Stack(
                              children: [
                                Hero(
                                  tag: 'post_image_${post.id}',
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: post.postImage!.startsWith('http')
                                        ? CachedNetworkImage(
                                            imageUrl: post.postImage!,
                                            placeholder: (context, url) =>
                                                _buildImageShimmer(),
                                            errorWidget: (context, url, error) =>
                                                _buildImageError(),
                                            fit: BoxFit.cover,
                                          )
                                        : Image.file(
                                            File(post.postImage!),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                // Carousel Indicator
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(
                                      '1/1',
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 12),

                        // Interaction Row
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildAction(
                                context,
                                Icons.favorite_border,
                                post.likes?.toString() ?? '0',
                              ),
                              const SizedBox(width: 12),
                              _buildAction(
                                context,
                                Icons.chat_bubble_outline,
                                post.comments?.toString() ?? '0',
                              ),
                              const SizedBox(width: 12),
                              _buildAction(
                                context,
                                Icons.repeat,
                                post.reposts?.toString() ?? '0',
                              ),
                              const SizedBox(width: 12),
                              _buildAction(
                                context,
                                Icons.bar_chart,
                                post.views?.toString() ?? '0',
                              ),
                              const SizedBox(width: 12),
                              _buildAction(
                                context,
                                Icons.bookmark_border,
                                '20',
                              ),
                              const SizedBox(width: 12),
                              InkWell(
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  Share.share(
                                    '${post.body}\n\nShared from BharatNova',
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.share_outlined,
                                        size: 18,
                                        color: isDark
                                            ? Colors.white70
                                            : const Color(0xFF536471),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Share',
                                        style: GoogleFonts.inter(
                                          color: isDark
                                              ? Colors.white70
                                              : const Color(0xFF536471),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
      ),
      child: ClipOval(
        child: post.userAvatar != null
            ? CachedNetworkImage(
                imageUrl: post.userAvatar!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(color: Colors.white),
                ),
              )
            : const Icon(Icons.person, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildAction(BuildContext context, IconData icon, String count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final actionColor = isDark ? Colors.white70 : const Color(0xFF536471);

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 18, color: actionColor),
            const SizedBox(width: 4),
            Text(
              count,
              style: GoogleFonts.inter(
                color: actionColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 200,
        width: double.infinity,
        color: Colors.white,
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.grey.shade100,
      child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
    );
  }
}
