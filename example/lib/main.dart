import 'package:flutter/material.dart';
import 'package:luma_glass/luma_glass.dart';

void main() => runApp(const PlaygroundApp());

class PlaygroundApp extends StatelessWidget {
  const PlaygroundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LumaGlass Playground',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LumaGlassPalette.midnight.accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const PlaygroundPage(),
    );
  }
}

class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key});

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  LumaGlassBackdropMode mode = LumaGlassBackdropMode.aurora;
  LumaGlassTexture texture = LumaGlassTexture.rain;
  LumaGlassPalette palette = LumaGlassPalette.midnight;
  double clarity = 55;
  double radius = 28;
  double phase = 0.18;

  @override
  Widget build(BuildContext context) {
    return LumaGlassBackdrop(
      mode: mode,
      texture: texture,
      palette: palette,
      onPhaseChanged: (value) => phase = value,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 18),
              Text(
                'LumaGlass',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.4,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'A small rendering playground — not a complete app UI kit.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
              ),
              const SizedBox(height: 28),
              LumaGlassSurface(
                clarity: clarity.round(),
                radius: radius,
                accent: palette.accent,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.accent.withAlpha(42),
                          ),
                          child: Icon(Icons.auto_awesome, color: palette.accent),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Glass surface',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Backdrop blur + quiet center + narrow optical rims',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'The glass stays readable because most of the refractive cue lives in a sub-2.5 px edge region instead of washing light across the whole card.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.bolt_rounded),
                            label: const Text('Action'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        LumaGlassRoundButton(
                          icon: Icons.tune_rounded,
                          onPressed: () {},
                          clarity: clarity.round(),
                          accent: palette.accent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LumaGlassSurface(
                clarity: 72,
                radius: 24,
                accent: palette.accent,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Playground',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<LumaGlassBackdropMode>(
                      value: mode,
                      decoration: const InputDecoration(labelText: 'Backdrop'),
                      items: LumaGlassBackdropMode.values
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => mode = value);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<LumaGlassTexture>(
                      value: texture,
                      decoration: const InputDecoration(labelText: 'Texture'),
                      items: LumaGlassTexture.values
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => texture = value);
                      },
                    ),
                    const SizedBox(height: 18),
                    Text('Clarity ${clarity.round()}'),
                    Slider(
                      value: clarity,
                      min: 0,
                      max: 100,
                      onChanged: (value) => setState(() => clarity = value),
                    ),
                    Text('Radius ${radius.round()}'),
                    Slider(
                      value: radius,
                      min: 12,
                      max: 48,
                      onChanged: (value) => setState(() => radius = value),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: LumaGlassPalette.presets.map((item) {
                        final selected = identical(item, palette);
                        return GestureDetector(
                          onTap: () => setState(() => palette = item),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.accent,
                              border: Border.all(
                                color: Colors.white,
                                width: selected ? 3 : 0.8,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
