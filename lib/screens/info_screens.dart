import 'package:material_ui/material_ui.dart';

import '../models/blog_models.dart';
import '../services/wordpress_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/boxed_page_scaffold.dart';
import '../widgets/site_chrome.dart';

/// "عن الموقع" (About) screen.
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
    return BoxedPageScaffold(
      repository: repository,
      categories: categories,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeaderBar(title: 'عن الموقع — موقع حوارات وإلزامات'),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'موقع حوارات وإلزامات',
                  style: AppTheme.headingStyle(
                    AppPalette.of(context),
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'منصة علمية وبحثية متخصصة في الحوار السني الشيعي، وعلم الحديث والرجال، وتوثيق المصادر والكتب والوثائق، والرد على الشبهات بأسلوب علمي موثق.',
                  style: AppTheme.bodyStyle(
                    AppPalette.of(context),
                    fontSize: 16,
                    height: 1.9,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => launchExternalUrl(context, kWebsiteUrl),
                      icon: const Icon(Icons.language_outlined),
                      label: const Text('الموقع الإلكتروني'),
                    ),
                    // OutlinedButton.icon(
                    //   onPressed: () => launchExternalUrl(context, kMinbarAiUrl),
                    //   icon: const Icon(Icons.smart_toy_outlined),
                    //   label: const Text('منبر الحوزة بالذكاء الاصطناعي'),
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "اتصل بنا" (Contact) screen.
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
    return BoxedPageScaffold(
      repository: widget.repository,
      categories: widget.categories,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeaderBar(title: 'اتصل بنا'),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardWhite,
              border: Border.all(color: AppPalette.of(context).borderLight),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'للاستفسارات والاقتراحات والمراسلات العلمية:',
                    style: AppTheme.bodyStyle(
                      AppPalette.of(context),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(hintText: 'الاسم *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'البريد الإلكتروني *',
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'بريد إلكتروني غير صالح'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 5,
                    decoration: const InputDecoration(hintText: 'رسالتك *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'يرجى كتابة الرسالة'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => launchExternalUrl(
                          context,
                          'https://7ewaratwelzamat.com/',
                        ),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('فتح الموقع الرسمي'),
                      ),
                      ElevatedButton(
                        onPressed: _send,
                        child: const Text('إرسال الرسالة'),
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
