import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

double cl(double v, double a, double b) => v < a ? a : (v > b ? b : v);
Color shade(Color c, double f) => Color.lerp(const Color(0xFF000000), c, cl(f, 0, 1))!;

class Store {
  static late SharedPreferences sp;
  static int coins = 500, tokens = 0, skin = 0, weap = -1;
  static Set<int> ownW = {}, ownS = {0};
  static Future<void> load() async {
    sp = await SharedPreferences.getInstance();
    coins = sp.getInt('coins') ?? 500;
    tokens = sp.getInt('tokens') ?? 0;
    skin = sp.getInt('skin') ?? 0;
    weap = sp.getInt('weap') ?? -1;
    ownW = (sp.getStringList('ow') ?? []).map(int.parse).toSet();
    ownS = (sp.getStringList('os') ?? ['0']).map(int.parse).toSet();
  }

  static void save() {
    sp.setInt('coins', coins);
    sp.setInt('tokens', tokens);
    sp.setInt('skin', skin);
    sp.setInt('weap', weap);
    sp.setStringList('ow', ownW.map((e) => '$e').toList());
    sp.setStringList('os', ownS.map((e) => '$e').toList());
  }

  static bool pay(int price) {
    if (coins >= price) {
      coins -= price;
    } else if (tokens >= price) {
      tokens -= price;
    } else {
      return false;
    }
    save();
    return true;
  }
}

class W {
  final String n;
  final double dmg, rate, spr;
  final int mag, price;
  const W(this.n, this.dmg, this.rate, this.spr, this.mag, this.price);
}

const wn = ['نسر', 'صقر', 'ذئب', 'فهد', 'نمر', 'أسد', 'عقرب', 'أفعى', 'برق', 'رعد', 'عاصفة', 'حديد', 'ظل', 'شهاب', 'سيف', 'رمح', 'قنّاص', 'حارس', 'مدمّر', 'ملك'];
final weapons = List.generate(20, (i) {
  final c = i % 4;
  return W(wn[i], [30.0, 12.0, 20.0, 70.0][c] + i * 0.8, [0.3, 0.07, 0.11, 0.75][c],
      [0.01, 0.06, 0.04, 0.002][c], [12, 35, 30, 5][c], 1000 + ((i * 9000 / 19) / 100).round() * 100);
});
const pistol = W('مسدس', 26, 0.3, 0.01, 12, 0);
W wp(int id) => id < 0 ? pistol : weapons[id];

class Sk {
  final String n;
  final Color body, head;
  final int price;
  const Sk(this.n, this.body, this.head, this.price);
}

const skins = [
  Sk('عادي', Color(0xFF4A6FA5), Color(0xFF2B3A55), 0),
  Sk('الصحراء', Color(0xFFC2A35A), Color(0xFF7A5C2E), 10),
  Sk('الغابة', Color(0xFF3F7D3A), Color(0xFF1F3F1D), 30),
  Sk('الليل', Color(0xFF2B2B3A), Color(0xFF111118), 60),
  Sk('الذهب', Color(0xFFD4AF37), Color(0xFF8A6D12), 100),
  Sk('الجليد', Color(0xFF8FD3F4), Color(0xFF3A7CA5), 150),
  Sk('الحمم', Color(0xFFD9381E), Color(0xFF4A0E0E), 220),
  Sk('النينجا', Color(0xFF1A1A1A), Color(0xFFB00020), 300),
  Sk('الملكي', Color(0xFF6A2C91), Color(0xFFE0B84C), 400),
  Sk('الفضاء', Color(0xFFE8E8F0), Color(0xFF3A3A5A), 450),
  Sk('الأسطورة', Color(0xFFFF4FA3), Color(0xFFFFD34D), 500),
];

class MapDef {
  final String n;
  final int size, seed;
  final Color s1, s2, g1, g2;
  final List<Color> wc;
  const MapDef(this.n, this.size, this.seed, this.s1, this.s2, this.g1, this.g2, this.wc);
}

const maps = [
  MapDef('الميناء', 24, 1, Color(0xFF3FA9F5), Color(0xFFC8ECFF), Color(0xFF8E9AA3), Color(0xFF4A545C), [Color(0xFFBDB7A8), Color(0xFF3B6EA5), Color(0xFF9A6B3F)]),
  MapDef('الصحراء', 24, 2, Color(0xFF6CC3F0), Color(0xFFFFE9B8), Color(0xFFE2C27A), Color(0xFF9A7B3C), [Color(0xFFC9A66B), Color(0xFF8C5A2B), Color(0xFF5E7A3A)]),
  MapDef('المصنع', 28, 3, Color(0xFF7D8FA3), Color(0xFFC5CDD6), Color(0xFF6E6E6E), Color(0xFF353535), [Color(0xFF8A8F94), Color(0xFFB5651D), Color(0xFF4F6D7A)]),
  MapDef('الغابة', 26, 4, Color(0xFF4FB3E8), Color(0xFFD6F2E0), Color(0xFF6FA24A), Color(0xFF2F5A22), [Color(0xFF8B7355), Color(0xFF6B4A2B), Color(0xFF2E7D32)]),
  MapDef('الجزيرة', 56, 9, Color(0xFF3FA9F5), Color(0xFFFFE0B0), Color(0xFF9DBE62), Color(0xFF3B5A28), [Color(0xFFBDB7A8), Color(0xFF9A6B3F), Color(0xFF2E8B3A)]),
];

