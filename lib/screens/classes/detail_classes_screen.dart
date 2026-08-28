import 'package:flutter/material.dart';

class DetailClassesScreen extends StatelessWidget {
  const DetailClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final backgroundColor = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFFC1C7CE) : const Color(0xFF5F6263);
    final cardColor = isDark ? const Color(0xFF191C1D) : Colors.white;
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFDCDEDF);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.appBarTheme.iconTheme?.color, shadows: theme.appBarTheme.iconTheme?.shadows),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('OTISTA GYM',
          style: theme.appBarTheme.titleTextStyle,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Classes',
              style: theme.appBarTheme.titleTextStyle?.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upcoming scheduled sessions (Kelas Terjadwal Saya)',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'This Week',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: onSurface,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list, size: 16),
                  label: const Text('Filter'),
                  style: TextButton.styleFrom(
                    foregroundColor: primaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Dummy Horizontal Date Selector
            SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildDatePill('Mon', '12', false, cardColor, borderColor, onSurfaceVariant, onSurface),
                  const SizedBox(width: 12),
                  _buildDatePill('Tue', '13', true, primaryContainer, borderColor, Colors.black, Colors.black),
                  const SizedBox(width: 12),
                  _buildDatePill('Wed', '14', false, cardColor, borderColor, onSurfaceVariant, onSurface),
                  const SizedBox(width: 12),
                  _buildDatePill('Thu', '15', false, cardColor, borderColor, onSurfaceVariant, onSurface),
                  const SizedBox(width: 12),
                  _buildDatePill('Fri', '16', false, cardColor, borderColor, onSurfaceVariant, onSurface),
                  const SizedBox(width: 12),
                  _buildDatePill('Sat', '17', false, cardColor, borderColor, onSurfaceVariant, onSurface),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Class List
            _buildClassCard(
              'Strength', 'Powerlifting Basics', '07:00 AM - 08:30 AM',
              'Budi S.', 'Area 1', cardColor, borderColor, onSurface, onSurfaceVariant, primaryContainer
            ),
            const SizedBox(height: 16),
            _buildClassCard(
              'Cardio', 'HIIT Explosion', '17:30 PM - 18:15 PM',
              'Sarah K.', 'Studio B', cardColor, borderColor, onSurface, onSurfaceVariant, primaryContainer
            ),
            const SizedBox(height: 16),
            _buildClassCard(
              'Recovery', 'Flow Yoga', '19:00 PM - 20:00 PM',
              'Dina M.', 'Zen Room', cardColor, borderColor, onSurface, onSurfaceVariant, primaryContainer
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePill(String day, String date, bool isActive, Color bgColor, Color borderColor, Color textColor, Color dateColor) {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? Colors.transparent : borderColor),
        boxShadow: isActive ? [
          BoxShadow(color: bgColor.withValues(alpha: 0.5), blurRadius: 8)
        ] : [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 20,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              color: dateColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(
    String category, String name, String time, String coach, String location,
    Color cardColor, Color borderColor, Color onSurface, Color onSurfaceVariant, Color primaryContainer
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              category.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: onSurface,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: onSurfaceVariant),
              const SizedBox(width: 4),
              Text(
                time,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: primaryContainer.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person, size: 16, color: primaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Coach', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: onSurfaceVariant)),
                      Text(coach, style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600, color: onSurface)),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(location, style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Batalkan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}



