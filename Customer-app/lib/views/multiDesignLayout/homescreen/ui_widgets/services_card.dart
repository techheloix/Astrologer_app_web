import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ImageTileButton extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? description;
  final bool? isAssetImage;
  final VoidCallback onTap;
  final Color titleColor;
  final Color arrowColor;

  const ImageTileButton({
    Key? key,
    required this.imageUrl,
    required this.title,
    required this.onTap,
    this.isAssetImage = false,
    this.description,
    this.titleColor = const Color(0xFF8B0000),
    this.arrowColor = const Color(0xFF8B0000),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            height: 10.h,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? darkCardColor : lightCardColor,
              border: Border.all(
                  color: isDark
                      ? darkBorderColor
                      : primarylightColor.withValues(alpha: 0.5),
                  width: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (isAssetImage == true) ...[
                  SizedBox(
                    width: 55,
                    height: 55,
                    child: Image.asset(
                      imageUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    width: 55,
                    height: 55,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      placeholder: (context, url) =>
                          const _SkeletonPlaceholder(),
                      errorWidget: (context, url, error) => Icon(
                        Icons.broken_image_outlined,
                        size: 36,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isDark ? Colors.white : titleColor,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ).tr(),
                      if (description != null && description!.isNotEmpty) ...[
                        Text(
                          description!,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ).tr(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 20,
            height: 20,
            margin: EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDark ? primarylightColor : arrowColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white : Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonPlaceholder extends StatelessWidget {
  const _SkeletonPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade50,
        duration: const Duration(seconds: 1),
      ),
      child: Bone.square(
        size: 60,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
