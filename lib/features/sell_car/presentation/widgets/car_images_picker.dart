import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';

/// Picked photos with a remove (x) button each, then the add tile
/// (Five.pdf). The add tile disappears at [maxImages].
class CarImagesPicker extends StatelessWidget {
  const CarImagesPicker({
    super.key,
    required this.images,
    required this.onAdd,
    required this.onRemove,
    this.maxImages = 5,
  });

  final List<XFile> images;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final int maxImages;

  @override
  Widget build(BuildContext context) {
    final size = 78.r;
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: [
        for (var i = 0; i < images.length; i++)
          _ImageTile(
            path: images[i].path,
            size: size,
            onRemove: () => onRemove(i),
          ),
        if (images.length < maxImages)
          Semantics(
            button: true,
            label: "Add car image",
            child: InkWell(
              key: const Key("add_car_image"),
              borderRadius: .circular(10.r),
              onTap: onAdd,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: .circular(10.r),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    "assets/svgs/add-photo.svg",
                    width: 26.r,
                    colorFilter: const .mode(AppColors.drawerColor, .srcIn),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.path,
    required this.size,
    required this.onRemove,
  });

  final String path;
  final double size;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: .circular(10.r),
              child: Image.file(
                File(path),
                fit: .cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.greyColor,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
          ),
          Positioned(
            top: 3.r,
            right: 3.r,
            child: Tooltip(
              message: "Remove image",
              child: InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: Container(
                  padding: .all(2.r),
                  decoration: const BoxDecoration(
                    color: AppColors.redColor,
                    shape: .circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 14.r,
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Choose an image source" sheet: Gallery or Camera.
Future<ImageSource?> showImageSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: .only(bottom: 24.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            Text("Choose an image source", style: AppFonts.font16DarkSemiBold),
            verticalSpace(20),
            Row(
              mainAxisAlignment: .spaceEvenly,
              children: [
                _SourceButton(
                  label: "Gallery",
                  iconAsset: "assets/svgs/gallery.svg",
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
                _SourceButton(
                  label: "Camera",
                  iconAsset: "assets/svgs/camera.svg",
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(10.r),
      child: Padding(
        padding: .all(10.r),
        child: Column(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 28.r,
              colorFilter: const .mode(AppColors.primaryColor, .srcIn),
            ),
            verticalSpace(6),
            Text(label, style: AppFonts.font14DarkRegular),
          ],
        ),
      ),
    );
  }
}
