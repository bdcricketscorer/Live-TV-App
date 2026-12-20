import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const LiveTvApp());

const navy = Color(0xFF071326);
const panel = Color(0xFF10213A);
const accent = Color(0xFF12C96B);

class LiveTvApp extends StatelessWidget {
  const LiveTvApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Live TV App',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: navy,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    home: const HomeScreen(),
  );
}

class TvChannel {
  final String name, category, region, description, streamUrl;
  final IconData icon;
  const TvChannel(this.name, this.category, this.region, this.description, this.icon, this.streamUrl);
}

const channels = <TvChannel>[
  TvChannel('BTV', 'Bangladesh', 'BD', 'Bangladesh Television — official live stream', Icons.live_tv, 'https://www.btvlive.gov.bd/channel/BTV'),
  TvChannel('BTV News', 'Bangladesh', 'BD', 'Official news channel live stream', Icons.newspaper, 'https://www.btvlive.gov.bd/channel/BTV-News'),
  TvChannel('BTV Chattogram', 'Bangladesh', 'BD', 'Official Chattogram channel live stream', Icons.public, 'https://www.btvlive.gov.bd/channel/BTV-Chattogram'),
  TvChannel('Sangsad TV', 'Bangladesh', 'BD', 'Official parliamentary television live stream', Icons.account_balance, 'https://www.btvlive.gov.bd/channel/Sangsad-Television'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String category = 'All';
  String query = '';
  Set<String> favorites = {};
  final searchController = TextEditingController();

  @override
  void initState() { super.initState(); _loadFavorites(); }
  Future<void> _loadFavorites() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => favorites = (p.getStringList('favorites') ?? []).toSet());
  }
  Future<void> _toggleFavorite(String name) async {
    setState(() { if (!favorites.add(name)) favorites.remove(name); });
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favorites', favorites.toList());
  }
  @override
  void dispose() { searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cats = ['All', 'Bangladesh'];
    final visible = channels.where((c) {
      final matchesCategory = category == 'All' || c.category == category;
      final matchesQuery = c.name.toLowerCase().contains(query.toLowerCase());
      final matchesTab = tab != 1 || favorites.contains(c.name);
      return matchesCategory && matchesQuery && matchesTab;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: SvgPicture.asset('assets/branding/live_tv_app_logo.svg', width: 42, height: 42)),
          const SizedBox(width: 10),
          const Text('Live TV App', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .2)),
        ]),
        actions: [IconButton(onPressed: () => setState(() { query=''; searchController.clear(); category='All'; }), icon: const Icon(Icons.refresh), tooltip: 'Refresh')],
      ),
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 14), child: Container(
          padding: const EdgeInsets.all(18), decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF123E63), Color(0xFF10233D)]),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('YOUR WORLD, LIVE', style: TextStyle(color: Color(0xFF63E6A0), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2)),
              SizedBox(height: 8), Text('Watch what\nyou love.', style: TextStyle(fontSize: 25, height: 1.15, fontWeight: FontWeight.w900)),
              SizedBox(height: 8), Text('TV • Sports • News • Entertainment', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
            const Icon(Icons.live_tv_rounded, size: 68, color: Color(0xFF5BCBFF)),
          ]),
        )),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(
          controller: searchController,
          onChanged: (v) => setState(() => query=v),
          decoration: InputDecoration(
            hintText: 'Search channels...',
            prefixIcon: const Icon(Icons.search),
            filled: true, fillColor: panel,
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        )),
        const SizedBox(height: 14),
        SizedBox(height: 40, child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: cats.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => ChoiceChip(
            label: Text(cats[i]), selected: category == cats[i],
            onSelected: (_) => setState(() => category=cats[i]),
            selectedColor: accent, backgroundColor: panel,
            labelStyle: TextStyle(color: category == cats[i] ? Colors.black : Colors.white70, fontWeight: FontWeight.w700),
            side: BorderSide.none,
          ),
        )),
        Padding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 10), child: Row(children: [
          Text(tab == 1 ? 'YOUR FAVORITES' : 'EXPLORE CHANNELS', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
          const Spacer(), Text('${visible.length} items', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ])),
        Expanded(child: visible.isEmpty
          ? const Center(child: Text('No channels found', style: TextStyle(color: Colors.white54)))
          : GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.23, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: visible.length,
            itemBuilder: (_, i) {
              final c = visible[i]; final fav = favorites.contains(c.name);
              return Container(
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChannelPlayerScreen(channel: c))),
                  child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withValues(alpha: .13), borderRadius: BorderRadius.circular(12)), child: Icon(c.icon, color: accent)),
                      const Spacer(), IconButton(onPressed: () => _toggleFavorite(c.name), icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.redAccent : Colors.white54), visualDensity: VisualDensity.compact),
                    ]),
                    const Spacer(), Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4), Text(c.region, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  ])),
                ),
              );
            },
          )),
      ])),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF09182B), indicatorColor: accent.withValues(alpha: .2),
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab=v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.favorite_rounded), label: 'Favorites'),
        ],
      ),
    );
  }
}


class ChannelPlayerScreen extends StatefulWidget {
  final TvChannel channel;
  const ChannelPlayerScreen({super.key, required this.channel});

  @override
  State<ChannelPlayerScreen> createState() => _ChannelPlayerScreenState();
}

class _ChannelPlayerScreenState extends State<ChannelPlayerScreen> {
  late final WebViewController controller;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000))
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() { loading = true; error = null; }),
        onPageFinished: (_) => setState(() => loading = false),
        onWebResourceError: (e) {
          if (e.isForMainFrame == true) setState(() { loading = false; error = e.description; });
        },
      ))
      ..loadRequest(Uri.parse(widget.channel.streamUrl));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: navy,
      title: Text(widget.channel.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          tooltip: 'Reload stream',
          onPressed: () { setState(() { loading = true; error = null; }); controller.reload(); },
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Stack(children: [
      WebViewWidget(controller: controller),
      if (loading) const Align(
        alignment: Alignment.topCenter,
        child: LinearProgressIndicator(color: accent, backgroundColor: Colors.white12),
      ),
      if (error != null) Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off, color: Colors.orangeAccent, size: 42),
            const SizedBox(height: 12),
            const Text('লাইভ স্ট্রিম লোড হচ্ছে না', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 14),
            FilledButton.icon(onPressed: () { setState(() { loading = true; error = null; }); controller.reload(); }, icon: const Icon(Icons.refresh), label: const Text('আবার চেষ্টা করুন')),
          ]),
        ),
      ),
    ]),
  );
}