List<List<int>> genMap(MapDef m) {
  final r = Random(m.seed), n = m.size;
  final g = List.generate(n, (y) => List.generate(n, (x) => (x == 0 || y == 0 || x == n - 1 || y == n - 1) ? 1 : 0));
  for (int i = 0; i < n * n ~/ 26; i++) {
    final w = 1 + r.nextInt(3), h = 1 + r.nextInt(3), x = 2 + r.nextInt(n - 5), y = 2 + r.nextInt(n - 5);
    final t = r.nextInt(10) < 5 ? 1 : (r.nextInt(2) == 0 ? 2 : 3);
    for (int yy = y; yy < y + h && yy < n - 1; yy++) {
      for (int xx = x; xx < x + w && xx < n - 1; xx++) {
        g[yy][xx] = t;
      }
    }
  }
  for (int y = 1; y < 7; y++) {
    for (int x = 1; x < 7; x++) {
      g[y][x] = 0;
      g[n - 1 - y][n - 1 - x] = 0;
    }
  }
  return g;
}

class P {
  double x, y, hp = 100, cool, rt = 0, hit = 0, dying = 0, ph = 0, wx = 0, wy = 0;
  int team, skin, kills = 0;
  bool mv = false, los = false;
  P? tgt;
  P(this.x, this.y, this.team, this.skin, this.cool);
  bool get alive => hp > 0;
}

class Item {
  double x, y;
  int id;
  bool taken = false;
  Item(this.x, this.y, this.id);
}

class Game {
  final int mode;
  final MapDef md;
  late final List<List<int>> map;
  late final int n;
  final rnd = Random();
  late P me;
  List<P> ps = [];
  List<Item> items = [];
  double a = 0.785, mx = 0, my = 0, t = 0, fz = 1.2;
  bool fire = false, third = false, scope = false, done = false, win = false;
  int slot = 1, round = 1, w0 = 0, w1 = 0, earned = 0, reward = 0, rType = 1, rSide = 0;
  List<int> wid = [-1, -1], ammo = [12, 12], res = [36, 36];
  double reloadT = 0, fireT = 0, kick = 0, flash = 0, dmgFlash = 0, hitM = 0, banner = 0, zoneR = 0, resT = 0, rEnd = 0, rU = 0;
  String msg = '';

  Game(this.mode, this.md) {
    map = genMap(md);
    n = md.size;
    wid[1] = Store.weap;
    final w = wp(wid[1]);
    ammo = [pistol.mag, w.mag];
    res = [36, w.mag * 3];
    slot = wid[1] >= 0 ? 1 : 0;
    startRound();
  }

  W get cw => wp(wid[slot]);

  Offset rndFree(double x0, double x1, double y0, double y1, [double minD = 0]) {
    for (int i = 0; i < 300; i++) {
      final x = x0 + rnd.nextDouble() * (x1 - x0), y = y0 + rnd.nextDouble() * (y1 - y0);
      if (free(x, y) && (me.x - x) * (me.x - x) + (me.y - y) * (me.y - y) >= minD * minD) return Offset(x, y);
    }
    return const Offset(3.5, 3.5);
  }

  void startRound() {
    me = P(2.5, 2.5, 0, Store.skin, 0);
    ps = [me];
    items = [];
    if (mode == 0) {
      for (int i = 0; i < 49; i++) {
        final o = rndFree(1.5, n - 1.5, 1.5, n - 1.5, 10);
        ps.add(P(o.dx, o.dy, i + 1, rnd.nextInt(skins.length), 2 + rnd.nextDouble() * 3));
      }
      for (int i = 0; i < 70; i++) {
        final o = rndFree(1.5, n - 1.5, 1.5, n - 1.5);
        items.add(Item(o.dx, o.dy, (pow(rnd.nextDouble(), 1.6) * 20).floor()));
      }
      t = 0;
    } else {
      for (int i = 0; i < 3; i++) {
        final o = rndFree(1.5, 8, 1.5, 8);
        ps.add(P(o.dx, o.dy, 0, rnd.nextInt(skins.length), 1.5 + rnd.nextDouble()));
      }
      for (int i = 0; i < 4; i++) {
        final o = rndFree(n - 9.0, n - 1.5, n - 9.0, n - 1.5);
        ps.add(P(o.dx, o.dy, 1, rnd.nextInt(skins.length), 1.5 + rnd.nextDouble()));
      }
      for (int i = 0; i < 8; i++) {
        final o = rndFree(1.5, n - 1.5, 1.5, n - 1.5);
        items.add(Item(o.dx, o.dy, (pow(rnd.nextDouble(), 1.6) * 20).floor()));
      }
    }
    a = 0.785;
    reloadT = 0;
    rEnd = 0;
    banner = 2;
  }

  bool free(double x, double y) {
    for (final dx in [-0.22, 0.22]) {
      for (final dy in [-0.22, 0.22]) {
        final cx = (x + dx).floor(), cy = (y + dy).floor();
        if (cx < 0 || cy < 0 || cx >= n || cy >= n) return false;
        if (map[cy][cx] != 0) return false;
      }
    }
    return true;
  }

