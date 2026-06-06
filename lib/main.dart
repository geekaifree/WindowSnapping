import 'package:flutter/material.dart';

void main() => runApp(const WindowSnappingApp());
class WindowSnappingApp extends StatelessWidget {
  const WindowSnappingApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(title: '窗口分屏工具', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true, brightness: Brightness.light),
    darkTheme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true, brightness: Brightness.dark),
    home: const SnappingHomePage());
}

class SnapZone {
  final String name, icon;
  final double x, y, w, h;
  SnapZone({required this.name, required this.icon, required this.x, required this.y, required this.w, required this.h});
}

class SnappingHomePage extends StatefulWidget {
  const SnappingHomePage({super.key});
  @override
  State<SnappingHomePage> setState() => _SnappingHomePageState();
}

class _SnappingHomePageState extends State<SnappingHomePage> {
  final _zones = [
    SnapZone(name: '左半屏', icon: '◧', x: 0, y: 0, w: 0.5, h: 1),
    SnapZone(name: '右半屏', icon: '◨', x: 0.5, y: 0, w: 0.5, h: 1),
    SnapZone(name: '左上', icon: '◱', x: 0, y: 0, w: 0.5, h: 0.5),
    SnapZone(name: '右上', icon: '◰', x: 0.5, y: 0, w: 0.5, h: 0.5),
    SnapZone(name: '左下', icon: '◳', x: 0, y: 0.5, w: 0.5, h: 0.5),
    SnapZone(name: '右下', icon: '◲', x: 0.5, y: 0.5, w: 0.5, h: 0.5),
    SnapZone(name: '居中', icon: '⬜', x: 0.15, y: 0.1, w: 0.7, h: 0.8),
    SnapZone(name: '全屏', icon: '⬜', x: 0, y: 0, w: 1, h: 1),
  ];

  SnapZone? _selected;
  List<String> _snappedWindows = [];

  void _snapToZone(SnapZone zone) {
    setState(() {
      _selected = zone;
      _snappedWindows.add('窗口 ${_snappedWindows.length + 1} → ${zone.name}');
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('窗口已吸附到: ${zone.name}'), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🪟 窗口分屏'), centerTitle: true, actions: [
        IconButton(icon: const Icon(Icons.clear_all), onPressed: () => setState(() { _snappedWindows.clear(); _selected = null; }), tooltip: '重置'),
      ]),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
        // 屏幕预览
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          const Text('屏幕区域', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          AspectRatio(aspectRatio: 16 / 9, child: Container(decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)), child: Stack(children: [
            // 网格线
            Positioned(left: 0, right: 0, top: 0.5, child: Container(height: 1, color: Colors.grey.shade200)),
            Positioned(left: 0.5, top: 0, bottom: 0, child: Container(width: 1, color: Colors.grey.shade200)),
            // 选中区域
            if (_selected != null) Positioned(left: _selected!.x * MediaQuery.of(context).size.width * 0.85, top: _selected!.y * 200, width: _selected!.w * MediaQuery.of(context).size.width * 0.85, height: _selected!.h * 200, child: Container(color: Colors.teal.withOpacity(0.3), decoration: BoxDecoration(border: Border.all(color: Colors.teal, width: 2), borderRadius: BorderRadius.circular(4)))),
          ]))),
          const SizedBox(height: 8),
          Text(_selected?.name ?? '拖拽窗口到屏幕边缘自动吸附', style: TextStyle(color: _selected != null ? Colors.teal : Colors.grey, fontWeight: _selected != null ? FontWeight.bold : null)),
        ]))),
        const SizedBox(height: 16),
        // 快捷区域
        const Align(alignment: Alignment.centerLeft, child: Text('快捷吸附区域', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        const SizedBox(height: 8),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.2), itemCount: _zones.length, itemBuilder: (ctx, i) {
          final z = _zones[i];
          final isSelected = _selected?.name == z.name;
          return GestureDetector(onTap: () => _snapToZone(z), child: Container(decoration: BoxDecoration(color: isSelected ? Colors.teal : Colors.grey.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? Colors.teal : Colors.grey.shade300)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(z.icon, style: TextStyle(fontSize: 24, color: isSelected ? Colors.white : Colors.grey.shade700)),
            Text(z.name, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.grey.shade600)),
          ])));
        }),
        const SizedBox(height: 16),
        // 吸附历史
        if (_snappedWindows.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('吸附历史', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._snappedWindows.reversed.take(5).map((w) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, color: Colors.green, size: 16), const SizedBox(width: 8), Text(w, style: const TextStyle(fontSize: 13))]))),
        ]))),
      ])),
    );
  }
}
