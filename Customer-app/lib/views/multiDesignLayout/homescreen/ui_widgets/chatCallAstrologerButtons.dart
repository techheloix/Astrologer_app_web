import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class ChatCallAstrologerButtons extends StatelessWidget {
  final VoidCallback onGuidanceTap;
  final VoidCallback onChatTap;
  final VoidCallback onCallTap;

  const ChatCallAstrologerButtons({
    Key? key,
    required this.onGuidanceTap,
    required this.onChatTap,
    required this.onCallTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 5.w, 4.w, 2.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(5.w, 5.w, 5.w, 4.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [Color(0xFF3A2410), Color(0xFF1F1A12)]
                : [Color(0xFFFFF3DC), Color(0xFFFFE3D0)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primarylightColor.withValues(alpha: isDark ? 0.35 : 0.25),
            width: 0.6,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primarylightColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '✨ First Session with Astrologer is FREE!',
                style: TextStyle(
                  color: primarylightColor,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ).tr(),
            ),
            SizedBox(height: 3.w),
            Text(
              'Talk to Astrologers',
              style: TextStyle(
                color: isDark ? Colors.white : Color(0xFF1A1A1A),
                fontSize: 21.sp,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ).tr(),
            Text(
              'right now.',
              style: TextStyle(
                color: primarylightColor,
                fontSize: 21.sp,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ).tr(),
            SizedBox(height: 1.5.w),
            Text(
              'Connect with verified experts. Get instant guidance for career, marriage, love & finance.',
              style: TextStyle(
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w400,
                height: 1.3,
              ),
            ).tr(),
            SizedBox(height: 4.w),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onGuidanceTap,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.5.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primarylightColor, primarylightColor.withValues(alpha: 0.75)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: primarylightColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 20),
                      SizedBox(width: 2.5.w),
                      Expanded(
                        child: Text(
                          'Get Instant Guidance',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ).tr(),
                      ),
                      Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 3.w),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    isDark: isDark,
                    icon: Icons.chat_bubble_rounded,
                    title: 'Chat with Astrologer',
                    subtitle: 'First session free',
                    onTap: onChatTap,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: _ActionButton(
                    isDark: isDark,
                    icon: Icons.call_rounded,
                    title: 'Call with Astrologer',
                    subtitle: 'Talk to experts instantly',
                    onTap: onCallTap,
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.5.w),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TrustBadge(
                    isDark: isDark,
                    icon: Icons.lock_outline_rounded,
                    label: '100% Private'),
                _TrustBadge(
                    isDark: isDark,
                    icon: Icons.verified_rounded,
                    label: 'Verified Experts'),
                _TrustBadge(
                    isDark: isDark,
                    icon: Icons.shield_outlined,
                    label: 'Safe Payments'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionButton({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.5.w),
          decoration: BoxDecoration(
            color: isDark ? darkCardColor : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.0 : 0.06),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primarylightColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              SizedBox(height: 2.5.w),
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : Color(0xFF1A1A1A),
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                maxLines: 2,
              ).tr(),
              SizedBox(height: 1.w),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ).tr(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;

  const _TrustBadge({
    required this.isDark,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Color(0xff43a047)),
        SizedBox(width: 1.w),
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
          ),
        ).tr(),
      ],
    );
  }
}
