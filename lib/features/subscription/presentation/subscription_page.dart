import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/main_shell.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _cyan = Color(0xFF3CD7FF);
const _purple = Color(0xFFD0BCFF);
const _muted = Color(0xFFE0C0AF);

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  int selectedPlan = 1;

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
        const Positioned.fill(child: _PremiumBackground()),
        SafeArea(
          child: Column(children: [
            _SubscriptionHeader(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(5, 18, 5, 24),
                child: Column(children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [_orange, _purple]),
                      boxShadow: [
                        BoxShadow(color: Color(0x66FF7A00), blurRadius: 28)
                      ],
                    ),
                    child: const Icon(Icons.workspace_premium,
                        size: 36, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text('Nâng cấp trải nghiệm',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      'Tận hưởng âm nhạc chất lượng cao không quảng cáo, nghe ngoại tuyến mọi lúc mọi nơi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 28),
                  ...List.generate(
                      _plans.length,
                      (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _PlanCard(
                              plan: _plans[index],
                              selected: selectedPlan == index,
                              onTap: () => setState(() => selectedPlan = index),
                              onSubscribe: () => _subscribe(index),
                            ),
                          )),
                  const SizedBox(height: 16),
                  const Text('Tại sao nên chọn Premium?',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  const _BenefitTile(
                      icon: Icons.block,
                      color: _orange,
                      title: 'Không quảng cáo',
                      description:
                          'Trải nghiệm âm nhạc liền mạch không bị ngắt quãng.'),
                  const _BenefitTile(
                      icon: Icons.download_outlined,
                      color: _cyan,
                      title: 'Nghe ngoại tuyến',
                      description:
                          'Lưu bài hát yêu thích và nghe khi không có mạng.'),
                  const _BenefitTile(
                      icon: Icons.graphic_eq,
                      color: _purple,
                      title: 'Âm thanh Hi-Fi',
                      description:
                          'Độ phân giải cao cho trải nghiệm âm thanh cực đỉnh.'),
                  const _BenefitTile(
                      icon: Icons.skip_next,
                      color: _peach,
                      title: 'Bỏ qua vô hạn',
                      description: 'Chuyển bài hát bất cứ khi nào bạn muốn.'),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Hủy đăng ký bất cứ lúc nào trong cài đặt tài khoản. Điều khoản và điều kiện áp dụng.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Future<void> _subscribe(int index) async {
    if (!ApiClient.instance.isAuthenticated) {
      context.push('/login');
      return;
    }
    const ids = ['student', 'individual', 'family'];
    try {
      await VibeApi.instance.subscribe(ids[index]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã tạo yêu cầu gói ${_plans[index].name}')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
    required this.onSubscribe,
  });
  final _Plan plan;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: selected ? const Color(0x18FF7A00) : const Color(0x0DFFFFFF),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
                color: selected ? _orange : const Color(0x1FFFFFFF),
                width: selected ? 1.5 : 1),
            boxShadow: selected
                ? const [BoxShadow(color: Color(0x33FF7A00), blurRadius: 24)]
                : null,
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (plan.popular)
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: _orange, borderRadius: BorderRadius.circular(20)),
                  child: const Text('PHỔ BIẾN NHẤT',
                      style: TextStyle(
                          color: Color(0xFF522300),
                          fontSize: 9,
                          fontWeight: FontWeight.w800)),
                ),
              ),
            Text(plan.tag,
                style: TextStyle(
                    color: plan.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
            const SizedBox(height: 5),
            Text(plan.name,
                style:
                    const TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Wrap(crossAxisAlignment: WrapCrossAlignment.end, children: [
              Text(plan.price,
                  style: const TextStyle(
                      fontSize: 29, fontWeight: FontWeight.w800)),
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text('/tháng',
                    style: TextStyle(color: _muted, fontSize: 13)),
              ),
            ]),
            const SizedBox(height: 18),
            ...plan.features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle,
                            color: _orange, size: 19),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(feature,
                                style: const TextStyle(fontSize: 13))),
                      ]),
                )),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: onSubscribe,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: selected ? _orange : const Color(0x12FFFFFF),
                foregroundColor:
                    selected ? const Color(0xFF522300) : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26)),
              ),
              child: const Text('Đăng ký ngay',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      );
}

class _BenefitTile extends StatelessWidget {
  const _BenefitTile(
      {required this.icon,
      required this.color,
      required this.title,
      required this.description});
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: color.withValues(alpha: .13)),
              child: Icon(icon, color: color, size: 21)),
          const SizedBox(width: 13),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(description,
                    style: const TextStyle(color: _muted, fontSize: 12)),
              ])),
        ]),
      );
}

class _SubscriptionHeader extends StatelessWidget {
  const _SubscriptionHeader({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 64,
        child: Row(children: [
          IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: _peach)),
          const Expanded(
              child: Text('Gói đăng ký',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          IconButton(
              onPressed: () => showAboutDialog(
                      context: context,
                      applicationName: 'Gói Vibe Trạm',
                      applicationVersion: '1.0',
                      children: const [
                        Text(
                            'Thanh toán sẽ được tích hợp ở bước triển khai cổng thanh toán.')
                      ]),
              icon: const Icon(Icons.info_outline, color: _peach)),
        ]),
      );
}

class _PremiumBackground extends StatelessWidget {
  const _PremiumBackground();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
              center: Alignment(.8, -.8),
              radius: 1.25,
              colors: [Color(0x22571BC1), Color(0xFF09090B)]),
        ),
      );
}

class _Plan {
  const _Plan(this.tag, this.name, this.price, this.features, this.color,
      {this.popular = false});
  final String tag;
  final String name;
  final String price;
  final List<String> features;
  final Color color;
  final bool popular;
}

const _plans = [
  _Plan(
      'TIẾT KIỆM',
      'Sinh viên',
      '29.000đ',
      ['1 tài khoản Premium', 'Âm thanh Lossless', 'Nghe không quảng cáo'],
      _cyan),
  _Plan(
      'TIÊU CHUẨN',
      'Cá nhân',
      '59.000đ',
      [
        'Mọi quyền lợi Premium',
        'Tải về không giới hạn',
        'Phát trên mọi thiết bị',
        'Dùng thử 1 tháng miễn phí'
      ],
      _orange,
      popular: true),
  _Plan(
      'GẮN KẾT',
      'Gia đình',
      '99.000đ',
      [
        '6 tài khoản riêng biệt',
        'Kiểm soát nội dung trẻ em',
        'Playlist chung Family Mix'
      ],
      _purple),
];
