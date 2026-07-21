import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../navigation/main_shell.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';

const _orange = Color(0xFFFF7A00);
const _cyan = Color(0xFF3CD7FF);
const _purple = Color(0xFFD0BCFF);
const _muted = Color(0xFFE0C0AF);

class AudioQualityPage extends StatefulWidget {
  const AudioQualityPage({super.key});

  @override
  State<AudioQualityPage> createState() => _AudioQualityPageState();
}

class _AudioQualityPageState extends State<AudioQualityPage> {
  int selectedQuality = 1;
  bool normalizeVolume = true;
  int selectedPreset = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      bottomNavigationBar: PersistentBottomControls(
        selectedIndex: 3,
        onSelected: (index) => context.go(
          const ['/home', '/discover', '/library', '/profile'][index],
        ),
      ),
      body: Stack(children: [
        const Positioned.fill(child: _AudioBackground()),
        SafeArea(
          child: Column(children: [
            _AudioAppBar(
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/profile')),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(5, 24, 5, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionTitle('Chất lượng phát trực tuyến'),
                        const SizedBox(height: 14),
                        _GlassCard(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                              children: List.generate(_qualityOptions.length,
                                  (index) {
                            final option = _qualityOptions[index];
                            return _QualityOption(
                              title: option.$1,
                              description: option.$2,
                              badge: option.$3,
                              selected: selectedQuality == index,
                              onTap: () =>
                                  setState(() => selectedQuality = index),
                            );
                          })),
                        ),
                        const SizedBox(height: 30),
                        const _SectionTitle('Âm thanh & Tải xuống'),
                        const SizedBox(height: 14),
                        _GlassCard(
                          padding: const EdgeInsets.all(8),
                          child: Column(children: [
                            InkWell(
                              onTap: () => ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(
                                      content: Text(
                                          'Ứng dụng hỗ trợ phát âm thanh trực tiếp.'))),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                child: Row(children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Chất lượng tải xuống',
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600)),
                                        SizedBox(height: 3),
                                        Text('Đang thiết lập: Cao',
                                            style: TextStyle(
                                                color: _muted, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right, color: _muted),
                                ]),
                              ),
                            ),
                            const Divider(color: Color(0x12FFFFFF), height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              child: Row(children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Chuẩn hóa âm lượng',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                      SizedBox(height: 3),
                                      Text(
                                          'Giữ cùng mức âm lượng cho tất cả bài hát',
                                          style: TextStyle(
                                              color: _muted, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: normalizeVolume,
                                  onChanged: (value) =>
                                      setState(() => normalizeVolume = value),
                                  activeThumbColor: _orange,
                                  activeTrackColor: const Color(0x99FF7A00),
                                ),
                              ]),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 30),
                        const Row(children: [
                          Expanded(
                              child: _SectionTitle('Equalizer (Bộ cân bằng)')),
                          Text('ĐANG HOẠT ĐỘNG',
                              style: TextStyle(
                                  color: _cyan,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: .6))
                        ]),
                        const SizedBox(height: 14),
                        _EqualizerCard(
                            onTap: () => ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                    content: Text(
                                        'Chọn preset bên dưới để tinh chỉnh.')))),
                        const SizedBox(height: 16),
                        LayoutBuilder(builder: (context, constraints) {
                          const gap = 16.0;
                          final itemWidth = (constraints.maxWidth - gap) / 2;
                          return Wrap(spacing: gap, runSpacing: gap, children: [
                            SizedBox(
                                width: itemWidth,
                                child: _PresetCard(
                                    icon: Icons.graphic_eq,
                                    color: _purple,
                                    label: 'Bass Boost',
                                    caption: 'PRESET',
                                    selected: selectedPreset == 0,
                                    onTap: () =>
                                        setState(() => selectedPreset = 0))),
                            SizedBox(
                                width: itemWidth,
                                child: _PresetCard(
                                    icon: Icons.spatial_audio_outlined,
                                    color: _cyan,
                                    label: 'Phòng hòa nhạc',
                                    caption: 'SPATIAL',
                                    selected: selectedPreset == 1,
                                    onTap: () =>
                                        setState(() => selectedPreset = 1))),
                          ]);
                        }),
                        const SizedBox(height: 30),
                        FilledButton.icon(
                          onPressed: _save,
                          icon: const Icon(Icons.check),
                          label: const Text('Lưu thiết lập'),
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              backgroundColor: _orange,
                              foregroundColor: const Color(0xFF522300),
                              textStyle: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Future<void> _save() async {
    const values = ['low', 'medium', 'high', 'lossless'];
    try {
      await VibeApi.instance.updateSettings({
        'audio_quality': values[selectedQuality],
        'normalize_volume': normalizeVolume,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã lưu chất lượng âm thanh')));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}

class _AudioAppBar extends StatelessWidget {
  const _AudioAppBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
      height: 62,
      child: Row(children: [
        IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: _orange)),
        const Expanded(
            child: Text('Chất lượng âm thanh',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700))),
        IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined, color: _muted))
      ]));
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Text(title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
          color: _orange, fontSize: 17, fontWeight: FontWeight.w700));
}

class _QualityOption extends StatelessWidget {
  const _QualityOption(
      {required this.title,
      required this.description,
      required this.selected,
      required this.onTap,
      this.badge});
  final String title;
  final String description;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Flexible(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600))),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: _orange.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: _orange.withValues(alpha: .3))),
                          child: Text(badge!,
                              style: const TextStyle(
                                  color: _orange,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700)))
                    ]
                  ]),
                  const SizedBox(height: 3),
                  Text(description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 13)),
                ])),
            const SizedBox(width: 12),
            Container(
                width: 21,
                height: 21,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: selected ? _orange : const Color(0x33FFFFFF),
                        width: 2)),
                child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? _orange : Colors.transparent))),
          ]),
        ),
      );
}

