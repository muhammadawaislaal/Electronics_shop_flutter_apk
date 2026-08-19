import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Privacy Policy Screen - Legal document with scrollable content
/// Features: Formatted legal text, proper typography, easy navigation
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Privacy Policy', showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),

              const SizedBox(height: AppSpacing.xxl),

              // Privacy Policy Content
              _buildPrivacyContent(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the header section
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF9B59B6).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Iconsax.shield_tick,
                color: Color(0xFF9B59B6),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Privacy Policy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Last updated: July 5, 2026',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'This Privacy Policy describes how Momin Store collects, uses, and protects your personal information when you use our grocery delivery service.',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF7F8C8D),
            fontFamily: 'Poppins',
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// Builds the main privacy policy content
  Widget _buildPrivacyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
          '1. Information We Collect',
          'We collect information you provide directly to us, such as when you create an account, place an order, or contact us for support. This includes:\n\n'
              '• Personal information (name, email, phone number)\n'
              '• Delivery addresses\n'
              '• Payment information (processed securely by our payment partners)\n'
              '• Order history and preferences\n'
              '• Communication records with our support team',
        ),

        _buildSection(
          '2. How We Use Your Information',
          'We use the information we collect to:\n\n'
              '• Process and fulfill your orders\n'
              '• Communicate with you about your orders and account\n'
              '• Provide customer support\n'
              '• Improve our services and user experience\n'
              '• Send promotional offers (with your consent)\n'
              '• Comply with legal obligations',
        ),

        _buildSection(
          '3. Information Sharing',
          'We do not sell, trade, or rent your personal information to third parties. We may share your information only in the following circumstances:\n\n'
              '• With delivery partners to fulfill your orders\n'
              '• With payment processors to handle transactions\n'
              '• With service providers who assist in our operations\n'
              '• When required by law or to protect our rights\n'
              '• In connection with a business transfer or merger',
        ),

        _buildSection(
          '4. Data Security',
          'We implement appropriate security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction. This includes:\n\n'
              '• Encryption of sensitive data in transit and at rest\n'
              '• Regular security assessments and updates\n'
              '• Limited access to personal information on a need-to-know basis\n'
              '• Secure payment processing through certified partners',
        ),

        _buildSection(
          '5. Your Rights and Choices',
          'You have the right to:\n\n'
              '• Access and update your personal information\n'
              '• Delete your account and associated data\n'
              '• Opt out of promotional communications\n'
              '• Request a copy of your data\n'
              '• File a complaint with relevant authorities\n\n'
              'To exercise these rights, please contact us using the information provided below.',
        ),

        _buildSection(
          '6. Cookies and Tracking',
          'We use cookies and similar technologies to:\n\n'
              '• Remember your preferences and settings\n'
              '• Analyze app usage and performance\n'
              '• Provide personalized content and recommendations\n'
              '• Improve our services\n\n'
              'You can manage cookie preferences through your device settings.',
        ),

        _buildSection(
          '7. Children\'s Privacy',
          'Our services are not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13. If we become aware that we have collected such information, we will take steps to delete it promptly.',
        ),

        _buildSection(
          '8. Changes to This Policy',
          'We may update this Privacy Policy from time to time. We will notify you of any material changes by posting the new policy in the app and updating the "Last updated" date. Your continued use of our services after such changes constitutes acceptance of the updated policy.',
        ),

        _buildSection(
          '9. Contact Us',
          'If you have any questions about this Privacy Policy or our privacy practices, please contact us:\n\n'
              '• Email: privacy@mominstore.com\n'
              '• Phone: 0323 9058518\n'
              '• Address: Momin Store, Kohat, Pakistan\n\n'
              'We will respond to your inquiries within 30 days.',
        ),

        const SizedBox(height: AppSpacing.xxl),

        // Footer
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
          ),
          child: const Text(
            'By using Momin Store, you acknowledge that you have read and understood this Privacy Policy and agree to the collection and use of your information as described herein.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF7F8C8D),
              fontFamily: 'Poppins',
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  /// Builds a section with title and content
  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF7F8C8D),
            fontFamily: 'Poppins',
            height: 1.6,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
