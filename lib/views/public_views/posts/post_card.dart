import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../models/posts_models/post_model.dart';
import '../../../services/functions/show_image_preview.dart';
import '../../../utils/app_constants/app_images_constant.dart';
import '../../../utils/app_constants/app_theme_constants.dart';
import '../../../utils/app_constants/colors_constant.dart';
import 'edit_post_screen.dart';
import 'post_detail_screen.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final VoidCallback? onComment;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onDislike,
    this.onComment,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // التعديل والحذف لصاحب المنشور فقط (الأدمن لا يستخدم هذا التطبيق)
    final bool canEditOrDelete = post.isForMe == true;
    final images = post.images ?? [];
    return Card(
      color: AppColors.background,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: AppThemeConstants.borderRadius),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== رأس البوست =====
            Row(
              children: [
                InkWell(
                  onTap: post.isForMe == true
                      ? null
                      : () {
                          showImagePreview(
                            post.publisher?.profilePhoto != null
                                ? '${post.publisher!.profilePhoto}'
                                : AppImages.authBackground,
                          );
                        },
                  child: CircleAvatar(
                    backgroundImage: post.publisher?.profilePhoto != null
                        ? NetworkImage('${post.publisher!.profilePhoto}')
                        : AssetImage(AppImages.authBackground) as ImageProvider,
                    radius: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.publisher?.fullName ?? "اسم غير معروف",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                      ),
                      Text(
                        _getRoleName(post.publisherRole ?? ''),
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (canEditOrDelete)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        Get.to(() => EditPostScreen(post: post));
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context);
                      }
                    },
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('تعديل')),
                      PopupMenuItem(value: 'delete', child: Text('حذف')),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // ===== المحتوى النصي =====
            Text(post.content ?? '',
                style: TextStyle(fontSize: 15, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            // ===== الصور =====
            if (images.isNotEmpty)
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          showImagePreview('${images[i].url}');
                        },
                        child: ClipRRect(
                          borderRadius: AppThemeConstants.borderRadius,
                          child: CachedNetworkImage(
                            imageUrl: '${images[i].url}',
                            fit: BoxFit.cover,
                            width: 150,
                            placeholder: (context, url) =>
                                Container(color: AppColors.grey200),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.broken_image),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            // ===== أزرار التفاعل =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _actionButton(
                  icon: Icons.thumb_up_outlined,
                  count: post.countLikes ?? 0,
                  onTap: onLike,
                  color: AppColors.primary,
                ),
                _actionButton(
                  icon: Icons.thumb_down_outlined,
                  count: post.countDislikes ?? 0,
                  onTap: onDislike,
                  color: AppColors.error,
                ),
                _actionButton(
                  icon: Icons.comment_outlined,
                  count: post.countComments ?? 0,
                  onTap: onComment ??
                      () => Get.to(() => PostDetailScreen(postId: post.sId!)),
                  color: AppColors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===== دوال مساعدة =====

  Widget _actionButton({
    required IconData icon,
    required int count,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppThemeConstants.borderRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Text('$count', style: TextStyle(color: color)),
          ],
        ),
      ),
    );
  }

  // أدوار الناشرين الأربعة تبقى: المنشورات تظهر من كل المستخدمين
  String _getRoleName(String role) {
    switch (role) {
      case 'student':
        return 'طالب';
      case 'patient':
        return 'مريض';
      case 'overseer':
        return 'مشرف';
      case 'admin':
        return 'مدير';
      default:
        return role;
    }
  }

  // ===== تأكيد الحذف =====
  void _showDeleteConfirmation(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا المنشور؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}