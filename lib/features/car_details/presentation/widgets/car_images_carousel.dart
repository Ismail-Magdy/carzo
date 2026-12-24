import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/custom_progress_indicator.dart';

/// Swipeable car photos with page dots (the active dot is a wide pill).
class CarImagesCarousel extends StatefulWidget {
  const CarImagesCarousel({super.key, required this.images});

  final List<String> images;

  @override
  State<CarImagesCarousel> createState() => _CarImagesCarouselState();
}

class _CarImagesCarouselState extends State<CarImagesCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return _CarImageFrame(child: _logoPlaceholder());
    }

    return Column(
      children: [
        // Images
        SizedBox(
          height: 175.h,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) => Padding(
              padding: .symmetric(horizontal: 4.w),
              child: _CarImageFrame(
                child: CachedNetworkImage(
                  imageUrl: widget.images[index],
                  fit: .cover,
                  width: .infinity,
                  placeholder: (context, url) =>
                      const Center(child: CustomProgressIndicator()),
                  errorWidget: (context, url, error) => _logoPlaceholder(),
                ),
              ),
            ),
          ),
        ),
        //
        verticalSpace(14),
        // Dots
        if (widget.images.length > 1)
          Row(
            mainAxisAlignment: .center,
            children: List.generate(widget.images.length, (index) {
              final isActive = index == _currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: .symmetric(horizontal: 3.w),
                width: isActive ? 30.w : 8.w,
                height: 8.h,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryColor
                      : AppColors.greyColor,
                  borderRadius: .circular(10.r),
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _logoPlaceholder() => Center(
    child: Image.asset(
      "assets/images/master/carzo_logo.png",
      width: 140.w,
      fit: .contain,
    ),
  );
}

class _CarImageFrame extends StatelessWidget {
  const _CarImageFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 175.h,
      decoration: BoxDecoration(
        color: AppColors.secondaryGreyColor,
        borderRadius: .circular(15.r),
      ),
      clipBehavior: .antiAlias,
      child: child,
    );
  }
}
