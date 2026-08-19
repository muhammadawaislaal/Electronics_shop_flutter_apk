import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Help & Support Screen - FAQ and contact options
/// Features: Expandable FAQ sections, contact buttons for WhatsApp/Email
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  // FAQ data
  static const List<Map<String, String>> _faqs = [
    {
      'question': 'How do I place an order?',
      'answer':
          'To place an order, browse our products, add items to your cart, and proceed to checkout. You can pay with credit card or choose cash on delivery.',
    },
    {
      'question': 'What are your delivery hours?',
      'answer':
          'We deliver from 8:00 AM to 10:00 PM, 7 days a week. Orders placed after 9:00 PM will be delivered the next day.',
    },
    {
      'question': 'How can I track my order?',
      'answer':
          'Once your order is confirmed, you can track it in the "My Orders" section of your profile. You\'ll receive real-time updates on your order status.',
    },
    {
      'question': 'What is your return policy?',
      'answer':
          'We accept returns for damaged or incorrect items within 24 hours of delivery. Contact our support team with photos of the issue for quick resolution.',
    },
    {
      'question': 'Do you offer refunds?',
      'answer':
          'Yes, we offer full refunds for cancelled orders before preparation and partial refunds for damaged items. Refunds are processed within 3-5 business days.',
    },
    {
      'question': 'What payment methods do you accept?',
      'answer':
          'We accept all major credit cards (Visa, MasterCard, American Express), debit cards, and cash on delivery.',
    },
    {
      'question': 'Is there a minimum order amount?',
      'answer':
          'Yes, the minimum order amount is Rs. 500. Orders above Rs. 2000 qualify for free delivery.',
    },
    {
      'question': 'How do I change my delivery address?',
      'answer':
          'You can add or change your delivery address in the "My Addresses" section of your profile before placing an order.',
    },
    {
      'question': 'What if I\'m not home during delivery?',
      'answer':
          'Our delivery partner will call you before arrival. If you\'re not available, you can reschedule the delivery or ask a neighbor to receive it.',
    },
    {
      'question': 'Do you deliver to my area?',
      'answer':
          'We currently deliver within a 25-mile radius of the city center. Enter your ZIP code during checkout to confirm delivery availability.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Help & Support', showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Section
            _buildContactSection(),

            const SizedBox(height: AppSpacing.xxl),

            // FAQ Section
            _buildFAQSection(),
          ],
        ),
      ),
    );
  }

  /// Builds the contact section with WhatsApp and Email buttons
  Widget _buildContactSection() {
    return Container(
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
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Iconsax.headphone,
                  color: Color(0xFF2ECC71),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Contact Us',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          const Text(
            'Need immediate assistance? Get in touch with our support team.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF7F8C8D),
              fontFamily: 'Poppins',
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Contact Buttons
          Row(
            children: [
              // WhatsApp Button
              Expanded(
                child: _buildContactButton(
                  icon: Iconsax.message,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onPressed: () => _launchWhatsApp(),
                ),
              ),

              const SizedBox(width: AppSpacing.lg),

              // Email Button
              Expanded(
                child: _buildContactButton(
                  icon: Iconsax.sms,
                  label: 'Email',
                  color: const Color(0xFF3498DB),
                  onPressed: () => _launchEmail(),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Phone Button (Full Width)
          _buildContactButton(
            icon: Iconsax.call,
            label: 'Call Support: 0323 9058518',
            color: const Color(0xFFE67E22),
            onPressed: () => _launchPhone(),
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  /// Builds individual contact button
  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the FAQ section with expandable tiles
  Widget _buildFAQSection() {
    return Container(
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
          // Section Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3498DB).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Iconsax.message_question,
                    color: Color(0xFF3498DB),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // FAQ List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _faqs.length,
            separatorBuilder: (context, index) => Container(
              height: 1,
              color: Colors.grey[200],
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            ),
            itemBuilder: (context, index) {
              return _buildFAQTile(_faqs[index]);
            },
          ),
        ],
      ),
    );
  }

  /// Builds individual FAQ expansion tile
  Widget _buildFAQTile(Map<String, String> faq) {
    return ExpansionTile(
      title: Text(
        faq['question']!,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50),
          fontFamily: 'Poppins',
        ),
      ),
      iconColor: const Color(0xFF2ECC71),
      collapsedIconColor: const Color(0xFF7F8C8D),
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      childrenPadding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Text(
            faq['answer']!,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF7F8C8D),
              fontFamily: 'Poppins',
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  /// Launches WhatsApp (placeholder)
  void _launchWhatsApp() {
    // Placeholder for WhatsApp functionality
    debugPrint('WhatsApp contact: 0323 9058518');
    // In a real app, you would use url_launcher package
  }

  /// Launches email client (placeholder)
  void _launchEmail() {
    // Placeholder for email functionality
    debugPrint('Email contact: support@mominstore.com');
    // In a real app, you would use url_launcher package
  }

  /// Launches phone dialer (placeholder)
  void _launchPhone() {
    // Placeholder for phone functionality
    debugPrint('Phone contact: 0323 9058518');
    // In a real app, you would use url_launcher package
  }
}
