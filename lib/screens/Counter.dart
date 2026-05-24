import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:assignment_2_tasbeeh_zikr/screens/Tasbeeh.dart';

class CounterScreen extends StatefulWidget {
  final Tasbeeh tasbeeh;
  const CounterScreen({super.key, required this.tasbeeh});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with TickerProviderStateMixin {

  late int _count;
  late int _target;
  bool _goalReached = false;


  late AnimationController _pulseController;
  late AnimationController _goalController;
  late AnimationController _shakeController;
  late Animation<double> _pulseAnim;
  late Animation<double> _goalAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _count = widget.tasbeeh.currentCount;
    _target = widget.tasbeeh.target;
    _goalReached = _count >= _target;

    // Pulse: button scales on each tap
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    // Goal banner fades in
    _goalController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _goalAnim = CurvedAnimation(parent: _goalController, curve: Curves.easeIn);

    // Shake when tapping past goal
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );

    if (_goalReached) _goalController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _goalController.dispose();
    _shakeController.dispose();
    super.dispose();
  }


  void _increment() {
    if (_count >= _target) {
      HapticFeedback.mediumImpact();
      _shakeController
        ..reset()
        ..forward();
      return;
    }

    HapticFeedback.lightImpact();
    _pulseController.forward().then((_) => _pulseController.reverse());

    setState(() {
      _count++;
      if (_count >= _target && !_goalReached) {
        _goalReached = true;
        HapticFeedback.heavyImpact();
        _goalController.forward();
      }
    });
  }


  void _reset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Reset Count?',
          style: TextStyle(
              color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
        ),
        content: const Text('This will reset your count back to 0.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _count = 0;
                _goalReached = false;
                _goalController.reset();
              });
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }


  void _goBack() {
    final updated = Tasbeeh(
      name: widget.tasbeeh.name,
      target: _target,
      currentCount: _count,
    );
    Navigator.pop(context, updated);
  }


  Color get _counterColor =>
      _goalReached ? const Color(0xFFFFD700) : const Color(0xFF1565C0);

  Color get _ringColor =>
      _goalReached ? const Color(0xFFFFD700) : const Color(0xFF2E7D32);

  Color get _bgColor =>
      _goalReached ? const Color(0xFFFFFDE7) : const Color(0xFFF9FBE7);

  double get _progress => (_count / _target).clamp(0.0, 1.0);
  int get _remaining => (_target - _count).clamp(0, _target);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: _bgColor,


        appBar: AppBar(
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _goBack,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.tasbeeh.name,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Text(
                'Target: $_target',
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFFA5D6A7)),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Reset count',
              onPressed: _reset,
            ),
          ],
        ),

        body: SafeArea(
          child: Column(
            children: [

              FadeTransition(
                opacity: _goalAnim,
                child: _goalReached
                    ? Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(vertical: 12),
                  color: const Color(0xFFFFD700),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: Color(0xFF795548), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Goal Reached!  MashaAllah',
                        style: TextStyle(
                          color: Color(0xFF4E342E),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.star, color: Color(0xFF795548), size: 18),
                    ],
                  ),
                )
                    : const SizedBox.shrink(),
              ),


              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      // Zikar name pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _goalReached
                                ? const Color(0xFFFFD700)
                                : const Color(0xFFE8F5E9),
                            width: _goalReached ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          widget.tasbeeh.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: _goalReached
                                ? const Color(0xFFFF8F00)
                                : const Color(0xFF1B5E20),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),


                      AnimatedBuilder(
                        animation: _shakeAnim,
                        builder: (context, child) {
                          double shake = 0;
                          if (_shakeController.isAnimating) {
                            shake = 10 *
                                (0.5 -
                                    (_shakeAnim.value - 0.5).abs()) *
                                2;
                          }
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: child,
                          );
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background ring
                            SizedBox(
                              width: 230,
                              height: 230,
                              child: CircularProgressIndicator(
                                value: 1.0,
                                strokeWidth: 14,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _goalReached
                                      ? const Color(0xFFFFD700)
                                      .withOpacity(0.2)
                                      : const Color(0xFFE8F5E9),
                                ),
                              ),
                            ),
                            // Animated foreground ring
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: _progress),
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                              builder: (_, value, __) => SizedBox(
                                width: 230,
                                height: 230,
                                child: CircularProgressIndicator(
                                  value: value,
                                  strokeWidth: 14,
                                  strokeCap: StrokeCap.round,
                                  valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                      _ringColor),
                                ),
                              ),
                            ),
                            // Count text inside ring
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration:
                                  const Duration(milliseconds: 400),
                                  style: TextStyle(
                                    fontSize: 68,
                                    fontWeight: FontWeight.bold,
                                    color: _counterColor,
                                    letterSpacing: -2,
                                  ),
                                  child: Text('$_count'),
                                ),
                                Text(
                                  'of $_target',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),


                      Padding(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 28),
                        child: Row(
                          children: [
                            _statCard(
                              label: 'Done',
                              value: '$_count',
                              color: _goalReached
                                  ? const Color(0xFFFFD700)
                                  : const Color(0xFF2E7D32),
                              icon: Icons.check_circle_outline,
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              label: 'Left',
                              value: '$_remaining',
                              color: _remaining == 0
                                  ? const Color(0xFFFFD700)
                                  : const Color(0xFF1565C0),
                              icon: Icons.radio_button_unchecked,
                            ),
                            const SizedBox(width: 10),
                            _statCard(
                              label: 'Progress',
                              value:
                              '${(_progress * 100).round()}%',
                              color: _goalReached
                                  ? const Color(0xFFFF8F00)
                                  : const Color(0xFF6A1B9A),
                              icon: Icons.trending_up,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),


                      ScaleTransition(
                        scale: _pulseAnim,
                        child: GestureDetector(
                          onTap: _increment,
                          child: AnimatedContainer(
                            duration:
                            const Duration(milliseconds: 400),
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _goalReached
                                  ? const Color(0xFFFFD700)
                                  : const Color(0xFF2E7D32),
                              boxShadow: [
                                BoxShadow(
                                  color: (_goalReached
                                      ? const Color(0xFFFFD700)
                                      : const Color(0xFF2E7D32))
                                      .withOpacity(0.4),
                                  blurRadius: 28,
                                  spreadRadius: 4,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _goalReached
                                      ? Icons.star_rounded
                                      : Icons.touch_app_rounded,
                                  color: Colors.white,
                                  size: 46,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _goalReached
                                      ? 'MashaAllah!'
                                      : 'Tap to Count',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),


                      Column(
                        children: [
                          IconButton(
                            onPressed: _reset,
                            icon: const Icon(Icons.refresh_rounded),
                            iconSize: 26,
                            color: Colors.grey.shade400,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(12),
                              side: BorderSide(
                                  color: Colors.grey.shade200),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Reset',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade400),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Bead dots (shown when target <= 100)
                      if (_target <= 100) _buildBeads(),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Stat mini-card ─────────────────────────────────────────────────────────
  Widget _statCard({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding:
        const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8F5E9)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color),
            ),
            Text(
              label,
              style: TextStyle(
                  fontSize: 10, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBeads() {
    final show = _target.clamp(1, 100);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          Text(
            'Progress beads',
            style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade400,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            alignment: WrapAlignment.center,
            children: List.generate(show, (i) {
              final filled = i < _count;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? (_goalReached
                      ? const Color(0xFFFFD700)
                      : const Color(0xFF2E7D32))
                      : const Color(0xFFE8F5E9),
                  border: Border.all(
                    color: filled
                        ? Colors.transparent
                        : const Color(0xFFB2DFDB),
                    width: 0.5,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}