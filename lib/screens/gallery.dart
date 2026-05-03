import 'package:bf_theme/bf_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:website_advent_flutter/assets.dart';
import 'package:website_advent_flutter/dater.dart';
import 'package:website_advent_flutter/widgets/eurovision.dart';
import 'package:website_advent_flutter/widgets/happy_new_year.dart';

import '../widgets/youtube_player.dart';

const BoxDecoration deco = BoxDecoration(
  color: Colors.black,
  borderRadius: BorderRadius.all(Radius.circular(8)),
  boxShadow: [
    BoxShadow(
      color: Colors.white,
      spreadRadius: 2,
      blurRadius: 0,
    )
  ],
);

ButtonStyle beautyStyle = ButtonStyle(
  splashFactory: NoSplash.splashFactory,
  overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  iconColor: WidgetStateProperty.resolveWith((state) {
    if (state.contains(WidgetState.hovered)) {
      return Colors.white;
    }
    return Colors.white54;
  }),
);

final someShittyKey = GlobalKey();

class Gallery extends StatefulWidget {
  const Gallery({super.key, required this.assetsNumber});

  final int assetsNumber;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool isUIShown = false;
  int currentAsset = 0;

  Offset imageOffset = const Offset(0, 0);
  double currentScale = 1.0;
  double baseScale = 1.0;
  late List<AssetImage> images;
  late ImageData? imageData;
  double bigWidthDuperBox = -1000;

