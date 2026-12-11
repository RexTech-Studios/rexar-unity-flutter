import 'package:flutter/material.dart';

/// A service or product shown in the app. Edit [sampleServices] and
/// [sampleProducts] below to change what the pages display.
class Offering {
  const Offering({
    required this.title,
    required this.summary,
    required this.description,
    required this.icon,
    this.price,
    this.features = const [],
  });

  final String title;
  final String summary;
  final String description;
  final IconData icon;
  final String? price;
  final List<String> features;
}

const sampleServices = <Offering>[
  Offering(
    title: 'Web Development',
    summary: 'Fast, responsive websites and web apps.',
    description: 'We design and build websites and web applications tailored to your business, from landing pages to full platforms.',
    icon: Icons.language,
    price: 'From \$499',
    features: ['Responsive design', 'SEO friendly', 'CMS integration'],
  ),
  Offering(
    title: 'Mobile Apps',
    summary: 'Cross-platform apps for Android, iOS and more.',
    description: 'Native-quality mobile apps built once with Flutter and shipped to multiple platforms.',
    icon: Icons.phone_android,
    price: 'From \$1,499',
    features: ['Android & iOS', 'Offline support', 'App store publishing'],
  ),
  Offering(
    title: 'UI / UX Design',
    summary: 'Clear, modern interfaces people enjoy using.',
    description: 'User research, wireframes and polished visual design that make your product easy to use.',
    icon: Icons.brush,
    price: 'From \$299',
    features: ['Wireframes', 'Prototypes', 'Design systems'],
  ),
  Offering(
    title: 'Support & Maintenance',
    summary: 'Keep everything updated and running smoothly.',
    description: 'Ongoing updates, monitoring and bug fixes so your software stays secure and reliable.',
    icon: Icons.support_agent,
    price: '\$99 / month',
    features: ['Monitoring', 'Security updates', 'Priority support'],
  ),
];

const sampleProducts = <Offering>[
  Offering(
    title: 'Starter Kit',
    summary: 'Everything you need to get going.',
    description: 'A ready-made starter package with templates and setup guidance for new projects.',
    icon: Icons.rocket_launch,
    price: '\$49',
    features: ['Templates', 'Setup guide', 'Email support'],
  ),
  Offering(
    title: 'Pro Suite',
    summary: 'Advanced tools for growing teams.',
    description: 'The full toolset with team collaboration, analytics and priority support.',
    icon: Icons.workspace_premium,
    price: '\$199',
    features: ['Team seats', 'Analytics', 'Priority support'],
  ),
  Offering(
    title: 'Enterprise',
    summary: 'Custom solutions at scale.',
    description: 'Dedicated onboarding, custom integrations and an SLA for larger organisations.',
    icon: Icons.business,
    price: 'Contact us',
    features: ['Custom integrations', 'SLA', 'Dedicated manager'],
  ),
];
