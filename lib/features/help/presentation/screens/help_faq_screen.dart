import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class _FaqItem {
  final String question;
  final String answer;
  final String category;

  const _FaqItem({
    required this.question,
    required this.answer,
    required this.category,
  });
}

const _categories = ['All', 'Booking', 'Payment', 'Account', 'Courts'];

const _faqs = [
  _FaqItem(
    question: 'How do I book a court?',
    answer:
        'Go to the Calendar tab, select your preferred date and time slot, choose a court, '
        'and tap "Book". You will be prompted to confirm and pay via Telebirr.',
    category: 'Booking',
  ),
  _FaqItem(
    question: 'What are the court rates?',
    answer:
        'Peak hours (5:00 PM - 10:00 PM weekdays, all day weekends) are 350 ETB/hour. '
        'Off-peak hours are 200 ETB/hour. ALPA members receive discounted rates.',
    category: 'Payment',
  ),
  _FaqItem(
    question: 'How do I cancel a booking?',
    answer:
        'Go to My Bookings, select the booking you wish to cancel, and tap "Cancel Booking". '
        'Cancellations more than 2 hours before the slot receive a 50% refund. '
        'Less than 2 hours: no refund. No-shows are charged full price.',
    category: 'Booking',
  ),
  _FaqItem(
    question: 'What payment methods are accepted?',
    answer:
        'We currently accept Telebirr for all payments. A USSD push notification will be '
        'sent to your registered phone number. Enter your Telebirr PIN to confirm.',
    category: 'Payment',
  ),
  _FaqItem(
    question: 'How do I change my password?',
    answer:
        'Go to Account > Change Password. Enter your current password, then your new password '
        'twice to confirm. Your new password must be at least 8 characters.',
    category: 'Account',
  ),
  _FaqItem(
    question: 'How do I change my Telebirr number?',
    answer:
        'Go to Account > Linked Telebirr > tap Edit. Enter your new number and verify with an OTP.',
    category: 'Payment',
  ),
  _FaqItem(
    question: 'What are peak hours?',
    answer:
        'Peak hours are 5:00 PM to 10:00 PM on weekdays and all day on weekends. '
        'Peak rate is 350 ETB/hour. Off-peak rate is 200 ETB/hour.',
    category: 'Courts',
  ),
];

class HelpFAQScreen extends StatefulWidget {
  const HelpFAQScreen({super.key});

  @override
  State<HelpFAQScreen> createState() => _HelpFAQScreenState();
}

class _HelpFAQScreenState extends State<HelpFAQScreen> {
  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);

  String _selectedCategory = 'All';
  String _searchQuery = '';
  int? _openIndex;

  List<_FaqItem> get _filteredFaqs {
    var results = _faqs.toList();
    if (_selectedCategory != 'All') {
      results = results.where((f) => f.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      results = results
          .where((f) =>
              f.question.toLowerCase().contains(query) ||
              f.answer.toLowerCase().contains(query))
          .toList();
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFaqs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Help & FAQ',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: GoogleFonts.dmSans(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search FAQs...',
                  hintStyle: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: AppColors.mutedForeground,
                  ),
                  prefixIcon: const Icon(Icons.search,
                      size: 18, color: AppColors.mutedForeground),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? _amber : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        border: selected
                            ? null
                            : Border.all(color: AppColors.mutedForeground),
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // FAQ items
            ...List.generate(filtered.length, (i) {
              final faq = filtered[i];
              final isOpen = _openIndex == i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _openIndex = isOpen ? null : i),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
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
                            Expanded(
                              child: Text(
                                faq.question,
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                            ),
                            Icon(
                              isOpen
                                  ? Icons.keyboard_arrow_down
                                  : Icons.chevron_right,
                              size: 18,
                              color: AppColors.mutedForeground,
                            ),
                          ],
                        ),
                        if (isOpen) ...[
                          const SizedBox(height: 12),
                          Text(
                            faq.answer,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.mutedForeground,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),

            // Contact Admin section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Still need help?',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Contact the ALPA Tennis admin team',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Contact admin feature coming soon')),
                      );
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: _amber,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.chat_bubble_outline,
                              size: 14, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Message Admin',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
