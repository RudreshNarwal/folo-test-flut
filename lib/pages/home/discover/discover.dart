import 'package:flutter/material.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/pages/common/work_in_progress_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F8FF),
      appBar: AppBar(
        backgroundColor: Colors
            .transparent, // Transparent for gradient look if needed or just clean
        elevation: 0,
        title: const Text(
          'Discover',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _buildGridItem(
              context,
              title: 'Free Credit Score',
              icon: Icons.speed_rounded,
              color: const Color(0xFF6200EA), // Deep Purple
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const WorkInProgressPage(
                        featureName: 'Free Credit Score')));
              },
            ),
            _buildGridItem(
              context,
              title: 'Quick Boost',
              icon: Icons.bolt_rounded,
              color: const Color(0xFFFF6D00), // Orange
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        const WorkInProgressPage(featureName: 'Quick Boost')));
              },
            ),
            _buildGridItem(
              context,
              title: 'Pay Later',
              icon: Icons.schedule_rounded,
              color: const Color(0xFF2962FF), // Blue
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        const WorkInProgressPage(featureName: 'Pay Later')));
              },
            ),
            _buildGridItem(
              context,
              title: 'Auto Pay',
              icon: Icons.autorenew_rounded,
              color: const Color(0xFF00C853), // Green
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        const WorkInProgressPage(featureName: 'Auto Pay')));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
