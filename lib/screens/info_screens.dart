import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/home_modern_widgets.dart';
import '../widgets/site_chrome.dart';

/// Modern "عن الموقع" (About) screen.
class AboutScreen extends StatelessWidget {
  const AboutScreen({
    super.key,
    required this.repository,
    required this.categories,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const highlights = [
      (Icons.forum_outlined, 'حوارات موثقة', 'مناظرات وحوارات علمية رصينة'),
      (Icons.menu_book_outlined, 'الحديث والرجال', 'تحقيقات ودراسات منهجية'),
      (
        Icons.description_outlined,
        'مصادر ووثائق',
        'نقل موثق من الكتب والمراجع',
      ),
      (Icons.verified_outlined, 'رد الشبهات', 'بيان وتفنيد بأسلوب علمي هادئ'),
    ];

    return BoxedPageScaffold(
      repository: repository,
      categories: categories,
      title: 'عن الموقع',
      maxContentWidth: 880,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Branded Hero Banner Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  palette.headerGradStart,
                  palette.maroonHeader,
                  palette.headerGradEnd,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: palette.isDark ? 0.35 : 0.16,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.network(
                  kSiteLogoUrl,
                  height: 74,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.auto_stories_rounded,
                    color: palette.goldAccent,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'موقع حوارات وإلزامات',
                  style: AppTheme.headingStyle(
                    palette,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'أبحاث • وثائق • حوارات • إلزامات',
                  style: AppTheme.metaStyle(
                    palette,
                    fontSize: 13,
                    color: palette.goldAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: modernCardDecoration(palette, radius: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeSectionHeader(title: 'رسالة المنصة'),
                const SizedBox(height: 12),
                Text(
                  'منصة علمية وبحثية متخصصة في الحوار السني الشيعي، وعلم الحديث والرجال، وتوثيق المصادر والكتب والوثائق، والرد على الشبهات بأسلوب علمي موثق.',
                  style: AppTheme.bodyStyle(
                    palette,
                    fontSize: 15.5,
                    height: 1.9,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => launchExternalUrl(context, kWebsiteUrl),
                  icon: const Icon(Icons.language_outlined, size: 18),
                  label: const Text('زيارة الموقع الرسمي'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 560 ? 2 : 1;
              const spacing = 12.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final (icon, title, desc) in highlights)
                    SizedBox(
                      width: itemWidth,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: modernCardDecoration(
                          palette,
                          radius: 14,
                          elevated: false,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: palette.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                icon,
                                color: palette.accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: AppTheme.headingStyle(
                                      palette,
                                      fontSize: 14.5,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    desc,
                                    style: AppTheme.metaStyle(
                                      palette,
                                      fontSize: 12,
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
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Modern "اتصل بنا" (Contact) screen.
class ContactScreen extends StatefulWidget {
  const ContactScreen({
    super.key,
    required this.repository,
    required this.categories,
  });

  final BlogRepository repository;
  final List<BlogCategory> categories;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _messageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'شكراً لتواصلك! تم تجهيز الرسالة، يمكنك أيضاً مراسلتنا عبر الموقع الرسمي.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      title: 'اتصل بنا',
      maxContentWidth: 760,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeSectionHeader(
            title: 'تواصل معنا',
            subtitle: 'للاستفسارات والاقتراحات والمراسلات العلمية',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: modernCardDecoration(palette, radius: 18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'الاسم *',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني *',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'بريد إلكتروني غير صالح'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'رسالتك *',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'يرجى كتابة الرسالة'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            launchExternalUrl(context, kWebsiteUrl),
                        icon: const Icon(Icons.open_in_new_rounded, size: 17),
                        label: const Text('فتح الموقع الرسمي'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded, size: 17),
                        label: const Text('إرسال الرسالة'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
