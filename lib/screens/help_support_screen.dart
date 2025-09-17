import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../utils/constants.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<FAQ> _filteredFAQs = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _filteredFAQs = _allFAQs;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'FAQs'),
            Tab(text: 'Contact'),
            Tab(text: 'Guides'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFAQTab(),
          _buildContactTab(),
          _buildGuidesTab(),
        ],
      ),
    );
  }

  Widget _buildFAQTab() {
    return Column(
      children: [
        // Search bar
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.surface,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search FAQs...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _filterFAQs('');
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: AppColors.background,
            ),
            onChanged: (value) {
              _filterFAQs(value);
              setState(() {});
            },
          ),
        ),
        
        // FAQ categories
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _faqCategories.map((category) => Container(
              margin: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                onSelected: (selected) {
                  if (selected) {
                    _filterFAQsByCategory(category);
                  } else {
                    _filteredFAQs = _allFAQs;
                  }
                  setState(() {});
                },
              ),
            )).toList(),
          ),
        ),
        
        // FAQ list
        Expanded(
          child: AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredFAQs.length,
              itemBuilder: (context, index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _FAQItem(faq: _filteredFAQs[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick contact options
          const Text(
            'Get in Touch',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          _ContactOption(
            icon: Icons.email,
            title: 'Email Support',
            subtitle: 'Get help via email (24-48 hours)',
            onTap: () => _openEmailSupport(),
          ),
          
          _ContactOption(
            icon: Icons.phone,
            title: 'Phone Support',
            subtitle: 'Call us during business hours',
            onTap: () => _openPhoneSupport(),
          ),
          
          _ContactOption(
            icon: Icons.chat,
            title: 'Live Chat',
            subtitle: 'Chat with support (Mon-Fri 9AM-5PM)',
            onTap: () => _openLiveChat(),
          ),
          
          _ContactOption(
            icon: Icons.forum,
            title: 'Community Forum',
            subtitle: 'Ask questions in our community',
            onTap: () => _openForum(),
          ),
          
          const SizedBox(height: 32),
          
          // Office hours
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      'Support Hours',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Monday - Friday: 9:00 AM - 5:00 PM'),
                const Text('Saturday: 10:00 AM - 2:00 PM'),
                const Text('Sunday: Closed'),
                const SizedBox(height: 8),
                Text(
                  'Emergency support available 24/7',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Contact form
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Send us a Message',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Message',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Message sent successfully!')),
                      );
                    },
                    child: const Text('Send Message'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'User Guides',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          ..._userGuides.map((guide) => _GuideItem(guide: guide)),
          
          const SizedBox(height: 32),
          
          // Video tutorials
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.play_circle, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      'Video Tutorials',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _VideoTutorial(
                  title: 'Getting Started',
                  duration: '3:45',
                  onTap: () => _playVideo('getting_started'),
                ),
                _VideoTutorial(
                  title: 'Managing Tokens',
                  duration: '5:20',
                  onTap: () => _playVideo('managing_tokens'),
                ),
                _VideoTutorial(
                  title: 'Using the Menu',
                  duration: '2:15',
                  onTap: () => _playVideo('using_menu'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Quick tips
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tips_and_updates, color: Colors.blue.shade600),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Tips',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TipItem(tip: 'Purchase tokens in the morning for better meal planning'),
                _TipItem(tip: 'Check your token balance regularly to avoid running out'),
                _TipItem(tip: 'Use the search feature to quickly find menu items'),
                _TipItem(tip: 'Enable notifications to get reminders about your tokens'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _filterFAQs(String query) {
    if (query.isEmpty) {
      _filteredFAQs = _allFAQs;
    } else {
      _filteredFAQs = _allFAQs.where((faq) =>
        faq.question.toLowerCase().contains(query.toLowerCase()) ||
        faq.answer.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }

  void _filterFAQsByCategory(String category) {
    _filteredFAQs = _allFAQs.where((faq) => faq.category == category).toList();
  }

  void _openEmailSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening email client...')),
    );
  }

  void _openPhoneSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calling support: +1-555-LUNCH')),
    );
  }

  void _openLiveChat() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting live chat...')),
    );
  }

  void _openForum() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening community forum...')),
    );
  }

  void _playVideo(String videoId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Playing video: $videoId')),
    );
  }
}

// Models and data
class FAQ {
  final String question;
  final String answer;
  final String category;

  FAQ({required this.question, required this.answer, required this.category});
}

class UserGuide {
  final String title;
  final String description;
  final IconData icon;
  final List<String> steps;