class _EqualizerCard extends StatefulWidget {
  const _EqualizerCard({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_EqualizerCard> createState() => _EqualizerCardState();
}

class _EqualizerCardState extends State<_EqualizerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(24),
        child: _GlassCard(
          padding: const EdgeInsets.all(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(children: [
              SizedBox(
                height: 62,
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final phase = controller.value * math.pi * 2;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _WavePainter(phase: phase),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(_eqValues.length, (index) {
                            final pulse =
                                (math.sin(phase + index * .72) + 1) / 2;
                            final height = 12 +
                                (_eqValues[index] - 8) * (.42 + pulse * .58);
                            return Container(
                              width: 5,
                              height: height.clamp(10, 58),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [_orange, _cyan],
                                ),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Color(0x883CD7FF), blurRadius: 7),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              const Text('Custom Profile 01',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const Text('Nhấn để tinh chỉnh dải tần',
                  style: TextStyle(color: _muted, fontSize: 12)),
            ]),
          ),
        ),
      );
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.phase});
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final normalized = x / size.width;
      final envelope = math.sin(normalized * math.pi);
      final y = size.height / 2 +
          math.sin(normalized * math.pi * 4 + phase) * 10 * envelope;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _cyan.withValues(alpha: .18)
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(colors: [_orange, _cyan, _purple])
            .createShader(Offset.zero & size)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class _PresetCard extends StatelessWidget {
  const _PresetCard(
      {required this.icon,
      required this.color,
      required this.label,
      required this.caption,
      required this.selected,
      required this.onTap});
  final IconData icon;
  final Color color;
  final String label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: _GlassCard(
          selected: selected,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: .18)),
                child: Icon(icon, color: color)),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(caption,
                      style: const TextStyle(
                          color: _muted,
                          fontSize: 9,
                          fontWeight: FontWeight.w700)),
                  Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600))
                ]))
          ]),
        ),
      );
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, this.padding, this.selected = false});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: selected ? _orange : const Color(0x1AFFFFFF)),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x33FF7A00), blurRadius: 20)]
              : null),
      child: child);
}

class _AudioBackground extends StatelessWidget {
  const _AudioBackground();

  @override
  Widget build(BuildContext context) => DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(.9, -.9),
                  radius: 1.2,
                  colors: [
            _orange.withValues(alpha: .1),
            const Color(0xFF09090B)
          ])));
}

const _qualityOptions = [
  ('Tiết kiệm', '24kbps - Giảm mức sử dụng dữ liệu', null),
  ('Bình thường', '96kbps - Cân bằng giữa âm thanh và dữ liệu', null),
  ('Cao', '160kbps - Chất lượng âm thanh rõ nét', null),
  ('Hi-Res Lossless', 'Độ phân giải cao - Yêu cầu kết nối mạnh', 'HQ'),
];

const _eqValues = [18.0, 38.0, 27.0, 49.0, 35.0, 52.0, 30.0, 44.0, 25.0, 39.0];
