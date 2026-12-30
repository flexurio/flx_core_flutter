import 'package:flutter/material.dart';
import 'package:flx_core_flutter/flx_core_flutter.dart';
import 'package:gap/gap.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({
    required this.title,
    required this.subtitle,
    required this.onLogout,
    required this.onChangePassword,
    this.withAppearance = false,
    this.showChangePassword = true,
    this.avatarUrl,
    this.onProfileTap,
    super.key,
    this.padding,
    this.onUpdateWeb,
  });

  final double? padding;
  final String title;
  final String subtitle;
  final String? avatarUrl;
  final void Function(BuildContext context)? onProfileTap;
  final void Function() onLogout;
  final void Function(BuildContext context) onChangePassword;
  final bool withAppearance;
  final bool showChangePassword;
  final VoidCallback? onUpdateWeb;

  static void showProfilePopUp({
    required BuildContext context,
    required String title,
    required String subtitle,
    required void Function() onLogout,
    required void Function(BuildContext context) onChangePassword,
    String? avatarUrl,
    void Function(BuildContext context)? onProfileTap,
    bool withAppearance = false,
    bool showChangePassword = true,
    VoidCallback? onUpdateWeb,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => _PopUpDialogProfile(
        title,
        subtitle,
        onLogout,
        onChangePassword,
        avatarUrl: avatarUrl,
        onProfileTap: onProfileTap,
        withAppearance: withAppearance,
        showChangePassword: showChangePassword,
        onUpdateWeb: onUpdateWeb,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(padding ?? 8),
      child: GestureDetector(
        onTap: () {
          showDialog<void>(
            context: context,
            builder: (context) => _PopUpDialogProfile(
              title,
              subtitle,
              onLogout,
              onChangePassword,
              avatarUrl: avatarUrl,
              onProfileTap: onProfileTap,
              withAppearance: withAppearance,
              showChangePassword: showChangePassword,
              onUpdateWeb: onUpdateWeb,
            ),
          );
        },
        child: ClipOval(
          child: SizedBox(
            width: 44,
            height: 44,
            child: _AccountAvatarImage(
              avatarUrl: avatarUrl,
              width: 44,
              height: 44,
            ),
          ),
        ),
      ),
    );
  }
}

class AvatarNameEmail extends StatelessWidget {
  const AvatarNameEmail({
    required this.title,
    required this.subtitle,
    required this.onLogout,
    required this.onChangePassword,
    required this.isOnPop,
    this.avatarWidth = 70,
    this.avatarUrl,
    this.onProfileTap,
    this.withAppearance = false,
    this.showChangePassword = true,
    this.onUpdateWeb,
    super.key,
  });

  final double avatarWidth;
  final String title;
  final String subtitle;
  final String? avatarUrl;
  final void Function(BuildContext context)? onProfileTap;
  final void Function() onLogout;
  final void Function(BuildContext context) onChangePassword;
  final bool isOnPop;
  final bool withAppearance;
  final bool showChangePassword;
  final VoidCallback? onUpdateWeb;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: isOnPop
              ? null
              : () {
                  showDialog<void>(
                    context: context,
                    builder: (context) => _PopUpDialogProfile(
                      title,
                      subtitle,
                      onLogout,
                      onChangePassword,
                      avatarUrl: avatarUrl,
                      onProfileTap: onProfileTap,
                      withAppearance: withAppearance,
                      showChangePassword: showChangePassword,
                      onUpdateWeb: onUpdateWeb,
                    ),
                  );
                },
          child: ClipOval(
            child: SizedBox(
              width: avatarWidth,
              height: avatarWidth,
              child: _AccountAvatarImage(
                avatarUrl: avatarUrl,
                width: avatarWidth,
                height: avatarWidth,
              ),
            ),
          ),
        ),
        const Gap(24),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountAvatarImage extends StatelessWidget {
  const _AccountAvatarImage({
    required this.avatarUrl,
    this.width,
    this.height,
  });

  final String? avatarUrl;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl?.trim() ?? '';
    final fallback = Image.asset(
      'asset/image/avatar.png',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );

    if (url.isEmpty) {
      return fallback;
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

class _PopUpDialogProfile extends StatelessWidget {
  const _PopUpDialogProfile(
    this.title,
    this.subtitle,
    this.onLogout,
    this.onChangePassword, {
    this.avatarUrl,
    this.onProfileTap,
    this.withAppearance = false,
    this.showChangePassword = true,
    this.onUpdateWeb,
  });

  final String title;
  final String subtitle;
  final String? avatarUrl;
  final void Function(BuildContext context)? onProfileTap;
  final void Function() onLogout;
  final void Function(BuildContext context) onChangePassword;
  final bool withAppearance;
  final bool showChangePassword;
  final VoidCallback? onUpdateWeb;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusPopup),
      ),
      contentPadding: EdgeInsets.zero,
      children: [
        const Gap(12),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: paddingHorizontalPage,
            vertical: 12,
          ),
          child: AvatarNameEmail(
            isOnPop: true,
            onLogout: onLogout,
            onChangePassword: onChangePassword,
            title: title,
            subtitle: subtitle,
            avatarUrl: avatarUrl,
            onProfileTap: onProfileTap,
            withAppearance: withAppearance,
            showChangePassword: showChangePassword,
            onUpdateWeb: onUpdateWeb,
          ),
        ),
        const Gap(12),
        if (onProfileTap != null) ...[
          const Divider(height: 0),
          _ListMenu(
            color: Colors.orange,
            icon: const Icon(Icons.account_box),
            label: 'Profile',
            onTap: () {
              final hostContext = Navigator.of(context).context;
              Navigator.pop(context);
              onProfileTap!(hostContext);
            },
          ),
        ],
        if (withAppearance) ...[
          const Divider(height: 0),
          _ListMenu(
            color: const Color(0xFF7C4DFF),
            icon: const Icon(Icons.tune),
            label: 'Appearance',
            onTap: () => showAppearanceDialog(context: context),
          ),
        ],
        if (showChangePassword) ...[
          const Divider(height: 0),
          _ListMenu(
            color: Colors.green,
            icon: const Icon(Icons.key),
            label: 'Change Password',
            onTap: () => onChangePassword(context),
          ),
        ],
        if (onUpdateWeb != null) ...[
          const Divider(height: 0),
          _ListMenu(
            color: Colors.green,
            icon: const Icon(Icons.refresh),
            label: 'Update Web',
            onTap: () {
              Navigator.pop(context);
              onUpdateWeb?.call();
            },
          ),
        ],
        const Divider(height: 0),
        _ListMenu(
          color: Colors.red,
          icon: const Icon(Icons.exit_to_app),
          label: 'Log out',
          onTap: () async {
            final logout = await showDialogLogout(context: context);
            if ((logout ?? false) && context.mounted) {
              onLogout();
              Navigator.pop(context);
            }
          },
        ),
        const Gap(12),
      ],
    );
  }
}

class _ListMenu extends StatelessWidget {
  const _ListMenu({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.color,
  });

  final String label;
  final Icon icon;
  final Color color;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: paddingHorizontalPage,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.lighten(.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: IconTheme(
                data: const IconThemeData(
                  color: Colors.white,
                ),
                child: icon,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
  }
}