  UserGuide({
    required this.title,
    required this.description,
    required this.icon,
    required this.steps,
  });
}

// Sample data
final List<String> _faqCategories = [
  'General', 'Tokens', 'Menu', 'Account', 'Payment', 'Technical'
];

final List<FAQ> _allFAQs = [
  FAQ(
    question: 'How do I purchase tokens?',
    answer: 'You can purchase tokens from the home screen by tapping the "Buy Token" button. You can select up to 2 tokens per purchase.',
    category: 'Tokens',
  ),
  FAQ(
    question: 'What happens if I don\'t use my tokens?',
    answer: 'Tokens expire after 12 hours. Unused tokens will automatically expire and cannot be refunded.',
    category: 'Tokens',
  ),
  FAQ(
    question: 'How do I view the canteen menu?',
    answer: 'Tap the "Canteen Menu" button on the home screen to browse available food items and their details.',
    category: 'Menu',
  ),
  FAQ(
    question: 'Can I change my password?',
    answer: 'Yes, go to Settings > Security & Privacy > Change Password to update your password.',
    category: 'Account',
  ),
  FAQ(
    question: 'How do I enable notifications?',
    answer: 'Go to Settings > Notifications and toggle on the notifications you want to receive.',
    category: 'General',
  ),
  FAQ(
    question: 'What payment methods are accepted?',
    answer: 'We accept credit cards, debit cards, and mobile payment methods like Apple Pay and Google Pay.',
    category: 'Payment',
  ),
  FAQ(
    question: 'The app is running slowly. What should I do?',
    answer: 'Try clearing the app cache in Settings > Data & Storage > Clear Cache. If issues persist, restart the app.',
    category: 'Technical',
  ),
  FAQ(
    question: 'How do I search for specific food items?',
    answer: 'Use the search icon in the menu screen to find specific dishes, ingredients, or categories.',
    category: 'Menu',
  ),
  FAQ(
    question: 'Can I get a refund for unused tokens?',
    answer: 'Tokens are non-refundable once purchased. Make sure to use them within the 12-hour validity period.',
    category: 'Tokens',
  ),
  FAQ(
    question: 'How do I update my profile information?',
    answer: 'Go to Settings > Account > Profile Information to edit your name and other details.',
    category: 'Account',
  ),
];

final List<UserGuide> _userGuides = [
  UserGuide(
    title: 'Getting Started',
    description: 'Learn the basics of using the lunch token app',
    icon: Icons.play_arrow,
    steps: [
      'Create your account or sign in',
      'Purchase your first token from the home screen',
      'Browse the canteen menu',
      'Use your token for meals',
    ],
  ),
  UserGuide(
    title: 'Managing Your Tokens',
    description: 'How to buy, use, and track your tokens',
    icon: Icons.token,
    steps: [
      'Check your token balance on the home screen',
      'Purchase tokens (max 2 per day)',
      'View token expiration times',
      'Check your token history',
    ],
  ),
  UserGuide(
    title: 'Exploring the Menu',
    description: 'Find and learn about available food items',
    icon: Icons.restaurant_menu,
    steps: [
      'Open the canteen menu from home screen',
      'Browse by categories or view all items',
      'Use search to find specific items',
      'Check item details, ratings, and ingredients',
    ],
  ),
  UserGuide(
    title: 'Account Settings',
    description: 'Customize your app experience',
    icon: Icons.settings,
    steps: [
      'Access settings from the profile screen',
      'Update notification preferences',
      'Change your password',
      'Adjust app preferences',
    ],
  ),
];

// Custom widgets
class _FAQItem extends StatefulWidget {
  final FAQ faq;

  const _FAQItem({required this.faq});

  @override
  State<_FAQItem> createState() => _FAQItemState();
}

class _FAQItemState extends State<_FAQItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        title: Text(
          widget.faq.question,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.faq.category,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              widget.faq.answer,
              style: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: AppColors.textSecondary.withOpacity(0.7),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        tileColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  final UserGuide guide;

  const _GuideItem({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(guide.icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      guide.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          ...guide.steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _VideoTutorial extends StatelessWidget {
  final String title;
  final String duration;
  final VoidCallback onTap;

  const _VideoTutorial({
    required this.title,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.play_circle, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Text(
        duration,
        style: TextStyle(
          color: AppColors.textSecondary.withOpacity(0.7),
          fontSize: 12,
        ),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}

class _TipItem extends StatelessWidget {
  final String tip;

  const _TipItem({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 8, right: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 