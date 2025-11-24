import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/custom_card.dart';
import '../../core/utils/child_color_helper.dart';
import '../../models/child.dart';
import 'child_home_screen.dart';

class ChildSelectionScreen extends StatefulWidget {
  const ChildSelectionScreen({super.key});

  @override
  State<ChildSelectionScreen> createState() => _ChildSelectionScreenState();
}

class _ChildSelectionScreenState extends State<ChildSelectionScreen> {
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final userData = await _storageService.getUserData();
    if (userData != null && mounted) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
    }
  }

  Widget _buildBase64Image(String base64String, String childName) {
    try {
      final base64Data = base64String.split(',').last;
      final imageBytes = base64Decode(base64Data);
      return Image.memory(
        imageBytes,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(childName);
        },
      );
    } catch (e) {
      return _buildPlaceholder(childName);
    }
  }

  Widget _buildPlaceholder(String childName) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          childName.isNotEmpty ? childName[0].toUpperCase() : '?',
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Chọn trẻ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<ChildViewModel>(
        builder: (context, childViewModel, _) {
          if (childViewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (childViewModel.children.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.child_care_outlined,
                    size: 80,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có trẻ nào',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vui lòng thêm trẻ trước',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadChildren,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chọn trẻ để bắt đầu',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chọn một trẻ để vào chế độ học tập',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...childViewModel.children.map((child) => _buildChildCard(child)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChildCard(Child child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: CustomCard(
        onTap: () {
          // Select child and navigate to child home screen
          final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
          childViewModel.selectChild(child);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const ChildHomeScreen(),
            ),
          );
        },
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: child.avatarUrl == null
                    ? ChildColorHelper.getGradientForChild(child.id)
                    : null,
                color: child.avatarUrl != null
                    ? AppColors.backgroundWhite
                    : null,
                borderRadius: BorderRadius.circular(18),
                border: child.avatarUrl != null
                    ? Border.all(
                        color: ChildColorHelper.getColorForChild(child.id).withValues(alpha: 0.3),
                        width: 2,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: (child.avatarUrl == null
                            ? ChildColorHelper.getColorForChild(child.id)
                            : AppColors.primaryBlue)
                        .withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: child.avatarUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: child.avatarUrl!.startsWith('data:')
                          ? _buildBase64Image(child.avatarUrl!, child.name)
                          : Image.network(
                              child.avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholder(child.name);
                              },
                            ),
                    )
                  : Center(
                      child: Text(
                        child.name.isNotEmpty ? child.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 20),
            // Child info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.cake_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${child.age} tuổi',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (child.totalPoints != null) ...[
                        const SizedBox(width: 16),
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.secondaryOrange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${child.totalPoints} điểm',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.secondaryOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Arrow icon
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