  double castRay(double ox, double oy, double ang) {
    final dx = cos(ang), dy = sin(ang);
    int mxi = ox.floor(), myi = oy.floor();
    final ddx = dx == 0 ? 1e30 : (1 / dx).abs();
    final ddy = dy == 0 ? 1e30 : (1 / dy).abs();
    int sx, sy;
    double sdx, sdy;
    if (dx < 0) {
      sx = -1;
      sdx = (ox - mxi) * ddx;
    } else {
      sx = 1;
      sdx = (mxi + 1 - ox) * ddx;
    }
    if (dy < 0) {
      sy = -1;
      sdy = (oy - myi) * ddy;
    } else {
      sy = 1;
      sdy = (myi + 1 - oy) * ddy;
    }
    double d = 0;
    for (int i = 0; i < 120; i++) {
      if (sdx < sdy) {
        d = sdx;
        sdx += ddx;
        mxi += sx;
        rSide = 0;
      } else {
        d = sdy;
        sdy += ddy;
        myi += sy;
        rSide = 1;
      }
      if (mxi < 0 || myi < 0 || mxi >= n || myi >= n) {
        rType = 1;
        return d;
      }
      final c = map[myi][mxi];
      if (c != 0) {
        rType = c;
        final hx = ox + dx * d, hy = oy + dy * d;
        rU = rSide == 0 ? hy - hy.floor() : hx - hx.floor();
        return d;
      }
    }
    return 60;
  }

  Offset cam() {
    if (!third) return Offset(me.x, me.y);
    for (final k in [2.0, 1.5, 1.0, 0.5]) {
      final x = me.x - cos(a) * k, y = me.y - sin(a) * k;
      if (free(x, y)) return Offset(x, y);
    }
    return Offset(me.x, me.y);
  }

  Item? get near {
    for (final i in items) {
      if (!i.taken && (i.x - me.x).abs() < 1.3 && (i.y - me.y).abs() < 1.3) return i;
    }
    return null;
  }

  void pickup() {
    final i = near;
    if (i == null) return;
    i.taken = true;
    wid[1] = i.id;
    ammo[1] = wp(i.id).mag;
    res[1] = wp(i.id).mag * 3;
    slot = 1;
    reloadT = 0;
    HapticFeedback.selectionClick();
  }

  void reload() {
    if (reloadT > 0 || ammo[slot] >= cw.mag || res[slot] <= 0) return;
    reloadT = 1.6;
  }

  void swap() {
    slot = 1 - slot;
    reloadT = 0;
    fireT = 0.3;
  }

  void dmg(P tg, double d, P src) {
    if (!tg.alive) return;
    tg.hp -= d;
    tg.hit = 0.15;
    if (tg == me) {
      dmgFlash = 0.4;
      HapticFeedback.mediumImpact();
    }
    if (tg.hp <= 0) {
      tg.hp = 0;
      tg.dying = 0.001;
      src.kills++;
      if (src == me) {
        Store.tokens += 500;
        earned += 500;
        Store.save();
      }
    }
  }

  void shoot() {
    if (reloadT > 0 || fireT > 0 || !me.alive) return;
    if (ammo[slot] <= 0) {
      reload();
      return;
    }
    final w = cw;
    ammo[slot]--;
    fireT = w.rate;
    kick = 1;
    flash = 0.06;
    HapticFeedback.lightImpact();
    final ang = a + (rnd.nextDouble() - 0.5) * w.spr * (scope ? 0.2 : 1);
    final wd = castRay(me.x, me.y, ang);
    P? best;
    double bd = 99;
    for (final b in ps) {
      if (b == me || !b.alive || b.team == me.team) continue;
      final dx = b.x - me.x, dy = b.y - me.y;
      final dist = sqrt(dx * dx + dy * dy);
      var rel = atan2(dy, dx) - ang;
      while (rel > pi) {
        rel -= 2 * pi;
      }
      while (rel < -pi) {
        rel += 2 * pi;
      }
      if (rel.abs() > pi / 2) continue;
      if ((dist * sin(rel)).abs() < 0.3 && dist < wd && dist < bd) {
        bd = dist;
        best = b;
      }
    }
    if (best != null) {
      hitM = 0.2;
      dmg(best, w.dmg, me);
    }
    if (ammo[slot] <= 0) reload();
  }

  void step(P b, double tx, double ty, double sp, double dt) {
    final ang = atan2(ty - b.y, tx - b.x);
    final nx = b.x + cos(ang) * sp * dt, ny = b.y + sin(ang) * sp * dt;
    bool m = false;
    if (free(nx, b.y)) {
      b.x = nx;
      m = true;
    }
    if (free(b.x, ny)) {
      b.y = ny;
      m = true;
    }
    b.mv = m;
    if (m) b.ph += dt * 9;
    if (!m) b.wx = 0;
  }

