import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'authentication.dart';
import 'profile_edit_page.dart';
import 'theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Authentication();
    final user = auth.currentUser;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final themeProvider = Provider.of<ThemeProvider>(context);

    Widget _buildSectionHeader(String title) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(
          title.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colorScheme.background,
      //appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: ListView(
        children: [
          // Profile Section
          _buildSectionHeader('Profile'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: colorScheme.primary,
                child: Text(
                  user?.email?.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                user?.email ?? 'User',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Tap to edit your profile information',
                  style: textTheme.bodySmall,
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileEditPage(),
                  ),
                );
              },
            ),
          ),

          // Account Settings
          _buildSectionHeader('Account Preferences'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Notifications'),
                  subtitle: const Text('Manage your alert preferences'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Navigate to notification settings
                  },
                ),
                const Divider(height: 1, indent: 70),
                ListTile(
                  leading: Icon(Icons.language, color: colorScheme.primary),
                  title: const Text('Language'),
                  subtitle: const Text('English'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Show language picker
                  },
                ),
              ],
            ),
          ),

          // App Settings
          _buildSectionHeader('Display'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Icon(Icons.dark_mode, color: colorScheme.primary),
              title: const Text('Dark Mode'),
              subtitle: const Text('Change app appearance'),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                activeColor: colorScheme.primary,
                onChanged: (bool value) {
                  themeProvider.toggleTheme();
                },
              ),
            ),
          ),

          // Support & About
          _buildSectionHeader('Support & Info'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.help_outline, color: colorScheme.primary),
                  title: const Text('Help Center'),
                  subtitle: const Text('Guides & troubleshooting resources'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showHelpCenterDialog(context);
                  },
                ),
                const Divider(height: 1, indent: 70),
                ListTile(
                  leading: Icon(Icons.info_outline, color: colorScheme.primary),
                  title: const Text('About'),
                  subtitle: const Text('Version 1.0.0'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Show about dialog
                  },
                ),
                const Divider(height: 1, indent: 70),
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Privacy Policy'),
                  subtitle: const Text('How we protect your data'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    _showPrivacyPolicyDialog(context);
                  },
                ),
              ],
            ),
          ),

          // Sign Out
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('SIGN OUT'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: colorScheme.error,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                await auth.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/signin');
                }
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showHelpCenterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Help Center',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHelpSection(
                        'Getting Started',
                        'Learn the basics and set up your account',
                        Icons.rocket_launch,
                        context,
                      ),
                      _buildHelpSection(
                        'Account Management',
                        'Password reset, profile updates, and security',
                        Icons.manage_accounts,
                        context,
                      ),
                      _buildHelpSection(
                        'Troubleshooting',
                        'Common issues and their solutions',
                        Icons.build,
                        context,
                      ),
                      _buildHelpSection(
                        'Frequently Asked Questions',
                        'Quick answers to common questions',
                        Icons.question_answer,
                        context,
                      ),
                      _buildHelpSection(
                        'Contact Support',
                        'Get in touch with our customer service team',
                        Icons.support_agent,
                        context,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Still need help? Our support team is available 24/7 to assist you with any questions or concerns.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Implement contact support
                          Navigator.pop(context);
                        },
                        child: const Text('CONTACT SUPPORT'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHelpSection(
    String title,
    String description,
    IconData icon,
    BuildContext context,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.1),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(description),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: Navigate to specific help section
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.privacy_tip,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Privacy Policy',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPolicySection(
                          'Data Collection',
                          'We collect personal information that you provide directly to us, such as your name, email address, and usage data to improve your experience.',
                          context,
                        ),
                        _buildPolicySection(
                          'How We Use Your Information',
                          'Your information helps us provide, maintain, and improve our services, communicate with you, and ensure security.',
                          context,
                        ),
                        _buildPolicySection(
                          'Data Security',
                          'We implement appropriate security measures to protect your personal information from unauthorized access or disclosure.',
                          context,
                        ),
                        _buildPolicySection(
                          'Third-Party Services',
                          'We may use third-party services that collect information used to identify you. Please review their privacy policies for more information.',
                          context,
                        ),
                        _buildPolicySection(
                          'Your Rights',
                          'You have the right to access, update, or delete your personal information at any time through your account settings.',
                          context,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Last updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-01',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('CLOSE'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPolicySection(
    String title,
    String content,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
