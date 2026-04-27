import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui' as ui;
import '../models/post_model.dart';

class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Post',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (User info)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'avatar_${post.id}_${post.userName}',
                        child: CircleAvatar(
                          radius: 24,
                          backgroundImage: post.userAvatar != null
                              ? NetworkImage(post.userAvatar!)
                              : null,
                          child: post.userAvatar == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                post.userName ?? 'User',
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified,
                                size: 16,
                                color: Color(0xFF001F54),
                              ),
                            ],
                          ),
                          Text(
                            post.userHandle ?? '@user',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF536471),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Body Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    post.body,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      height: 1.5,
                      color: isDark
                          ? Colors.white.withOpacity(0.95)
                          : Colors.black87,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Post Image
                if (post.postImage != null)
                  Hero(
                    tag: 'post_image_${post.id}',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: post.postImage!.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: post.postImage!,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(post.postImage!),
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Metadata (Time and Views)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    '${post.timestamp} • ${post.views} Views',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF536471),
                      fontSize: 14,
                    ),
                  ),
                ),

                const Divider(height: 32, indent: 16, endIndent: 16),

                // Stats (Likes, Reposts, etc)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      _buildStat(context, post.likes.toString(), 'Likes'),
                      const SizedBox(width: 24),
                      _buildStat(context, post.reposts.toString(), 'Reposts'),
                      const SizedBox(width: 24),
                      _buildStat(context, post.comments.toString(), 'Comments'),
                    ],
                  ),
                ),

                const Divider(height: 32, indent: 16, endIndent: 16),
              ],
            ),
          ),

          // Bottom Interaction Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).scaffoldBackgroundColor.withOpacity(0.8),
                    border: Border(
                      top: BorderSide(
                        color: isDark ? Colors.white10 : Colors.black12,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            'Post your reply',
                            style: GoogleFonts.inter(
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.favorite_border,
                        color: Color(0xFF536471),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.share_outlined,
                        color: Color(0xFF536471),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
              fontSize: 15,
            ),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: label,
            style: GoogleFonts.inter(
              color: isDark ? Colors.white70 : const Color(0xFF536471),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