  void ai(P b, double dt) {
    b.hit -= dt;
    b.rt -= dt;
    if (b.rt <= 0) {
      b.rt = 0.5 + rnd.nextDouble() * 0.3;
      P? best;
      double bd = 18;
      for (final e in ps) {
        if (e == b || !e.alive || e.team == b.team) continue;
        final d = sqrt((e.x - b.x) * (e.x - b.x) + (e.y - b.y) * (e.y - b.y));
        if (d < bd) {
          bd = d;
          best = e;
        }
      }
      b.tgt = best;
      b.los = best != null && castRay(b.x, b.y, atan2(best.y - b.y, best.x - b.x)) > bd;
    }
    final e = b.tgt;
    double tx, ty;
    bool go = true;
    double d = 99;
    if (e != null && e.alive) {
      tx = e.x;
      ty = e.y;
      d = sqrt((e.x - b.x) * (e.x - b.x) + (e.y - b.y) * (e.y - b.y));
      if (d < 3 && b.los) go = false;
    } else {
      if (b.wx == 0 || (b.wx - b.x).abs() + (b.wy - b.y).abs() < 1) {
        final o = rndFree(max(1.5, b.x - 8), min(n - 1.5, b.x + 8), max(1.5, b.y - 8), min(n - 1.5, b.y + 8));
        b.wx = o.dx;
        b.wy = o.dy;
      }
      tx = b.wx;
      ty = b.wy;
    }
    if (mode == 0 && (b.x - n / 2).abs() + (b.y - n / 2).abs() > zoneR * 1.3) {
      tx = n / 2;
      ty = n / 2;
      go = true;
    }
    if (go) {
      step(b, tx, ty, 1.7, dt);
    } else {
      b.mv = false;
    }
    if (e != null && e.alive && b.los && d < 16) {
      b.cool -= dt;
      if (b.cool <= 0) {
        b.cool = 0.9 + rnd.nextDouble() * 0.7;
        if (rnd.nextDouble() < 0.6 - d * 0.03) dmg(e, 7 + rnd.nextDouble() * 6, b);
      }
    }
  }

  void finish(bool w) {
    done = true;
    win = w;
    reward = w ? 3000 : 1500;
    Store.coins += reward;
    Store.save();
  }

  void update(double dt) {
    if (done) {
      resT += dt;
      return;
    }
    t += dt;
    fz += ((scope ? 0.5 : 1.2) - fz) * cl(dt * 10, 0, 1);
    fireT = max(0, fireT - dt);
    kick = max(0, kick - dt * 6);
    flash -= dt;
    dmgFlash -= dt;
    hitM -= dt;
    banner -= dt;
    if (reloadT > 0) {
      reloadT -= dt;
      if (reloadT <= 0) {
        final take = min(cw.mag - ammo[slot], res[slot]);
        ammo[slot] += take;
        res[slot] -= take;
      }
    }
    if (me.alive) {
      double f = -my, s = mx;
      final len = sqrt(f * f + s * s);
      if (len > 1) {
        f /= len;
        s /= len;
      }
      final sp = scope ? 1.4 : 3.0;
      final vx = (cos(a) * f - sin(a) * s) * sp * dt, vy = (sin(a) * f + cos(a) * s) * sp * dt;
      if (free(me.x + vx, me.y)) me.x += vx;
      if (free(me.x, me.y + vy)) me.y += vy;
      me.mv = len > 0.1;
      if (me.mv) me.ph += dt * 8;
      me.hit -= dt;
      if (fire) shoot();
    } else {
      me.dying += dt;
    }
    for (final b in ps) {
      if (b == me) continue;
      if (b.alive) {
        ai(b, dt);
      } else if (b.dying > 0) {
        b.dying += dt;
      }
    }
    if (mode == 0) {
      zoneR = max(6, n * 0.72 - t * (n * 0.72 - 6) / 240);
      for (final p in ps) {
        if (p.alive && (p.x - n / 2).abs() + (p.y - n / 2).abs() > zoneR * 1.3) {
          p.hp -= 3 * dt;
          if (p == me) dmgFlash = 0.2;
        }
      }
      if (!me.alive) {
        finish(false);
      } else if (ps.where((p) => p.alive).length == 1) {
        finish(true);
      }
    } else {
      if (rEnd == 0) {
        final a0 = ps.where((p) => p.team == 0 && p.alive).length, a1 = ps.where((p) => p.team == 1 && p.alive).length;
        if (a1 == 0) {
          w0++;
          rEnd = 2.5;
          msg = 'فزتم بالجولة';
        } else if (a0 == 0) {
          w1++;
          rEnd = 2.5;
          msg = 'خسرتم الجولة';
        }
      } else {
        rEnd -= dt;
        if (rEnd <= 0) {
          rEnd = 0;
          if (w0 == 2 || w1 == 2) {
            finish(w0 == 2);
          } else {
            round++;
            startRound();
          }
        }
      }
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.load();
  SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorSchemeSeed: const Color(0xFF1FA37A)),
    builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const Menu(),
  ));
}

