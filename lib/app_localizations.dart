import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = {
    'en': {
      // General
      'app_name': 'Tabung App',

      // Settings page
      'profile': 'Profile',
      'edit_profile': 'Tap to edit your profile information',
      'account_preferences': 'Account Preferences',
      'notifications': 'Notifications',
      'notifications_subtitle': 'Manage your alert preferences',
      'language': 'Language',
      'language_subtitle': 'Select your preferred language',
      'english': 'English',
      'malay': 'Bahasa Melayu',
      'display': 'Display',
      'dark_mode': 'Dark Mode',
      'dark_mode_subtitle': 'Change app appearance',
      'support_info': 'Support & Info',
      'help_center': 'Help Center',
      'help_center_subtitle': 'Guides & troubleshooting resources',
      'about': 'About',
      'version': 'Version 1.0.0',
      'privacy_policy': 'Privacy Policy',
      'privacy_subtitle': 'How we protect your data',
      'sign_out': 'SIGN OUT',

      // Help Center
      'help_center_title': 'Help Center',
      'getting_started': 'Getting Started',
      'getting_started_desc': 'Learn the basics and set up your account',
      'account_management': 'Account Management',
      'account_management_desc':
          'Password reset, profile updates, and security',
      'troubleshooting': 'Troubleshooting',
      'troubleshooting_desc': 'Common issues and their solutions',
      'faq': 'Frequently Asked Questions',
      'faq_desc': 'Quick answers to common questions',
      'contact_support': 'Contact Support',
      'contact_support_desc': 'Get in touch with our customer service team',
      'support_available':
          'Still need help? Our support team is available 24/7 to assist you with any questions or concerns.',
      'contact_support_btn': 'CONTACT SUPPORT',
      'close': 'CLOSE',

      // Privacy Policy
      'privacy_policy_title': 'Privacy Policy',
      'data_collection': 'Data Collection',
      'data_collection_text':
          'We collect personal information that you provide directly to us, such as your name, email address, and usage data to improve your experience.',
      'data_usage': 'How We Use Your Information',
      'data_usage_text':
          'Your information helps us provide, maintain, and improve our services, communicate with you, and ensure security.',
      'data_security': 'Data Security',
      'data_security_text':
          'We implement appropriate security measures to protect your personal information from unauthorized access or disclosure.',
      'third_party': 'Third-Party Services',
      'third_party_text':
          'We may use third-party services that collect information used to identify you. Please review their privacy policies for more information.',
      'your_rights': 'Your Rights',
      'your_rights_text':
          'You have the right to access, update, or delete your personal information at any time through your account settings.',
      'last_updated': 'Last updated:',
    },
    'ms': {
      // General
      'app_name': 'Aplikasi Tabung',

      // Settings page
      'profile': 'Profil',
      'edit_profile': 'Ketuk untuk mengedit maklumat profil anda',
      'account_preferences': 'Keutamaan Akaun',
      'notifications': 'Notifikasi',
      'notifications_subtitle': 'Urus keutamaan pemberitahuan anda',
      'language': 'Bahasa',
      'language_subtitle': 'Pilih bahasa pilihan anda',
      'english': 'English',
      'malay': 'Bahasa Melayu',
      'display': 'Paparan',
      'dark_mode': 'Mod Gelap',
      'dark_mode_subtitle': 'Tukar penampilan aplikasi',
      'support_info': 'Sokongan & Maklumat',
      'help_center': 'Pusat Bantuan',
      'help_center_subtitle': 'Panduan & sumber penyelesaian masalah',
      'about': 'Mengenai',
      'version': 'Versi 1.0.0',
      'privacy_policy': 'Dasar Privasi',
      'privacy_subtitle': 'Bagaimana kami melindungi data anda',
      'sign_out': 'LOG KELUAR',

      // Help Center
      'help_center_title': 'Pusat Bantuan',
      'getting_started': 'Bermula',
      'getting_started_desc': 'Pelajari asas dan sediakan akaun anda',
      'account_management': 'Pengurusan Akaun',
      'account_management_desc':
          'Tetapan semula kata laluan, kemaskini profil, dan keselamatan',
      'troubleshooting': 'Penyelesaian Masalah',
      'troubleshooting_desc': 'Masalah umum dan penyelesaiannya',
      'faq': 'Soalan Lazim',
      'faq_desc': 'Jawapan cepat untuk soalan biasa',
      'contact_support': 'Hubungi Sokongan',
      'contact_support_desc': 'Hubungi pasukan perkhidmatan pelanggan kami',
      'support_available':
          'Masih memerlukan bantuan? Pasukan sokongan kami tersedia 24/7 untuk membantu anda dengan sebarang soalan atau masalah.',
      'contact_support_btn': 'HUBUNGI SOKONGAN',
      'close': 'TUTUP',

      // Privacy Policy
      'privacy_policy_title': 'Dasar Privasi',
      'data_collection': 'Pengumpulan Data',
      'data_collection_text':
          'Kami mengumpul maklumat peribadi yang anda berikan secara langsung kepada kami, seperti nama, alamat e-mel, dan data penggunaan untuk meningkatkan pengalaman anda.',
      'data_usage': 'Bagaimana Kami Menggunakan Maklumat Anda',
      'data_usage_text':
          'Maklumat anda membantu kami menyediakan, mengekalkan, dan meningkatkan perkhidmatan kami, berkomunikasi dengan anda, dan memastikan keselamatan.',
      'data_security': 'Keselamatan Data',
      'data_security_text':
          'Kami melaksanakan langkah-langkah keselamatan yang sesuai untuk melindungi maklumat peribadi anda daripada akses atau pendedahan tanpa kebenaran.',
      'third_party': 'Perkhidmatan Pihak Ketiga',
      'third_party_text':
          'Kami mungkin menggunakan perkhidmatan pihak ketiga yang mengumpul maklumat yang digunakan untuk mengenal pasti anda. Sila semak dasar privasi mereka untuk maklumat lanjut.',
      'your_rights': 'Hak Anda',
      'your_rights_text':
          'Anda mempunyai hak untuk mengakses, mengemaskini, atau menghapuskan maklumat peribadi anda pada bila-bila masa melalui tetapan akaun anda.',
      'last_updated': 'Tarikh kemaskini terakhir:',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }

  static const List<Locale> supportedLocales = [
    Locale('en', ''),
    Locale('ms', ''),
  ];
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ms'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
