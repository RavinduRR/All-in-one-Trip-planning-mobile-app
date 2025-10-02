import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:allinone/Colors/Colors.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/Homebg.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: Container(
            color: Colors.black.withOpacity(0.2),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Emergency Contacts Section
                  _buildSectionHeader('Emergency Assistance'),
                  _buildEmergencyContacts(context),

                  SizedBox(height: 24),

                  // Frequently Asked Questions
                  _buildSectionHeader('Frequently Asked Questions'),
                  _buildFAQSection(context),

                  SizedBox(height: 24),

                  // Contact Support
                  _buildSectionHeader('Contact Support'),
                  _buildContactSupport(context),

                  SizedBox(height: 24),

                  // App Information
                  _buildSectionHeader('App Information'),
                  _buildAppInfo(context),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildContactItem(
              context,
              icon: Icons.local_police,
              title: 'Police Emergency',
              number: '119',
            ),
            Divider(),
            _buildContactItem(
              context,
              icon: Icons.local_hospital,
              title: 'Ambulance',
              number: '110',
            ),
            Divider(),
            _buildContactItem(
              context,
              icon: Icons.fire_truck,
              title: 'Fire Department',
              number: '110',
            ),
            Divider(),
            _buildContactItem(
              context,
              icon: Icons.tour,
              title: 'Tourist Police',
              number: '1912',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String number,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryColor),
      title: Text(title),
      subtitle: Text(number),
      trailing: IconButton(
        icon: Icon(Icons.phone, color: Colors.green),
        onPressed: () => _makePhoneCall(context, number),
      ),
      onTap: () => _makePhoneCall(context, number),
    );
  }

  Widget _buildFAQSection(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFAQItem(
              question: 'How do I create a trip plan?',
              answer:
                  'Use the "Build with AI" or "Create Manually" options from the search bar to start planning your trip.',
            ),
            Divider(),
            _buildFAQItem(
              question: 'How do I save my favorite places?',
              answer:
                  'Tap the heart icon on any place details page to add it to your favorites.',
            ),
            Divider(),
            _buildFAQItem(
              question: 'Can I share my trip with others?',
              answer:
                  'Yes! Use the share button on your trip details page to share your itinerary with friends.',
            ),
            Divider(),
            _buildFAQItem(
              question: 'How do I book hotels or activities?',
              answer:
                  'Use the Quick Actions on the home screen to explore and book hotels, activities, and transportation.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return ExpansionTile(
      title: Text(question, style: TextStyle(fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer, style: TextStyle(color: Colors.grey[600])),
        ),
      ],
    );
  }

  Widget _buildContactSupport(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.email, color: AppColors.primaryColor),
              title: Text('Email Support'),
              subtitle: Text('support@allinone.com'),
              onTap: () => _sendEmail(context, 'support@allinone.com'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.primaryColor),
              title: Text('Call Support'),
              subtitle: Text('+94 112 345 678'),
              onTap: () => _makePhoneCall(context, '+94112345678'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.chat, color: AppColors.primaryColor),
              title: Text('Live Chat'),
              subtitle: Text('Available 24/7'),
              onTap: () {
                _showLiveChatMessage(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(title: Text('App Version'), subtitle: Text('1.0.0')),
            Divider(),
            ListTile(
              title: Text('Privacy Policy'),
              onTap: () => _launchUrl(context, 'https://allinone.com/privacy'),
            ),
            Divider(),
            ListTile(
              title: Text('Terms of Service'),
              onTap: () => _launchUrl(context, 'https://allinone.com/terms'),
            ),
            Divider(),
            ListTile(
              title: Text('Rate This App'),
              onTap: () {
                _showRatingMessage(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLiveChatMessage(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Live chat feature coming soon!')));
  }

  void _showRatingMessage(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Redirecting to app store...')));
  }

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    // Clean the phone number - remove any non-digit characters except +
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // For Xiaomi devices, we need to use a different approach
    final Uri phoneUri = Uri(scheme: 'tel', path: cleanedNumber);

    try {
      // First try the standard method
      bool canLaunch = await canLaunchUrl(phoneUri);

      if (canLaunch) {
        await launchUrl(phoneUri);
      } else {
        // If standard method fails, try alternative methods for Xiaomi
        await _tryAlternativeDialMethods(context, cleanedNumber);
      }
    } catch (e) {
      // If any error occurs, try alternative methods
      await _tryAlternativeDialMethods(context, cleanedNumber);
    }
  }

  Future<void> _tryAlternativeDialMethods(
    BuildContext context,
    String phoneNumber,
  ) async {
    // Method 1: Try with tel: prefix (standard)
    final Uri standardUri = Uri(scheme: 'tel', path: phoneNumber);

    // Method 2: Try with tel: prefix and USSD code format (works on some Xiaomi devices)
    final Uri ussdUri = Uri(scheme: 'tel', path: '*$phoneNumber%23');

    // Method 3: Try intent-based approach (for Android)
    final Uri intentUri = Uri(
      scheme: 'intent',
      path: 'tel/$phoneNumber',
      queryParameters: {'package': 'com.android.phone'},
    );

    // Try each method in sequence
    final methods = [
      {'uri': standardUri, 'name': 'Standard dialer'},
      {'uri': ussdUri, 'name': 'USSD format'},
      {'uri': intentUri, 'name': 'Intent method'},
    ];

    bool success = false;

    for (var method in methods) {
      try {
        if (await canLaunchUrl(method['uri'] as Uri)) {
          await launchUrl(method['uri'] as Uri);
          success = true;
          break;
        }
      } catch (e) {
        // Continue to next method
        continue;
      }
    }

    // If all methods fail, show the number in a dialog
    if (!success) {
      _showXiaomiPhoneDialog(context, phoneNumber);
    }
  }

  void _showXiaomiPhoneDialog(BuildContext context, String phoneNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Xiaomi Device Detected'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Xiaomi devices may require manual permission granting for phone calls.',
              ),
              SizedBox(height: 16),
              Text(
                'Phone Number: $phoneNumber',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text('Please:'),
              SizedBox(height: 8),
              Text('1. Go to Settings > Apps > Manage Apps'),
              Text('2. Find this app and enable "Phone" permission'),
              Text('3. Try calling again'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
            TextButton(
              onPressed: () {
                // Copy to clipboard
                Clipboard.setData(ClipboardData(text: phoneNumber));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Phone number copied to clipboard')),
                );
                Navigator.pop(context);
              },
              child: Text('Copy Number'),
            ),
            TextButton(
              onPressed: () {
                // Open app settings
                _openAppSettings(context);
                Navigator.pop(context);
              },
              child: Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openAppSettings(BuildContext context) async {
    try {
      // Try to open app settings
      final Uri settingsUri = Uri(
        scheme: 'package',
        path: 'com.example.allinone', // Replace with your actual package name
      );

      if (await canLaunchUrl(settingsUri)) {
        await launchUrl(settingsUri);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open settings')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening settings: $e')));
    }
  }

  Future<void> _sendEmail(BuildContext context, String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Support Request - AllInOne App',
        'body': 'Hello Support Team,\n\nI need assistance with:',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No email app found. Please email us at $email'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not launch email app. Please email us at $email',
          ),
        ),
      );
    }
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open the link')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open the link: $e')));
    }
  }
}
