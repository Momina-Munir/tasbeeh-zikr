import 'package:flutter/material.dart';
import 'package:assignment_2_tasbeeh_zikr/screens/Tasbeeh.dart';
import 'package:assignment_2_tasbeeh_zikr/screens/Counter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ── State: list of all saved Tasbeeh
  final List<Tasbeeh> _tasbeeh = [
    // Pre-loaded sample entries so the screen isn't empty on first run
    Tasbeeh(name: 'SubhanAllah', target: 33, currentCount: 0),
    Tasbeeh(name: 'Alhamdulillah', target: 33, currentCount: 0),
    Tasbeeh(name: 'Allahu Akbar', target: 34, currentCount: 0),
  ];

  // Controllers for the Add-New dialog
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  // ── Show Add-New dialog
  void _showAddDialog() {
    _nameController.clear();
    _targetController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFF1F8E9),
        title: const Row(
          children: [
            Icon(Icons.add_circle, color: Color(0xFF2E7D32), size: 28),
            SizedBox(width: 8),
            Text(
              'New Zikr',
              style: TextStyle(
                color: Color(0xFF1B5E20),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Name field
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name of Zikr',
                hintText: 'e.g. SubhanAllah',
                prefixIcon: const Icon(Icons.mosque, color: Color(0xFF2E7D32)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // ── Target count field
            TextField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Target Count',
                hintText: 'e.g. 33, 100',
                prefixIcon: const Icon(Icons.track_changes, color: Color(0xFF2E7D32)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          // ── Cancel
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          // ── Save
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              final name = _nameController.text.trim();
              final targetText = _targetController.text.trim();

              // Basic validation
              if (name.isEmpty || targetText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in both fields')),
                );
                return;
              }

              final target = int.tryParse(targetText);
              if (target == null || target <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Target must be a positive number'),
                  ),
                );
                return;
              }

              setState(() {
                _tasbeeh.add(
                  Tasbeeh(name: name, target: target),
                );
              });

              Navigator.pop(ctx);
            },
            child: const Text('Add Zikar'),
          ),
        ],
      ),
    );
  }

  // ── Navigate to Counter Screen and await the updated Tasbeeh
  Future<void> _openCounter(int index) async {
    final updated = await Navigator.push<Tasbeeh>(
      context,
      MaterialPageRoute(
        builder: (_) => CounterScreen(tasbeeh: _tasbeeh[index]),
      ),
    );

    // PERSISTENCE: if Counter returned an updated object, save it
    if (updated != null) {
      setState(() {
        _tasbeeh[index] = updated;
      });
    }
  }

  // ── Delete a Tasbeeh with confirmation
  void _deleteTasbeeh(int index) {
    setState(() => _tasbeeh.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Zikar removed')),
    );
  }

  // ── Progress colour helper
  Color _progressColor(Tasbeeh t) {
    if (t.currentCount >= t.target) return const Color(0xFFFFD700); // Gold
    final ratio = t.currentCount / t.target;
    if (ratio >= 0.75) return Colors.orange;
    if (ratio >= 0.5) return const Color(0xFF66BB6A);
    return const Color(0xFF2E7D32);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBE7),

      // ── App Bar
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFFFD700), size: 24),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zikar & Tasbeeh',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'Track your remembrance',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFA5D6A7),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Item count badge
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_tasbeeh.length} Zikar',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Body
      body: _tasbeeh.isEmpty
          ? _buildEmptyState()
          : Column(
        children: [
          // Decorative top banner
          _buildTopBanner(),
          // Scrollable list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: _tasbeeh.length,
              itemBuilder: (context, index) =>
                  _buildTasbeehCard(index),
            ),
          ),
        ],
      ),

      // ── FAB: Add New
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add New',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }

  // ── Top decorative banner
  Widget _buildTopBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
          SizedBox(width: 8),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              letterSpacing: 1,
            ),
            textDirection: TextDirection.rtl,
          ),
          SizedBox(width: 8),
          Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
        ],
      ),
    );
  }

  // ── Individual Tasbeeh card
  Widget _buildTasbeehCard(int index) {
    final t = _tasbeeh[index];
    final ratio = (t.currentCount / t.target).clamp(0.0, 1.0);
    final isComplete = t.currentCount >= t.target;
    final color = _progressColor(t);

    return Dismissible(
      key: Key('${t.name}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => _deleteTasbeeh(index),
      child: GestureDetector(
        onTap: () => _openCounter(index),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: isComplete
                ? Border.all(color: const Color(0xFFFFD700), width: 2)
                : Border.all(color: const Color(0xFFE8F5E9), width: 1),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ── Circular progress indicator
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 6,
                        backgroundColor: const Color(0xFFE8F5E9),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                    isComplete
                        ? const Icon(
                      Icons.check,
                      color: Color(0xFFFFD700),
                      size: 26,
                    )
                        : Text(
                      '${(ratio * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),

                // ── Name + progress text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            t.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          if (isComplete) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Complete!',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF795548),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Count: ${t.currentCount} / ${t.target}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Thin linear progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 5,
                          backgroundColor: const Color(0xFFE8F5E9),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Arrow icon
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mosque, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text(
            'No Zikar yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "Add New" to begin your remembrance',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}