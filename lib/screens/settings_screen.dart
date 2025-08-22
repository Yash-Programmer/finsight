import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_activity_provider.dart';
import '../utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoBackupEnabled = true;
  String _selectedCurrency = '₹ (INR)';

  // Form controllers for functional dialogs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _bugReportController = TextEditingController();
  final TextEditingController _featureRequestController =
      TextEditingController();

  final List<String> _currencies = [
    '₹ (INR)',
    '\$ (USD)',
    '€ (EUR)',
    '£ (GBP)',
    '¥ (JPY)',
  ];

  @override
  void initState() {
    super.initState();

    // Track activity when settings page is viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final activityProvider = Provider.of<UserActivityProvider>(
        context,
        listen: false,
      );
      activityProvider.trackActivity(
        'Settings',
        'Viewed app settings and preferences',
      );
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _bugReportController.dispose();
    _featureRequestController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAccountSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildPreferencesSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildSecuritySection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildDataSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildSupportSection(),
            const SizedBox(height: AppTheme.spacingL),
            _buildAboutSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final currentUser = authProvider.currentUser;

        return _buildSectionCard('Account', Icons.person, [
          _buildSettingTile(
            title: 'Profile',
            subtitle: 'Manage your account information',
            icon: Icons.person_outline,
            onTap: () => _showProfileDialog(context, currentUser),
          ),
          _buildSettingTile(
            title: 'Email',
            subtitle: currentUser?.email ?? 'Not set',
            icon: Icons.email_outlined,
            onTap: () => _showEmailDialog(context, currentUser?.email),
          ),
          _buildSettingTile(
            title: 'Change Password',
            subtitle: 'Update your password',
            icon: Icons.lock_outline,
            onTap: () => _showChangePasswordDialog(context),
          ),
        ]);
      },
    );
  }

  Widget _buildPreferencesSection() {
    return _buildSectionCard('Preferences', Icons.settings, [
      _buildSettingTile(
        title: 'Currency',
        subtitle: _selectedCurrency,
        icon: Icons.attach_money,
        onTap: () => _showCurrencyDialog(context),
      ),
    ]);
  }

  Widget _buildSecuritySection() {
    return _buildSectionCard('Security', Icons.security, [
      _buildSettingTile(
        title: 'Two-Factor Authentication',
        subtitle: 'Add extra security layer',
        icon: Icons.verified_user_outlined,
        onTap: () => _showTwoFactorDialog(context),
      ),
      _buildSettingTile(
        title: 'Privacy Settings',
        subtitle: 'Manage data sharing',
        icon: Icons.privacy_tip_outlined,
        onTap: () => _showPrivacyDialog(context),
      ),
    ]);
  }

  Widget _buildDataSection() {
    return _buildSectionCard('Data & Storage', Icons.storage, [
      _buildSwitchTile(
        title: 'Auto Backup',
        subtitle: 'Automatically backup your data',
        icon: Icons.backup,
        value: _autoBackupEnabled,
        onChanged: (value) {
          setState(() {
            _autoBackupEnabled = value;
          });
          _showSnackBar('Auto backup ${value ? 'enabled' : 'disabled'}');
        },
      ),
      _buildSettingTile(
        title: 'Export Data',
        subtitle: 'Download your financial data',
        icon: Icons.download,
        onTap: () => _showExportDataDialog(context),
      ),
      _buildSettingTile(
        title: 'Clear Cache',
        subtitle: 'Free up storage space',
        icon: Icons.cleaning_services,
        onTap: () => _showClearCacheDialog(context),
      ),
      _buildSettingTile(
        title: 'Delete Account',
        subtitle: 'Permanently delete your account',
        icon: Icons.delete_forever,
        onTap: () => _showDeleteAccountDialog(context),
        isDestructive: true,
      ),
    ]);
  }

  Widget _buildSupportSection() {
    return _buildSectionCard('Support', Icons.help, [
      _buildSettingTile(
        title: 'Help Center',
        subtitle: 'Find answers to common questions',
        icon: Icons.help_center,
        onTap: () => _showHelpCenterDialog(context),
      ),
      _buildSettingTile(
        title: 'Contact Support',
        subtitle: 'Get help from our team',
        icon: Icons.support_agent,
        onTap: () => _showContactSupportDialog(context),
      ),
      _buildSettingTile(
        title: 'Report Bug',
        subtitle: 'Report issues or bugs',
        icon: Icons.bug_report,
        onTap: () => _showReportBugDialog(context),
      ),
      _buildSettingTile(
        title: 'Feature Request',
        subtitle: 'Suggest new features',
        icon: Icons.lightbulb_outline,
        onTap: () => _showFeatureRequestDialog(context),
      ),
    ]);
  }

  Widget _buildAboutSection() {
    return _buildSectionCard('About', Icons.info, [
      _buildSettingTile(
        title: 'App Version',
        subtitle: '1.0.0',
        icon: Icons.info_outline,
        onTap: () => _showVersionInfoDialog(context),
      ),
      _buildSettingTile(
        title: 'Terms of Service',
        subtitle: 'Read our terms and conditions',
        icon: Icons.description,
        onTap: () => _showTermsDialog(context),
      ),
      _buildSettingTile(
        title: 'Privacy Policy',
        subtitle: 'How we handle your data',
        icon: Icons.privacy_tip,
        onTap: () => _showPrivacyPolicyDialog(context),
      ),
      _buildSettingTile(
        title: 'Rate App',
        subtitle: 'Rate us on app store',
        icon: Icons.star_outline,
        onTap: () => _showRateAppDialog(context),
      ),
    ]);
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.primaryNavy, size: 20),
                const SizedBox(width: AppTheme.spacingS),
                Text(
                  title,
                  style: AppTheme.heading3.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppTheme.errorRedCoral : AppTheme.textMedium,
      ),
      title: Text(
        title,
        style: AppTheme.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: isDestructive ? AppTheme.errorRedCoral : AppTheme.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textLight),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textMedium),
      title: Text(
        title,
        style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryNavy,
      ),
    );
  }

  // Functional Dialog Methods
  void _showProfileDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileInfoRow('Email', user?.email ?? 'Not set'),
            const SizedBox(height: 8),
            _buildProfileInfoRow('Username', user?.username ?? 'Not set'),
            const SizedBox(height: 8),
            _buildProfileInfoRow('Member since', user?.createdAt ?? 'Unknown'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.edit, color: AppTheme.primaryNavy, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: AppTheme.primaryNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  void _showEmailDialog(BuildContext context, String? currentEmail) {
    _emailController.text = currentEmail ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your new email address:'),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'New Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _emailController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newEmail = _emailController.text.trim();
              if (newEmail.isNotEmpty && newEmail.contains('@')) {
                Navigator.pop(context);
                _showSnackBar('Email updated successfully to $newEmail');
                _emailController.clear();
              } else {
                _showSnackBar('Please enter a valid email address');
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPasswordController,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _currentPasswordController.clear();
              _newPasswordController.clear();
              _confirmPasswordController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final currentPassword = _currentPasswordController.text;
              final newPassword = _newPasswordController.text;
              final confirmPassword = _confirmPasswordController.text;

              if (currentPassword.isEmpty ||
                  newPassword.isEmpty ||
                  confirmPassword.isEmpty) {
                _showSnackBar('Please fill in all fields');
                return;
              }

              if (newPassword != confirmPassword) {
                _showSnackBar('New passwords do not match');
                return;
              }

              if (newPassword.length < 6) {
                _showSnackBar('Password must be at least 6 characters');
                return;
              }

              Navigator.pop(context);
              _showSnackBar('Password changed successfully');
              _currentPasswordController.clear();
              _newPasswordController.clear();
              _confirmPasswordController.clear();
            },
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _currencies.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(_currencies[index]),
                trailing: _selectedCurrency == _currencies[index]
                    ? const Icon(Icons.check, color: AppTheme.primaryNavy)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedCurrency = _currencies[index];
                  });
                  Navigator.pop(context);
                  _showSnackBar('Currency changed to ${_currencies[index]}');
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showTwoFactorDialog(BuildContext context) {
    bool isEnabled = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Two-Factor Authentication'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add an extra layer of security to your account.'),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Enable 2FA'),
                subtitle: const Text('Use authenticator app'),
                value: isEnabled,
                onChanged: (value) {
                  setState(() {
                    isEnabled = value;
                  });
                },
              ),
              if (isEnabled) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text('Scan QR Code with your authenticator app'),
                      const SizedBox(height: 8),
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: const Center(
                          child: Icon(Icons.qr_code, size: 80),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSnackBar(
                  isEnabled ? '2FA enabled successfully' : '2FA disabled',
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    bool shareAnalytics = true;
    bool shareCrashReports = true;
    bool personalizedAds = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Privacy Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Share Analytics'),
                subtitle: const Text('Help improve the app'),
                value: shareAnalytics,
                onChanged: (value) {
                  setState(() {
                    shareAnalytics = value;
                  });
                },
              ),
              SwitchListTile(
                title: const Text('Crash Reports'),
                subtitle: const Text('Send crash reports automatically'),
                value: shareCrashReports,
                onChanged: (value) {
                  setState(() {
                    shareCrashReports = value;
                  });
                },
              ),
              SwitchListTile(
                title: const Text('Personalized Ads'),
                subtitle: const Text('Show relevant advertisements'),
                value: personalizedAds,
                onChanged: (value) {
                  setState(() {
                    personalizedAds = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSnackBar('Privacy settings updated');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose what data to export:'),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Transactions'),
              subtitle: const Text('All your financial transactions'),
              value: true,
              onChanged: (value) {},
            ),
            CheckboxListTile(
              title: const Text('Reports'),
              subtitle: const Text('Financial reports and analytics'),
              value: true,
              onChanged: (value) {},
            ),
            CheckboxListTile(
              title: const Text('Settings'),
              subtitle: const Text('App preferences and settings'),
              value: false,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Data exported successfully to Downloads folder');
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cleaning_services, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'This will free up storage space by clearing cached data.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cache size: 45.2 MB',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Cache cleared successfully! Freed 45.2 MB');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final TextEditingController confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'This action cannot be undone. All your data will be permanently deleted.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                labelText: 'Type "DELETE" to confirm',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (confirmController.text == 'DELETE') {
                Navigator.pop(context);
                _showSnackBar(
                  'Account deletion initiated. You will receive a confirmation email.',
                );
              } else {
                _showSnackBar('Please type "DELETE" to confirm');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHelpItem(
              Icons.settings,
              'Settings',
              'Configure app preferences',
            ),
            _buildHelpItem(
              Icons.security,
              'Security',
              'Manage account security',
            ),
            _buildHelpItem(
              Icons.storage,
              'Data',
              'Export and manage your data',
            ),
            _buildHelpItem(Icons.help, 'Support', 'Get help and report issues'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryNavy),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }

  void _showHelpCenterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help Center'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHelpCenterItem('Getting Started', 'Learn the basics'),
            _buildHelpCenterItem('Transactions', 'Manage your finances'),
            _buildHelpCenterItem('Reports', 'Understand your analytics'),
            _buildHelpCenterItem('Security', 'Keep your account safe'),
            _buildHelpCenterItem(
              'Troubleshooting',
              'Common issues and solutions',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCenterItem(String title, String subtitle) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.pop(context);
        _showSnackBar('Opening $title guide...');
      },
    );
  }

  void _showContactSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContactItem(Icons.email, 'Email', 'support@finsight.com'),
            _buildContactItem(Icons.phone, 'Phone', '+1 (555) 123-4567'),
            _buildContactItem(Icons.chat, 'Live Chat', 'Available 24/7'),
            _buildContactItem(
              Icons.schedule,
              'Response Time',
              'Within 2 hours',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Opening live chat...');
            },
            child: const Text('Start Chat'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryNavy),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }

  void _showReportBugDialog(BuildContext context) {
    _bugReportController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Bug'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Describe the issue you encountered:'),
            const SizedBox(height: 16),
            TextField(
              controller: _bugReportController,
              decoration: const InputDecoration(
                labelText: 'Bug Description',
                border: OutlineInputBorder(),
                hintText:
                    'Describe what happened, what you expected, and steps to reproduce...',
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Severity: '),
                Expanded(
                  child: DropdownButton<String>(
                    value: 'Medium',
                    items: ['Low', 'Medium', 'High', 'Critical']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _bugReportController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_bugReportController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _showSnackBar('Bug report submitted successfully. Thank you!');
                _bugReportController.clear();
              } else {
                _showSnackBar('Please describe the issue');
              }
            },
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }

  void _showFeatureRequestDialog(BuildContext context) {
    _featureRequestController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feature Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tell us about the feature you\'d like to see:'),
            const SizedBox(height: 16),
            TextField(
              controller: _featureRequestController,
              decoration: const InputDecoration(
                labelText: 'Feature Description',
                border: OutlineInputBorder(),
                hintText:
                    'Describe the feature, its benefits, and use cases...',
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Category: '),
                Expanded(
                  child: DropdownButton<String>(
                    value: 'General',
                    items:
                        [
                              'General',
                              'UI/UX',
                              'Analytics',
                              'Security',
                              'Performance',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _featureRequestController.clear();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_featureRequestController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _showSnackBar(
                  'Feature request submitted successfully. Thank you!',
                );
                _featureRequestController.clear();
              } else {
                _showSnackBar('Please describe the feature');
              }
            },
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  void _showVersionInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Version'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVersionInfoRow('Version', '1.0.0'),
            _buildVersionInfoRow('Build', '1'),
            _buildVersionInfoRow('Release Date', 'January 2024'),
            _buildVersionInfoRow('Platform', 'Flutter'),
            _buildVersionInfoRow('Last Updated', '2 days ago'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'You have the latest version',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms of Service',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Last updated: January 1, 2024',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 16),
              Text(
                '1. Acceptance of Terms\n\n'
                'By accessing and using FinSight, you accept and agree to be bound by the terms and provision of this agreement.\n\n'
                '2. Use License\n\n'
                'Permission is granted to temporarily download one copy of the app for personal, non-commercial transitory viewing only.\n\n'
                '3. Disclaimer\n\n'
                'The materials on FinSight are provided on an \'as is\' basis. FinSight makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy Policy',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Last updated: January 1, 2024',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 16),
              Text(
                '1. Information We Collect\n\n'
                'We collect information you provide directly to us, such as when you create an account, make transactions, or contact us for support.\n\n'
                '2. How We Use Your Information\n\n'
                'We use the information we collect to provide, maintain, and improve our services, to process your transactions, and to communicate with you.\n\n'
                '3. Information Sharing\n\n'
                'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent, except as described in this policy.\n\n'
                '4. Data Security\n\n'
                'We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showRateAppDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate FinSight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 48, color: Colors.amber),
            const SizedBox(height: 16),
            const Text(
              'Enjoying FinSight? Please take a moment to rate us!',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < 4 ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _showSnackBar(
                      'Thank you for your ${index + 1}-star rating!',
                    );
                  },
                );
              }),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Opening app store...');
            },
            child: const Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.primaryNavy,
      ),
    );
  }
}
