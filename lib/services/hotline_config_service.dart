import 'package:url_launcher/url_launcher.dart';

class HotlineInfo {
  final String region;
  final String name;
  final String callNumber;
  final String smsNumber;
  final String smsBody;
  final String webUrl;
  final String description;

  const HotlineInfo({
    required this.region,
    required this.name,
    required this.callNumber,
    required this.smsNumber,
    required this.smsBody,
    required this.webUrl,
    required this.description,
  });
}

class HotlineConfigService {
  static const List<HotlineInfo> hotlines = [
    HotlineInfo(
      region: 'United States',
      name: '988 Suicide & Crisis Lifeline',
      callNumber: '988',
      smsNumber: '988',
      smsBody: '',
      webUrl: 'https://988lifeline.org',
      description: 'Free, confidential 24/7 support for anyone in suicidal crisis or emotional distress.',
    ),
    HotlineInfo(
      region: 'United States',
      name: 'Crisis Text Line',
      callNumber: '',
      smsNumber: '741741',
      smsBody: 'HOME',
      webUrl: 'https://www.crisistextline.org',
      description: 'Text HOME to 741741 to connect with a crisis counselor 24/7.',
    ),
    HotlineInfo(
      region: 'Canada',
      name: 'Talk Suicide Canada',
      callNumber: '18334564566',
      smsNumber: '45645',
      smsBody: '',
      webUrl: 'https://talksuicide.ca',
      description: 'Call 1-833-456-4566 or text 45645 (4 PM - midnight ET).',
    ),
    HotlineInfo(
      region: 'United Kingdom',
      name: 'Samaritans UK',
      callNumber: '116123',
      smsNumber: '',
      smsBody: '',
      webUrl: 'https://www.samaritans.org',
      description: 'Call 116 123 for free, 24/7 confidential support.',
    ),
    HotlineInfo(
      region: 'Rwanda',
      name: 'Rwanda Emergency & Mental Health Helpline',
      callNumber: '114',
      smsNumber: '',
      smsBody: '',
      webUrl: 'https://rbc.gov.rw',
      description: 'Free 24/7 national emergency and mental health helpline operated by Rwanda Biomedical Centre (Toll-free: 114).',
    ),
    HotlineInfo(
      region: 'Rwanda',
      name: 'Ndera Neuropsychiatric Hospital',
      callNumber: '+250788308226',
      smsNumber: '',
      smsBody: '',
      webUrl: 'https://caraesnderahospital.rw',
      description: 'Specialized psychiatric and crisis support line in Rwanda.',
    ),
    HotlineInfo(
      region: 'Africa',
      name: 'South African Depression & Anxiety Group (SADAG)',
      callNumber: '+27112344837',
      smsNumber: '31393',
      smsBody: '',
      webUrl: 'https://www.sadag.org',
      description: 'Pan-African 24/7 mental health & suicide prevention support line.',
    ),
    HotlineInfo(
      region: 'Africa',
      name: 'Befrienders Kenya & East Africa',
      callNumber: '+254722178177',
      smsNumber: '',
      smsBody: '',
      webUrl: 'https://befrienderskenya.org',
      description: 'Free, confidential suicide prevention and emotional support across East Africa.',
    ),
    HotlineInfo(
      region: 'International',
      name: 'Befrienders Worldwide',
      callNumber: '',
      smsNumber: '',
      smsBody: '',
      webUrl: 'https://www.befrienders.org',
      description: 'Find a confidential helpline near you anywhere in the world.',
    ),
  ];

  static Future<bool> makeCall(String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri);
    }
    return false;
  }

  static Future<bool> sendSms(String number, String body) async {
    final Uri uri = Uri(
      scheme: 'sms',
      path: number,
      queryParameters: body.isNotEmpty ? {'body': body} : null,
    );
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri);
    }
    return false;
  }

  static Future<bool> openWeb(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