  bool _listenToKeyEvents(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.character == 'f' || event.character == 'F') {
        _resetEverything();
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
          event.character == 'a' ||
          event.character == 'A') {
        _previous();
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
          event.character == 'd' ||
          event.character == 'D') {
        _next();
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).popUntil((r) => r.settings.name == '/home');
      }
    }
    return false;
  }

  void _resetEverything() {
    setState(() {
      baseScale = 1;
      currentScale = 1;
      imageOffset = const Offset(0, 0);
    });
  }

  @override
  void initState() {
    imageData = getImageData(widget.assetsNumber);
    if (imageData != null) {
      images = imageData!.getAssets();
    }

    ServicesBinding.instance.keyboard.addHandler(_listenToKeyEvents);
    SchedulerBinding.instance.addPostFrameCallback((x) {
      setState(() {
        if (someShittyKey.currentContext?.findRenderObject() == null) {
          return;
        }
        bigWidthDuperBox =
            (someShittyKey.currentContext!.findRenderObject() as RenderBox)
                .size
                .width;

        for (AssetImage image in images) {
          precacheImage(image, context);
        }
        if (imageData!.index == 32) {
          images.add(const AssetImage('1'));
          images.add(const AssetImage('2'));
          images.add(const AssetImage('3'));
        }
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    ServicesBinding.instance.keyboard.removeHandler(_listenToKeyEvents);
    super.dispose();
  }

  void _previous() {
    setState(() {
      if (currentAsset > 0) {
        currentAsset--;
        _resetEverything();
      }
    });
  }

  void _next() {
    setState(() {
      if (currentAsset < images.length - 1) {
        currentAsset++;
        _resetEverything();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Dater.canIGoHere()) {
      Future.microtask(() => context.mounted
          ? Navigator.of(context).popAndPushNamed('/check')
          : null);
      return Container(color: Colors.black);
    }

    bool tooSmall = MediaQuery.of(context).size.width < 270;

    if (imageData == null ||
        !Dater.isOpenable(widget.assetsNumber) ||
        tooSmall) {
      return Container(
        height: double.infinity,
        width: double.infinity,
        color: BFColors.background,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    !Dater.isOpenable(widget.assetsNumber)
                        ? 'You cheeky little fuck.'
                        : 'You have outdone yourself.',
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tooSmall
                        ? 'Your screen is too small.'
                        : 'You should have never seen this message.',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                  const Text(
                    'Something went wrong.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),
                  BFButton(
                    onPressed: Navigator.of(context).pop,
                    colorPack: BFColorPacks.red,
                    leading: Icons.arrow_back,
                    child: const Text('Go Back'),
                  )
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Listener(
        onPointerSignal: (pointerSignal) {
          if (pointerSignal is PointerScrollEvent) {
            setState(() {
              double diff =
                  (baseScale - pointerSignal.scrollDelta.dy) * baseScale / 320;
              baseScale = (baseScale + diff).clamp(0.2, 20);
            });
          }
        },
        child: MouseRegion(
          hitTestBehavior: HitTestBehavior.translucent,
          onHover: (hoverEvent) {
            if (hoverEvent.position.dy < 200 && isUIShown == false) {
              setState(() {
                isUIShown = true;
              });
            } else if (hoverEvent.position.dy > 200 && isUIShown == true) {
              setState(() {
                isUIShown = false;
              });
            }
          },
          child: GestureDetector(
            onScaleUpdate: (update) => setState(() {
              imageOffset +=
                  update.focalPointDelta / (baseScale * currentScale);
              if (update.scale != 1) {
                currentScale = update.scale;
              } else {
                baseScale *= currentScale;
                currentScale = 1.0;
              }
            }),
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: switch (images[currentAsset].assetName) {
                      '1' => const Eurovision(),
                      '2' => const YoutubePlayer(),
                      '3' => const HappyNewYear(),
                      String() => Transform.scale(
                          scale: currentScale * baseScale,
                          child: Transform.translate(
                            offset: imageOffset,
                            child: Image(
                              image: images[currentAsset],
                              loadingBuilder: (BuildContext context,
                                  Widget child,
                                  ImageChunkEvent? loadingProgress) {
                                if (loadingProgress == null) {
                                  return child;
                                }
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes !=
                                            null
                                        ? loadingProgress
                                                .cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) => Center(
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(32),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'We expected to show you a picture here.',
                                          style: TextStyle(
                                              fontSize: 32,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'Unfortunately, the picture seems to not have appeared.',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400),
                                        ),
                                        const Text(
                                          'Something went wrong.',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400),
                                        ),
                                        const SizedBox(height: 32),
                                        Wrap(
                                          spacing: 16,
                                          runSpacing: 16,
                                          children: [
                                            if (currentAsset > 0)
                                              BFButton(
                                                onPressed: _previous,
                                                colorPack: BFColorPacks.cyan,
                                                leading: Icons.arrow_back,
                                                child: const Text('Previous'),
                                              ),
                                            BFButton(
                                              onPressed:
                                                  Navigator.of(context).pop,
                                              colorPack: BFColorPacks.red,
                                              leading: Icons.close,
                                              child: const Text('Leave'),
                                            ),
                                            if (currentAsset <
                                                images.length - 1)
                                              BFButton(
                                                onPressed: _next,
                                                colorPack: BFColorPacks.cyan,
                                                leading: Icons.arrow_forward,
                                                child: const Text('Next'),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                    },
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SuperContainer(
                            buttonPadding: true,
                            isUIShown: isUIShown,
                            child: IconButton(
                              onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) => ExportDetail(
                                        size: MediaQuery.of(context).size,
                                        links: imageData!.links,
                                      ),
                                  barrierDismissible: false),
                              icon: const Icon(Icons.call_made),
                              iconSize: 32,
                              style: beautyStyle.copyWith(
                                iconColor:
                                    const WidgetStatePropertyAll(Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SuperContainer(
                            isUIShown: isUIShown,
                            child: Text(
                              '${currentAsset + 1} / ${images.length}',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      key: someShittyKey,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SuperContainer(
                          buttonPadding: true,
                          isUIShown: isUIShown,
                          child: IconButton(
                            onPressed: Navigator.of(context).pop,
                            icon: const Icon(Icons.chevron_left),
                            iconSize: 32,
                            style: beautyStyle.copyWith(
                              iconColor:
                                  const WidgetStatePropertyAll(Colors.white),
                            ),
                          ),
                        ),
                        if (bigWidthDuperBox + 225 <
                            MediaQuery.of(context).size.width)
                          const SizedBox(width: 16),
                        if (bigWidthDuperBox + 225 <
                            MediaQuery.of(context).size.width)
                          SuperContainer(
                            isUIShown: isUIShown,
                            child: SelectableText(
                              imageData!.title,
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                overflow: TextOverflow.ellipsis,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (currentAsset != 0)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _previous,
                        color: Colors.white,
                        iconSize: 96,
                        style: beautyStyle,
                        splashColor: Colors.red,
                        icon: const Icon(Icons.chevron_left),
                      ),
                    ),
                  if (currentAsset != images.length - 1)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: _next,
                        color: Colors.white,
                        iconSize: 96,
                        style: beautyStyle,
                        splashColor: Colors.red,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ButtonStyle doomStyle() {
  return ButtonStyle(
    backgroundBuilder: (_, __, child) => child!,
    backgroundColor: WidgetStateProperty.resolveWith((state) {
      if (state.contains(WidgetState.pressed)) {
        return Colors.white54;
      }
      if (state.contains(WidgetState.hovered)) {
        return Colors.white24;
      }
      return Colors.transparent;
    }),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}

class ExportDetail extends StatelessWidget {
  const ExportDetail({super.key, required this.size, required this.links});
  final Size size;
  final List<String> links;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (MediaQuery.of(context).size != size) {
        Navigator.of(context).popUntil((r) => r.settings.name == '/image');
      }
      return GestureDetector(
        onTap: Navigator.of(context).pop,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Positioned(
                top: 60,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  constraints: BoxConstraints(maxHeight: size.height - 120),
                  decoration: deco,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < links.length; i++) ...[
                          ExportButton(links[i]),
                          if (i != links.length - 1 &&
                              links[i].contains('https'))
                            const SizedBox(height: 8)
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class ExportButton extends StatelessWidget {
  const ExportButton(this.link, {super.key});

  final String link;

  (String, FaIconData) _getVisual(String link) {
    if (link.contains('instagram')) {
      return ('Instagram', FontAwesomeIcons.instagram);
    } else if (link.contains('reddit')) {
      return ('Reddit', FontAwesomeIcons.reddit);
    } else if (link.contains('x.com') || link.contains('twitter')) {
      return ('Twitter', FontAwesomeIcons.xTwitter);
    } else if (link.contains('tiktok')) {
      return ('TikTok', FontAwesomeIcons.tiktok);
    } else if (link.contains('youtu')) {
      return ('YouTube', FontAwesomeIcons.youtube);
    } else if (!link.contains('https')) {
      return ('', FontAwesomeIcons.question);
    }
    return ('Other', FontAwesomeIcons.question);
  }

  @override
  Widget build(BuildContext context) {
    final (title, icon) = _getVisual(link);

    if (title == '') {
      return SizedBox(
        width: 180,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            Container(
              color: Colors.white,
              width: double.infinity,
              height: 2,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: const Alignment(-0.8, 0),
              child: Text(
                link.toUpperCase(),
                style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.all(
        Radius.circular(8),
      ),
      child: FilledButton(
        onPressed: () {
          launchUrl(Uri.parse(link));
          Navigator.of(context).pop();
        },
        style: doomStyle(),
        child: SizedBox(
          height: 36,
          width: 150,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              FaIcon(
                icon,
                size: 28,
                color: Colors.white,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 20, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SuperContainer extends StatelessWidget {
  const SuperContainer(
      {super.key,
      required this.isUIShown,
      required this.child,
      this.buttonPadding = false});

  final bool buttonPadding;
  final bool isUIShown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: buttonPadding
          ? const EdgeInsets.all(0)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      transform: isUIShown
          ? Matrix4.translationValues(0, 0, 0)
          : Matrix4.translationValues(0, -70, 0),
      curve: Curves.easeOutBack,
      decoration: deco,
      child: child,
    );
  }
}
