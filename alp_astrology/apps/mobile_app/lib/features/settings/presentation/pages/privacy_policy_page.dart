import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_neumorphism.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bodyStyle = GoogleFonts.inter(
      fontSize: 16,
      height: 1.42,
      color: AlpBrandColors.textPrimary,
      fontWeight: FontWeight.w600,
    );
    final sectionTitleStyle = GoogleFonts.inter(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      color: AlpBrandColors.textPrimary,
    );

    return Scaffold(
      backgroundColor: AlpNeumorphism.surface,
      appBar: const AlpGradientAppBar(title: 'Privacy Policy'),
      body: AlpResponsiveScreen(
        top: false,
        child: ListView(
          padding: AlpResponsive.pagePadding(context).copyWith(top: 14),
          children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
            decoration: BoxDecoration(
              color: AlpNeumorphism.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AlpNeumorphism.raised(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akshaya Lagna Paddati app is built as a Freemium app. This SERVICE is provided at no hidden cost and is intended for use as is.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 14),
                Text(
                  'This page is used to inform visitors regarding my policies with the collection, use, and disclosure of Personal Information if anyone decided to use my Service.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 14),
                Text(
                  'If you choose to use my Service, then you agree to the collection and use of information in relation to this policy. The Personal Information that I collect is used for providing and improving the Service. I will not use or share your information with anyone except as described in this Privacy Policy.',
                  style: bodyStyle,
                ),
                const SizedBox(height: 14),
                Text(
                  'The terms used in this Privacy Policy have the same meanings as in our Terms and Conditions, which is accessible at Akshaya Lagna Paddati unless otherwise defined in this Privacy Policy.',
                  style: bodyStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Information Collection and Use',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'For a better experience, while using our Service, I may require you to provide us with certain personally identifiable information, including but not limited to Birth details, Crash logs. The information that I request will be retained on your device and is not collected by me in any way.',
              'The app does use third party services that may collect information used to identify you.',
            ],
            bulletHeading:
                'Privacy policy of third party service providers used by the app',
            bullets: const ['Google Play Services'],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Log Data',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'I want to inform you that whenever you use my Service, in a case of an error in the app I collect data and information (through third party products) on your phone called Log Data. This Log Data may include information such as your device Internet Protocol ("IP") address, device name, operating system version, the configuration of the app when utilizing my Service, the time and date of your use of the Service, and other statistics.',
            ],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Cookies',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'Cookies are files with a small amount of data that are commonly used as anonymous unique identifiers. These are sent to your browser from the websites that you visit and are stored on your device\'s internal memory.',
              'This Service does not use these "cookies" explicitly. However, the app may use third party code and libraries that use "cookies" to collect information and improve their services. You have the option to either accept or refuse these cookies and know when a cookie is being sent to your device. If you choose to refuse our cookies, you may not be able to use some portions of this Service.',
            ],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Service Providers',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'I may employ third-party companies and individuals due to the following reasons:',
            ],
            bullets: const [
              'To facilitate our Service',
              'To provide the Service on our behalf',
              'To perform Service-related services',
              'To assist us in analyzing how our Service is used',
            ],
            footer:
                'I want to inform users of this Service that these third parties have access to your Personal Information. The reason is to perform the tasks assigned to them on our behalf. However, they are obligated not to disclose or use the information for any other purpose.',
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Security',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'I value your trust in providing us your Personal Information, thus we are striving to use commercially acceptable means of protecting it. But remember that no method of transmission over the internet, or method of electronic storage is 100% secure and reliable, and I cannot guarantee its absolute security.',
            ],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Links to Other Sites',
            sectionTitleStyle: sectionTitleStyle,
            bodyStyle: bodyStyle,
            paragraphs: const [
              'This Service may contain links to other sites. If you click on a third-party link, you will be directed to that site. Note that these external sites are not operated by me. Therefore, I strongly advise you to review the Privacy Policy of these websites. I have no control over and assume no responsibility for the content, privacy policies, or practices of any third-party sites or services.',
            ],
          ),
        ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.sectionTitleStyle,
    required this.bodyStyle,
    required this.paragraphs,
    this.bulletHeading,
    this.bullets = const [],
    this.footer,
  });

  final String title;
  final TextStyle sectionTitleStyle;
  final TextStyle bodyStyle;
  final List<String> paragraphs;
  final String? bulletHeading;
  final List<String> bullets;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AlpNeumorphism.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AlpNeumorphism.raised(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: sectionTitleStyle),
          const SizedBox(height: 10),
          ...paragraphs.map(
            (paragraph) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(paragraph, style: bodyStyle),
            ),
          ),
          if (bullets.isNotEmpty) ...[
            if (bulletHeading != null) Text(bulletHeading!, style: bodyStyle),
            const SizedBox(height: 8),
            ...bullets.map(
              (bullet) => Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 18),
                child: Text('• $bullet', style: bodyStyle),
              ),
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 8),
            Text(footer!, style: bodyStyle),
          ],
        ],
      ),
    );
  }
}