class Menu extends StatefulWidget {
  const Menu({super.key});
  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  void play(int mode, int map) => Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(mode, map))).then((_) => setState(() {}));

  void pickMap() => showDialog(
      context: context,
      builder: (c) => SimpleDialog(title: const Text('اختر الخريطة'), children: [
            for (int i = 0; i < 4; i++)
              SimpleDialogOption(
                  onPressed: () {
                    Navigator.pop(c);
                    play(1, i);
                  },
                  child: Text(maps[i].n, style: const TextStyle(fontSize: 18))),
          ]));

  Widget card(IconData ic, String t, String sub, VoidCallback f) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: f,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1B6B4D), Color(0xFF0B3123)]),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(ic, size: 52),
                const SizedBox(height: 8),
                Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(sub, style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ]),
            ),
          ),
        ),
      );

  Widget chip(IconData ic, int v, Color c) => Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [Icon(ic, color: c, size: 20), const SizedBox(width: 6), Text('$v', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B3D2E), Color(0xFF07160F)])),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(children: [
                const Text('STRIKE ZONE', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const Spacer(),
                chip(Icons.monetization_on, Store.coins, Colors.amber),
                chip(Icons.stars, Store.tokens, Colors.cyanAccent),
              ]),
              const SizedBox(height: 10),
              Expanded(
                child: Row(children: [
                  card(Icons.public, 'باتل رويال', '50 لاعب • الجزيرة', () => play(0, 4)),
                  card(Icons.groups, 'كلاش سكواد', '4 ضد 4 • 4 خرائط', pickMap),
                  card(Icons.checkroom, 'SKINS', 'مظاهر اللاعب', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Shop(true))).then((_) => setState(() {}))),
                  card(Icons.gps_fixed, 'الأسلحة', '20 سلاح', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Shop(false))).then((_) => setState(() {}))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class Shop extends StatefulWidget {
  final bool sk;
  const Shop(this.sk, {super.key});
  @override
  State<Shop> createState() => _ShopState();
}

class _ShopState extends State<Shop> {
  void no() => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رصيدك لا يكفي')));

  @override
  Widget build(BuildContext context) {
    final sk = widget.sk;
    final cnt = sk ? skins.length : weapons.length;
    return Scaffold(
      appBar: AppBar(title: Text(sk ? 'SKINS' : 'الأسلحة'), actions: [
        Padding(padding: const EdgeInsets.all(12), child: Text('${Store.coins} 🪙   ${Store.tokens} ★', style: const TextStyle(fontSize: 16))),
      ]),
      body: ListView.builder(
        itemCount: cnt,
        itemBuilder: (c, i) {
          late bool owned, eq;
          late int price;
          late String title, sub;
          late Widget lead;
          if (sk) {
            owned = Store.ownS.contains(i);
            eq = Store.skin == i;
            price = skins[i].price;
            title = skins[i].n;
            sub = price == 0 ? 'مجاني' : '$price';
            lead = CircleAvatar(backgroundColor: skins[i].body, child: Icon(Icons.person, color: skins[i].head));
          } else {
            final w = weapons[i];
            owned = Store.ownW.contains(i);
            eq = Store.weap == i;
            price = w.price;
            title = w.n;
            sub = 'ضرر ${w.dmg.round()}  •  سرعة ${(1 / w.rate).toStringAsFixed(1)}  •  ذخيرة ${w.mag}  •  $price';
            lead = const CircleAvatar(child: Icon(Icons.gps_fixed));
          }
          return ListTile(
            leading: lead,
            title: Text(title, style: const TextStyle(fontSize: 18)),
            subtitle: Text(sub),
            trailing: FilledButton(
              onPressed: () {
                if (!owned) {
                  if (!Store.pay(price)) {
                    no();
                    return;
                  }
                  (sk ? Store.ownS : Store.ownW).add(i);
                }
                if (sk) {
                  Store.skin = i;
                } else {
                  Store.weap = eq ? -1 : i;
                }
                Store.save();
                setState(() {});
              },
              child: Text(!owned ? 'شراء' : (eq ? (sk ? 'مُجهّز' : 'إلغاء') : 'تجهيز')),
            ),
          );
        },
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int mode, mapIdx;
  const GameScreen(this.mode, this.mapIdx, {super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final Game g = Game(widget.mode, maps[widget.mode == 0 ? 4 : widget.mapIdx]);
  final tick = ValueNotifier<int>(0);
  late final Ticker ticker;
  Duration last = Duration.zero;
  Size sz = const Size(800, 400);
  int? joyId, lookId, fireId;
  bool jActive = false;
  Offset jo = Offset.zero, jp = Offset.zero;

  @override
  void initState() {
    super.initState();
    ticker = createTicker((d) {
      final dt = ((d - last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
      last = d;
      g.update(dt);
      tick.value++;
    })
      ..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  Offset get fireC => Offset(sz.width - 110, sz.height - 100);
  Offset get reloadC => Offset(sz.width - 215, sz.height - 60);
  Offset get swapC => Offset(sz.width - 60, sz.height - 215);
  Offset get scopeC => Offset(sz.width - 205, sz.height - 150);
  Offset get pickC => Offset(sz.width - 150, sz.height - 200);
  Offset get camC => Offset(sz.width - 40, 60);

  void setJoy(Offset p) {
    jp = p;
    var v = p - jo;
    if (v.distance > 60) v = v * (60 / v.distance);
    g.mx = v.dx / 60;
    g.my = v.dy / 60;
  }

  bool hit(Offset p, Offset c, double r) => (p - c).distance < r;

  void down(PointerDownEvent e) {
    if (g.done && g.resT > 1) {
      Navigator.pop(context);
      return;
    }
    final p = e.localPosition;
    if (hit(p, fireC, 62)) {
      fireId = e.pointer;
      g.fire = true;
    } else if (hit(p, reloadC, 38)) {
      g.reload();
    } else if (hit(p, swapC, 38)) {
      g.swap();
    } else if (hit(p, scopeC, 38)) {
      g.scope = !g.scope;
    } else if (hit(p, camC, 34)) {
      g.third = !g.third;
    } else if (g.near != null && hit(p, pickC, 40)) {
      g.pickup();
    } else if (p.dx < sz.width * 0.4 && joyId == null) {
      joyId = e.pointer;
      jActive = true;
      jo = p;
      setJoy(p);
    } else if (lookId == null) {
      lookId = e.pointer;
    }
  }

  void move(PointerMoveEvent e) {
    if (e.pointer == joyId) {
      setJoy(e.localPosition);
    } else if (e.pointer == lookId) {
      g.a += e.delta.dx * (g.scope ? 0.002 : 0.006);
    }
  }

  void up(PointerEvent e) {
    if (e.pointer == joyId) {
      joyId = null;
      jActive = false;
      g.mx = 0;
      g.my = 0;
    } else if (e.pointer == lookId) {
      lookId = null;
    } else if (e.pointer == fireId) {
      fireId = null;
      g.fire = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(builder: (c, box) {
        sz = Size(box.maxWidth, box.maxHeight);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: down,
          onPointerMove: move,
          onPointerUp: up,
          onPointerCancel: up,
          child: CustomPaint(size: sz, painter: GamePainter(this, tick)),
        );
      }),
    );
  }
}

class Spr {
  final double d;
  final P? p;
  final Item? it;
  Spr(this.d, this.p, this.it);
}

class GamePainter extends CustomPainter {
  final _GameScreenState st;
  GamePainter(this.st, Listenable l) : super(repaint: l);
  Game get g => st.g;

  void txt(Canvas c, String s, Offset o, {double size = 16, Color color = Colors.white, int align = 0}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.bold, shadows: const [Shadow(blurRadius: 3, color: Colors.black)])),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(c, Offset(align == 1 ? o.dx - tp.width / 2 : (align == 2 ? o.dx - tp.width : o.dx), o.dy));
  }

  void ic(Canvas c, IconData d, Offset o, double s, [Color col = Colors.white]) {
    final tp = TextPainter(
      text: TextSpan(text: String.fromCharCode(d.codePoint), style: TextStyle(fontSize: s, fontFamily: d.fontFamily, package: d.fontPackage, color: col)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  }

  void btn(Canvas c, Paint p, Offset o, double r, IconData i, bool on) {
    p.color = Color.fromRGBO(255, 255, 255, on ? 0.38 : 0.18);
    c.drawCircle(o, r, p);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 2;
    p.color = Colors.white70;
    c.drawCircle(o, r, p);
    p.style = PaintingStyle.fill;
    ic(c, i, o, r * 0.95);
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, md = g.md, p = Paint();
    p.shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [md.s1, md.s2]).createShader(Rect.fromLTWH(0, 0, w, h / 2));
    c.drawRect(Rect.fromLTWH(0, 0, w, h / 2), p);
    p.shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [md.g1, md.g2]).createShader(Rect.fromLTWH(0, h / 2, w, h / 2));
    c.drawRect(Rect.fromLTWH(0, h / 2, w, h / 2), p);
    p.shader = null;
    p.color = const Color(0xFFFFF0B0);
    c.drawCircle(Offset(w * 0.8, h * 0.14), 26, p);
    p.color = const Color(0xB3FFFFFF);
    for (int k = 0; k < 5; k++) {
      final span = w + 200;
      final cx = (((k * 260.0 - g.a * 240) % span) + span) % span - 100;
      c.drawOval(Rect.fromCenter(center: Offset(cx, 40.0 + k * 22), width: 110, height: 26), p);
    }

    final cam = g.cam(), camx = cam.dx, camy = cam.dy;
    const step = 3.0;
    final cols = (w / step).ceil();
    final z = List<double>.filled(cols, 99);
    final tf = tan(g.fz / 2);
    for (int i = 0; i < cols; i++) {
      final ra = g.a + atan((i / cols - 0.5) * 2 * tf);
      final d = g.castRay(camx, camy, ra);
      final perp = max(0.05, d * cos(ra - g.a));
      z[i] = perp;
      final wh = min(h * 3, h / perp * 0.95);
      double f = cl(1 - perp / 26, 0.3, 1) * (g.rSide == 1 ? 0.8 : 1.0);
      if (((g.rU * 4) % 1) < 0.05) f *= 0.8;
      p.color = shade(md.wc[(g.rType - 1).clamp(0, 2)], f);
      c.drawRect(Rect.fromLTWH(i * step, h / 2 - wh / 2, step + 1, wh), p);
    }

    final sp = <Spr>[];
    for (final q in g.ps) {
      if (q == g.me && !g.third) continue;
      if (!q.alive && (q.dying == 0 || q.dying > 0.9)) continue;
      sp.add(Spr((q.x - camx) * (q.x - camx) + (q.y - camy) * (q.y - camy), q, null));
    }
    for (final it in g.items) {
      if (!it.taken) sp.add(Spr((it.x - camx) * (it.x - camx) + (it.y - camy) * (it.y - camy), null, it));
    }
    sp.sort((a, b) => b.d.compareTo(a.d));
    for (final e in sp) {
      final x = e.p?.x ?? e.it!.x, y = e.p?.y ?? e.it!.y;
      final dx = x - camx, dy = y - camy;
      final dist = sqrt(dx * dx + dy * dy);
      var rel = atan2(dy, dx) - g.a;
      while (rel > pi) {
        rel -= 2 * pi;
      }
      while (rel < -pi) {
        rel += 2 * pi;
      }
      if (rel.abs() > pi / 2 - 0.05) continue;
      final perp = dist * cos(rel);
      if (perp < 0.25) continue;
      final sx = w / 2 + tan(rel) / tf * w / 2;
      final wh = h / perp * 0.95, bottom = h / 2 + wh / 2;
      final f = cl(1 - perp / 26, 0.35, 1);
      if (e.it != null) {
        final ci = (sx / step).floor().clamp(0, cols - 1);
        if (z[ci] < perp) continue;
        p.color = const Color(0x55FFD34D);
        c.drawCircle(Offset(sx, bottom - wh * 0.1), wh * 0.14, p);
        p.color = const Color(0xFF2A2A2E);
        c.drawRect(Rect.fromCenter(center: Offset(sx, bottom - wh * 0.08), width: wh * 0.2, height: wh * 0.05), p);
        continue;
      }
      final q = e.p!;
      final sk = skins[q.skin];
      final kf = q.dying > 0 ? 1 - cl(q.dying / 0.8, 0, 1) * 0.75 : 1.0;
      final sh = wh * 0.85 * kf, sw = wh * 0.85 * 0.5 * (1 + (1 - kf) * 0.8), top = bottom - sh;
      final fl = q.hit > 0;
      Color cc(Color x) => fl ? Colors.white : shade(x, f);
      final c0 = max(0, ((sx - sw / 2) / step).floor()), c1 = min(cols - 1, ((sx + sw / 2) / step).ceil());
      final sn = sin(q.ph), mv = q.mv ? 1.0 : 0.0;
      final ci0 = (sx / step).floor().clamp(0, cols - 1);
      if (z[ci0] >= perp) {
        p.color = const Color(0x44000000);
        c.drawOval(Rect.fromCenter(center: Offset(sx, bottom), width: sw * 1.2, height: wh * 0.05), p);
      }
      for (int i = c0; i <= c1; i++) {
        if (z[i] < perp) continue;
        final u = (i * step - (sx - sw / 2)) / sw;
        if (u < 0 || u > 1) continue;
        final xx = i * step;
        if (u > 0.3 && u < 0.7) {
          p.color = cc(const Color(0xFFE0B38A));
          c.drawRect(Rect.fromLTWH(xx, top + sh * 0.02, step + 1, sh * 0.17), p);
          p.color = cc(sk.head);
          c.drawRect(Rect.fromLTWH(xx, top, step + 1, sh * 0.08), p);
        }
        if (u > 0.12 && u < 0.88) {
          p.color = cc(sk.body);
          c.drawRect(Rect.fromLTWH(xx, top + sh * 0.2, step + 1, sh * 0.4), p);
        }
        if (u <= 0.12 || u >= 0.88) {
          final sw2 = sn * 0.06 * mv * (u < 0.5 ? 1 : -1);
          p.color = cc(shade(sk.body, 0.8));
          c.drawRect(Rect.fromLTWH(xx, top + sh * (0.22 + sw2), step + 1, sh * 0.34), p);
        }
        final lu = u > 0.2 && u < 0.46, ru = u > 0.54 && u < 0.8;
        if (lu || ru) {
          final lift = (lu ? max(0.0, sn) : max(0.0, -sn)) * 0.1 * mv;
          p.color = cc(const Color(0xFF333344));
          c.drawRect(Rect.fromLTWH(xx, top + sh * 0.6, step + 1, sh * (0.4 - lift)), p);
        }
        if (u > 0.6 && u < 0.95 && q.alive) {
          p.color = cc(const Color(0xFF222222));
          c.drawRect(Rect.fromLTWH(xx, top + sh * 0.38, step + 1, sh * 0.07), p);
        }
      }
      if (q.alive && q != g.me && q.team != g.me.team && sx > 0 && sx < w && z[ci0] >= perp) {
        p.color = Colors.black54;
        c.drawRect(Rect.fromLTWH(sx - sw / 2, top - 10, sw, 5), p);
        p.color = Colors.redAccent;
        c.drawRect(Rect.fromLTWH(sx - sw / 2, top - 10, sw * cl(q.hp / 100, 0, 1), 5), p);
      }
    }

    final me = g.me;
    if (!g.third && !g.scope && me.alive) {
      final k = g.kick * 14, bob = sin(me.ph) * (me.mv ? 5 : 0), cw = g.cw;
      final big = g.slot == 1 && g.wid[1] >= 0;
      final gx = w * 0.56, gw = big ? w * 0.12 : w * 0.08;
      final top = h * (big ? 0.72 : 0.78) + k + bob;
      final path = Path()
        ..moveTo(gx, h)
        ..lineTo(gx + gw * 0.25, top)
        ..lineTo(gx + gw * 0.75, top)
        ..lineTo(gx + gw * 1.3, h)
        ..close();
      p.color = big ? Color.lerp(const Color(0xFF2A2A2E), const Color(0xFFB8902F), g.wid[1] / 19)! : const Color(0xFF2A2A2E);
      c.drawPath(path, p);
      p.color = const Color(0xFF45454C);
      c.drawRect(Rect.fromLTWH(gx + gw * 0.38, top - h * (big ? 0.14 : 0.1), gw * 0.24, h * (big ? 0.16 : 0.12)), p);
      if (g.flash > 0 && cw.mag > 0) {
        p.color = const Color(0xFFFFD34D);
        c.drawCircle(Offset(gx + gw * 0.5, top - h * (big ? 0.15 : 0.11)), 18, p);
      }
    }

    final m = Offset(w / 2, h / 2);
    p.color = Colors.white;
    p.strokeWidth = 2;
    for (final o in const [Offset(-12, 0), Offset(12, 0), Offset(0, -12), Offset(0, 12)]) {
      c.drawLine(m + o, m + o * 0.35, p);
    }
    if (g.hitM > 0) {
      p.color = Colors.redAccent;
      for (final o in const [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)]) {
        c.drawLine(m + o * 8, m + o * 14, p);
      }
    }
    if (g.scope) {
      final path = Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, w, h)), Path()..addOval(Rect.fromCircle(center: m, radius: h * 0.42)));
      p.color = Colors.black;
      c.drawPath(path, p);
      p.color = Colors.black87;
      c.drawLine(Offset(m.dx - h * 0.42, m.dy), Offset(m.dx + h * 0.42, m.dy), p);
      c.drawLine(Offset(m.dx, m.dy - h * 0.42), Offset(m.dx, m.dy + h * 0.42), p);
    }
    if (g.dmgFlash > 0) {
      p.color = Color.fromRGBO(200, 0, 0, cl(g.dmgFlash / 0.4, 0, 1) * 0.4);
      c.drawRect(Rect.fromLTWH(0, 0, w, h), p);
    }

    // HUD
    p.color = Colors.black54;
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 14, 180, 18), const Radius.circular(9)), p);
    p.color = me.hp > 35 ? const Color(0xFF3DDC84) : Colors.redAccent;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(14, 14, 180 * cl(me.hp / 100, 0, 1), 18), const Radius.circular(9)), p);
    ic(c, Icons.favorite, const Offset(28, 23), 14);
    final alive = g.ps.where((q) => q.alive).length;
    if (g.mode == 0) {
      txt(c, 'متبقي: $alive', Offset(w / 2, 12), size: 18, align: 1);
      final out = (me.x - g.n / 2).abs() + (me.y - g.n / 2).abs() > g.zoneR * 1.3;
      if (out) txt(c, 'خارج المنطقة الآمنة!', Offset(w / 2, 40), size: 16, color: Colors.redAccent, align: 1);
    } else {
      txt(c, 'الجولة ${g.round}   ${g.w0} - ${g.w1}', Offset(w / 2, 12), size: 18, align: 1);
    }
    txt(c, '${g.me.kills}  قتلى   +${g.earned} ★', Offset(w - 80, 12), size: 15, align: 2);
    ic(c, g.third ? Icons.videocam : Icons.videocam_outlined, st.camC, 28);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 2;
    p.color = Colors.white70;
    c.drawCircle(st.camC, 26, p);
    p.style = PaintingStyle.fill;
    final rl = g.reloadT > 0;
    txt(c, g.cw.n, Offset(w - 280, h - 195), size: 14, align: 2);
    txt(c, rl ? '...' : '${g.ammo[g.slot]} / ${g.res[g.slot]}', Offset(w - 280, h - 172), size: 22, align: 2);
    if (g.banner > 0 && !g.done) txt(c, g.mode == 0 ? 'باتل رويال' : 'الجولة ${g.round}', Offset(w / 2, h * 0.22), size: 32, align: 1);
    if (g.rEnd > 0) txt(c, g.msg, Offset(w / 2, h * 0.22), size: 30, align: 1);

    btn(c, p, st.fireC, 56, Icons.local_fire_department, g.fire);
    btn(c, p, st.reloadC, 30, Icons.autorenew, rl);
    btn(c, p, st.swapC, 30, Icons.swap_horiz, false);
    btn(c, p, st.scopeC, 30, Icons.filter_center_focus, g.scope);
    if (g.near != null) btn(c, p, st.pickC, 34, Icons.pan_tool, true);
    final jc = st.jActive ? st.jo : Offset(110, h - 100);
    p.color = const Color(0x22FFFFFF);
    c.drawCircle(jc, 60, p);
    p.color = const Color(0x66FFFFFF);
    var kn = st.jActive ? st.jp - st.jo : Offset.zero;
    if (kn.distance > 60) kn = kn * (60 / kn.distance);
    c.drawCircle(jc + kn, 26, p);

    if (g.done) {
      p.color = const Color(0xBB000000);
      c.drawRect(Rect.fromLTWH(0, 0, w, h), p);
      txt(c, g.win ? 'فوز! 🏆' : 'خسارة', Offset(w / 2, h * 0.2), size: 40, align: 1);
      txt(c, '+${g.reward} عملة   +${g.earned} ★   قتلى: ${g.me.kills}', Offset(w / 2, h * 0.42), size: 22, align: 1);
      if (g.resT > 1) txt(c, 'المس الشاشة للعودة', Offset(w / 2, h * 0.6), size: 18, align: 1);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter old) => true;
}
