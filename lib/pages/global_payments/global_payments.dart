import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/pages/common/work_in_progress_page.dart';

class GlobalPaymentsPage extends StatelessWidget {
  const GlobalPaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xffF2F8FF),
      appBar: AppBar(
        title: Text('Global',
            style:
                textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 24),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.search, size: 24),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Balance Card
              _buildBalanceCard(context, colorScheme, textTheme),

              const SizedBox(height: 24),

              // Action Buttons Row
              _buildActionButtonsRow(context, colorScheme, textTheme),

              const SizedBox(height: 32),

              // Recent Activity Section
              Text(
                'Recent Activity',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              _buildRecentActivityPlaceholder(context, colorScheme, textTheme),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(
      BuildContext context, ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFF0F4F8), // Subtle bluish-grey tint
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04), // Softer shadow
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.white, width: 2), // Clean white border
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimaryLight.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.public, color: kPrimaryLight, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Global Account',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '\$0.00',
            style: textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 40,
              color: colorScheme.onSurface,
              letterSpacing: -1.0,
            ),
          ),
          Text(
            'USD Balance',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '4.0% APY',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const WorkInProgressPage(featureName: 'Add Currency'),
                    ),
                  );
                },
                child: Text(
                  'Add funds',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: kPrimaryLight,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButtonsRow(
      BuildContext context, ColorScheme colorScheme, TextTheme textTheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCircularAction(context, Icons.arrow_downward_rounded, 'Receive',
            const Color(0xFF4CAF50)), // Green
        _buildCircularAction(context, Icons.account_balance_wallet_rounded,
            'Wallet', const Color(0xFF2196F3)), // Blue
        _buildCircularAction(context, Icons.arrow_upward_rounded, 'Send',
            const Color(0xFF9C27B0)), // Purple
        _buildCircularAction(context, Icons.credit_card_rounded, 'Card',
            const Color(0xFFE91E63)), // Pink
        _buildCircularAction(context, Icons.more_horiz_rounded, 'More',
            const Color(0xFF607D8B)), // Blue Grey
      ],
    );
  }

  Widget _buildCircularAction(
      BuildContext context, IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkInProgressPage(featureName: label),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1), // Tonal background
            ),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityPlaceholder(
      BuildContext context, ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_edu_rounded,
              size: 32,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions yet',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start spending to see activity',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
