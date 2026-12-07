/// Full-screen, swipeable image gallery for a conversation.
///
/// ## Layout
///
/// An overlay above the conversation, not a new screen: the conversation
/// stays underneath, blurred and darkened ([_GalleryBackdrop]). At the top,
/// what the picture is — "Image attachment", its sender and when it was
/// sent — and the Rotate, Download and Close actions; in the middle the
/// picture, as large as fits and never cropped, with previous/next chevrons
/// beside it; along the bottom a row of thumbnails with the one on screen
/// outlined, and the position ("46 of 46") under it. A single image has no
/// thumbnails, arrows or position.
///
/// ## What is in it
///
/// Every image the conversation shows **inline** — the agent's and the
/// customer's — in timeline order (oldest first, as the thread reads), and
/// within a message in attachment order. "Inline" is exactly what the bubble
/// renders as a picture ([isGalleryImage]): an image sent as a WhatsApp
/// *document* stays a document there, so it stays out of here; videos, voice
/// notes and files are never included.
///
/// ## Boundaries and pagination
///
/// The thread pages history newest-first, so the images the app holds are
/// only those of the pages loaded so far. The gallery never presents that as
/// the whole conversation:
///
/// * Reaching the first loaded image while older history exists loads older
///   pages — through the same `messages` endpoint, into the gallery's **own**
///   list. The thread underneath is left exactly as it was: its prepend
///   scroll-compensation only works while it is on screen, so filling it
///   from here would move the agent's place when they come back.
/// * Until history is exhausted the counter reads "3 / 12+" — at least 12.
/// * New messages arriving while the gallery is open are appended live.
///
/// ## Gestures
///
/// Swipe between images; pinch or double-tap to zoom; drag to pan while
/// zoomed. Paging is switched off while an image is zoomed, so a pan never
/// turns into a page change. Right to left follows the reading direction:
/// in Arabic, newer images are to the left.
///
/// ## Rotating
///
/// The toolbar's rotate action turns the image on screen 90° clockwise per
/// tap, animated, for a customer photo that arrived sideways. It is a way of
/// *looking* only: the file, the cache, the attachment and the message are
/// never touched, and nothing is re-encoded. Each image keeps its own turn
/// while the gallery is open (swiping away and back finds it as it was);
/// closing the gallery forgets them all.
///
/// The turn is applied to the decoded image — which the platform decoder has
/// already put upright by its EXIF orientation — and the image is refitted
/// to the screen at every step of the animation, so a landscape photo turned
/// upright grows to the height it now has room for, and nothing is clipped.
/// The turn sits inside the zoom: pinch, double-tap and pan act on the image
/// as it is shown, in either orientation. The loading and failure states are
/// never turned.
///
/// ## Loading
///
/// Only the page on screen loads (plus the one a swipe is revealing), through
/// the same [CachedNetworkImage] cache the thread uses — with the session
/// cookie the attachment content endpoint needs. A failed image offers a
/// retry that drops the cached failure and asks again with fresh headers.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/message.dart';
import '../../core/providers.dart';
import '../../core/utils/attachment_helper.dart';
import '../../core/utils/formatting.dart';
import '../../core/utils/safe_url.dart';
import '../../l10n/l10n_extensions.dart';
import 'conversation_controller.dart';

/// One picture in the gallery: the attachment, and where it came from.
class GalleryImage {
  const GalleryImage({
    required this.key,
    required this.attachment,
    this.messageId,
    this.sentAt,
    this.fromCustomer,
    this.senderName = '',
  });

  /// Stable across rebuilds and pages: `<message>:<attachment index>`.
  final String key;
  final MessageAttachment attachment;

  /// The server id of the message, for the download action; null for a
  /// message not yet confirmed by the server.
  final int? messageId;

  /// When its message was sent, for the header; null when unknown.
  final DateTime? sentAt;

  /// Whether the customer sent it (an inbound message) or the business did;
  /// null when unknown — the header then names no sender.
  final bool? fromCustomer;

  /// Who sent it on the business's side, when the message says.
  final String senderName;
}

/// True for an attachment the thread renders inline as a picture — and so
/// one the gallery shows. Mirrors the bubble: an inline image with either the
/// agent's own just-picked file or a URL that is safe to load.
bool isGalleryImage(MessageAttachment attachment) {
  if (!attachment.isInlineImage) return false;
  final local = attachment.localFilePath;
  if (local != null && local.isNotEmpty) return true;
  return SafeUrl.forImage(attachment.resolvedUrl).isNotEmpty;
}

/// The key of attachment [index] of [message]. A message the server has not
/// confirmed yet has no id; its local id stands in.
String galleryKey(Message message, int index) {
  final owner = message.id > 0
      ? '${message.id}'
      : 'local-${message.localId ?? message.clientMessageId}';
  return '$owner:$index';
}

/// The gallery images of [messages], which must already be in timeline order.
List<GalleryImage> galleryImagesOf(Iterable<Message> messages) => [
  for (final message in messages)
    for (var i = 0; i < message.attachments.length; i++)
      if (isGalleryImage(message.attachments[i]))
        GalleryImage(
          key: galleryKey(message, i),
          attachment: message.attachments[i],
          messageId: message.id > 0 ? message.id : null,
          sentAt: message.sentAt,
          fromCustomer: message.direction.toUpperCase() == 'INBOUND',
          senderName: message.senderName,
        ),
];

/// Timeline order, as the thread sorts it: send time, then id.
List<Message> _chronological(Iterable<Message> messages) =>
    [...messages]..sort((a, b) {
      final byTime = a.sentAt.compareTo(b.sentAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });

/// Marks the subtree as the thread of conversation [conversationId], so an
/// image tapped inside it opens the conversation-wide gallery.
class ConversationGalleryScope extends InheritedWidget {
  const ConversationGalleryScope({
    required this.conversationId,
    required super.child,
    super.key,
  });

  final int conversationId;

  static ConversationGalleryScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ConversationGalleryScope>();

  @override
  bool updateShouldNotify(ConversationGalleryScope oldWidget) =>
      conversationId != oldWidget.conversationId;
}

/// Opens the gallery at attachment [attachmentIndex] of [message]: across
/// the whole conversation inside a [ConversationGalleryScope], otherwise
/// across that message's own images.
void openImageGallery(
  BuildContext context, {
  required Message message,
  required int attachmentIndex,
}) {
  final initialKey = galleryKey(message, attachmentIndex);
  final scope = ConversationGalleryScope.maybeOf(context);
  Navigator.of(context).push(
    galleryRoute(
      (_) => scope != null
          ? ConversationGalleryScreen(
              conversationId: scope.conversationId,
              initialKey: initialKey,
            )
          : ImageGalleryViewer(
              images: galleryImagesOf([message]),
              initialKey: initialKey,
            ),
    ),
  );
}

/// The gallery's route: an overlay that leaves the conversation in place
/// underneath (not opaque) — the viewer blurs and darkens it — and fades in
/// and out rather than sliding a new screen over it.
Route<void> galleryRoute(WidgetBuilder builder) => PageRouteBuilder<void>(
  opaque: false,
  barrierColor: null,
  transitionDuration: const Duration(milliseconds: 220),
  reverseTransitionDuration: const Duration(milliseconds: 180),
  pageBuilder: (context, _, _) => builder(context),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
);

/// The gallery over a whole conversation: the thread's loaded messages, live,
/// plus older pages it loads itself when the agent swipes back past them.
class ConversationGalleryScreen extends ConsumerStatefulWidget {
  const ConversationGalleryScreen({
    required this.conversationId,
    required this.initialKey,
    super.key,
  });

  final int conversationId;
  final String initialKey;

  @override
  ConsumerState<ConversationGalleryScreen> createState() =>
      _ConversationGalleryScreenState();
}

class _ConversationGalleryScreenState
    extends ConsumerState<ConversationGalleryScreen> {
  /// Older history fetched by the gallery, never written to the thread.
  final _older = <Message>[];
  int? _nextPage;
  bool? _hasMore;
  bool _loading = false;
  bool _failed = false;

  Future<void> _loadOlder() async {
    final thread = ref
        .read(conversationControllerProvider(widget.conversationId))
        .value;
    if (thread == null || _loading) return;
    final hasMore = _hasMore ?? thread.hasMore;
    if (!hasMore) return;
    final page = _nextPage ?? thread.nextPage;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final result = await ref
          .read(conversationRepositoryProvider)
          .messages(widget.conversationId, page: page);
      if (!mounted) return;
      setState(() {
        _older.addAll(result.results);
        _nextPage = page + 1;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } on ApiException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final thread = ref
        .watch(conversationControllerProvider(widget.conversationId))
        .value;
    final loaded = thread?.messages ?? const <Message>[];
    // The thread's messages win over a copy the gallery fetched: they carry
    // realtime updates.
    final ids = {for (final m in loaded) m.id};
    final messages = _chronological([
      for (final m in _older)
        if (!ids.contains(m.id)) m,
      ...loaded,
    ]);
    return ImageGalleryViewer(
      images: galleryImagesOf(messages),
      initialKey: widget.initialKey,
      hasMoreBefore: _hasMore ?? thread?.hasMore ?? false,
      loadingBefore: _loading,
      failedBefore: _failed,
      onReachStart: _loadOlder,
    );
  }
}

/// The full-screen viewer itself, over a list of [images].
class ImageGalleryViewer extends ConsumerStatefulWidget {
  const ImageGalleryViewer({
    required this.images,
    required this.initialKey,
    this.hasMoreBefore = false,
    this.loadingBefore = false,
    this.failedBefore = false,
    this.onReachStart,
    super.key,
  });

  final List<GalleryImage> images;
  final String initialKey;

  /// Older images may exist that are not in [images] yet.
  final bool hasMoreBefore;
  final bool loadingBefore;
  final bool failedBefore;

  /// Asked for older images when the first one is on screen.
  final VoidCallback? onReachStart;

  @override
  ConsumerState<ImageGalleryViewer> createState() => _ImageGalleryViewerState();
}

class _ImageGalleryViewerState extends ConsumerState<ImageGalleryViewer> {
  late PageController _pages;
  late String _currentKey;
  late int _index;
  bool _zoomed = false;
  late Future<Map<String, String>> _headers;

  /// Clockwise quarter turns per image, by [GalleryImage.key] — counted up,
  /// never wrapped, so a fourth tap animates on round to upright rather than
  /// spinning back. Lives and dies with this gallery.
  final _turns = <String, int>{};

  int _turnsOf(String key) => _turns[key] ?? 0;

  void _rotate(GalleryImage image) {
    setState(() => _turns[image.key] = _turnsOf(image.key) + 1);
  }

  /// Images being saved to the device's gallery, by key: the Download button
  /// shows a spinner and takes no second tap meanwhile.
  final _saving = <String>{};

  Future<void> _download(GalleryImage image) async {
    if (!_saving.add(image.key)) return;
    setState(() {});
    try {
      await AttachmentHelper.saveImageToGallery(
        context: context,
        attachment: image.attachment,
        api: ref.read(apiClientProvider),
        messageId: image.messageId,
      );
    } finally {
      if (mounted) setState(() => _saving.remove(image.key));
    }
  }

  @override
  void initState() {
    super.initState();
    _index = _indexOf(widget.initialKey) ?? 0;
    _currentKey = widget.images.isEmpty
        ? widget.initialKey
        : widget.images[_index].key;
    _pages = PageController(initialPage: _index);
    _headers = ref.read(apiClientProvider).mediaAuthHeaders();
    _askForOlderIfAtStart();
  }

  int? _indexOf(String key) {
    final i = widget.images.indexWhere((image) => image.key == key);
    return i < 0 ? null : i;
  }

  @override
  void didUpdateWidget(ImageGalleryViewer old) {
    super.didUpdateWidget(old);
    if (widget.images.isEmpty) return;
    // Older images arrived in front, or new ones behind: keep the same
    // picture on screen, wherever it now sits.
    final at =
        _indexOf(_currentKey) ?? _index.clamp(0, widget.images.length - 1);
    _currentKey = widget.images[at].key;
    if (at != _index) {
      _index = at;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages.hasClients) _pages.jumpToPage(_index);
      });
    }
    _askForOlderIfAtStart();
  }

  /// At the first loaded image with older history unloaded: ask for more,
  /// page after page, until an older image turns up or history runs out.
  void _askForOlderIfAtStart() {
    if (_index != 0 ||
        !widget.hasMoreBefore ||
        widget.loadingBefore ||
        widget.failedBefore) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _index == 0) widget.onReachStart?.call();
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _currentKey = widget.images[index].key;
      _zoomed = false;
    });
    _askForOlderIfAtStart();
  }

  /// The page an arrow is animating to, so taps in quick succession each
  /// step on from there rather than all aiming at the same page.
  int? _heading;

  void _go(int delta) {
    final target = (_heading ?? _index) + delta;
    if (target < 0 || target >= widget.images.length) return;
    _heading = target;
    _pages
        .animateToPage(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        )
        .whenComplete(() {
          if (_heading == target) _heading = null;
        });
  }

  void _refreshHeaders() {
    setState(() {
      _headers = ref.read(apiClientProvider).mediaAuthHeaders();
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Opens image [index] at once — a thumbnail tap. The strip and the
  /// counter follow through [_onPageChanged], as for a swipe or an arrow.
  void _select(int index) {
    if (index == _index || index < 0 || index >= widget.images.length) return;
    _pages.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final images = widget.images;
    final count = images.length;
    final current = count == 0 ? null : images[_index.clamp(0, count - 1)];
    final position = '${_index + 1}';
    final total = '$count';
    final counter = widget.hasMoreBefore
        ? l10n.galleryCounterMore(position, total)
        : l10n.galleryCounter(position, total);
    final counterSemantics = widget.hasMoreBefore
        ? l10n.galleryCounterMoreSemantics(position, total)
        : l10n.galleryCounterSemantics(position, total);
    final atStart = _index == 0;
    final several = count > 1 || widget.hasMoreBefore;
    // Room beside the picture for the arrows; less on a narrow phone.
    final side = !several
        ? 12.0
        : MediaQuery.sizeOf(context).width < 360
        ? 40.0
        : 48.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: const ValueKey('imageGallery'),
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const Positioned.fill(child: _GalleryBackdrop()),
            SafeArea(
              child: Column(
                children: [
                  _GalleryHeader(
                    image: current,
                    saving: current != null && _saving.contains(current.key),
                    onRotate: current == null ? null : () => _rotate(current),
                    onDownload: current == null
                        ? null
                        : () => _download(current),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        PageView.builder(
                          key: const ValueKey('galleryPages'),
                          controller: _pages,
                          // A zoomed image owns every drag: panning it must
                          // never turn into a page change.
                          physics: _zoomed
                              ? const NeverScrollableScrollPhysics()
                              : const PageScrollPhysics(),
                          itemCount: count,
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, index) => _GalleryPage(
                            key: ValueKey('galleryPage_${images[index].key}'),
                            image: images[index],
                            quarterTurns: _turnsOf(images[index].key),
                            headers: _headers,
                            inset: EdgeInsets.symmetric(
                              horizontal: side,
                              vertical: 8,
                            ),
                            onRetry: _refreshHeaders,
                            onZoomChanged: (zoomed) {
                              if (index == _index && zoomed != _zoomed) {
                                setState(() => _zoomed = zoomed);
                              }
                            },
                          ),
                        ),
                        if (!_zoomed && count > 1) ...[
                          if (_index > 0)
                            _StepButton(
                              key: const ValueKey('galleryPrevious'),
                              previous: true,
                              tooltip: l10n.galleryPreviousImage,
                              onPressed: () => _go(-1),
                            ),
                          if (_index < count - 1)
                            _StepButton(
                              key: const ValueKey('galleryNext'),
                              previous: false,
                              tooltip: l10n.galleryNextImage,
                              onPressed: () => _go(1),
                            ),
                        ],
                        if (atStart &&
                            (widget.loadingBefore || widget.failedBefore))
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              // Inside the screen at any text size: the
                              // message wraps.
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                              child: _EarlierStatus(
                                loading: widget.loadingBefore,
                                onRetry: widget.onReachStart,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (several) ...[
                    _ThumbnailStrip(
                      images: images,
                      selected: _index,
                      headers: _headers,
                      onSelect: _select,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 10),
                      child: Semantics(
                        label: counterSemantics,
                        excludeSemantics: true,
                        child: Text(
                          counter,
                          key: const ValueKey('galleryCounter'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ] else
                    const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the gallery lies over: the conversation itself, blurred and
/// darkened, so the viewer reads as a layer above it rather than a new
/// screen. Where nothing is underneath (the viewer opened on its own) the
/// same dark veil is all there is.
class _GalleryBackdrop extends StatelessWidget {
  const _GalleryBackdrop();

  /// How strongly the conversation underneath is blurred.
  static const blurSigma = 8.0;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        key: const ValueKey('galleryBackdrop'),
        filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: ColoredBox(color: Colors.black.withValues(alpha: 0.72)),
      ),
    );
  }
}

/// The header: what the picture is and where it came from — "Image
/// attachment", then the sender and when it was sent — at the start, and
/// Rotate, Download and Close at the end (so in Arabic, the text on the
/// right and the actions on the left, Close outermost).
class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader({
    required this.image,
    required this.saving,
    required this.onRotate,
    required this.onDownload,
  });

  final GalleryImage? image;
  final bool saving;
  final VoidCallback? onRotate;
  final VoidCallback? onDownload;

  String? _sender(BuildContext context) {
    final l10n = context.l10n;
    return switch (image?.fromCustomer) {
      null => null,
      true => l10n.galleryFromCustomer,
      false =>
        image!.senderName.trim().isEmpty
            ? l10n.galleryFromTeam
            : l10n.galleryFromSender(image!.senderName.trim()),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sentAt = image?.sentAt;
    final details = [
      ?_sender(context),
      if (sentAt != null) formatDateTime(context, sentAt.toLocal()),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.galleryImageTitle,
                  key: const ValueKey('galleryTitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    details,
                    key: const ValueKey('galleryDetails'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (image != null) ...[
            _HeaderAction(
              key: const ValueKey('galleryRotate'),
              icon: const Icon(Icons.rotate_right_outlined),
              tooltip: l10n.galleryRotateImage,
              onPressed: onRotate,
            ),
            _HeaderAction(
              key: const ValueKey('galleryDownload'),
              icon: saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.file_download_outlined),
              tooltip: l10n.downloadAttachmentAction,
              onPressed: saving ? null : onDownload,
            ),
          ],
          _HeaderAction(
            key: const ValueKey('galleryClose'),
            icon: const Icon(Icons.close),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

/// One of the header's actions: a light outline icon on a full-size target.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    iconSize: 24,
    style: IconButton.styleFrom(
      foregroundColor: Colors.white.withValues(alpha: 0.92),
      disabledForegroundColor: Colors.white.withValues(alpha: 0.92),
      highlightColor: Colors.white.withValues(alpha: 0.12),
    ),
  );
}

/// A previous/next chevron on the matching edge, beside the picture: the
/// start edge holds "previous" in either reading direction.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.previous,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final bool previous;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Points away from the middle, toward the edge it sits on.
    final pointsLeft = previous != rtl;
    return Align(
      alignment: previous
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        iconSize: 34,
        style: IconButton.styleFrom(
          foregroundColor: Colors.white.withValues(alpha: 0.85),
          highlightColor: Colors.white.withValues(alpha: 0.12),
        ),
        icon: Icon(
          pointsLeft ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
        ),
      ),
    );
  }
}

/// The gallery's images in a row along the bottom, the one on screen
/// outlined. A tap opens that image; the row keeps the selected one in view
/// however it was reached — a swipe, an arrow, a tap here.
///
/// Built lazily (only the thumbnails in view exist), and each is decoded at
/// thumbnail size from the same cached file the thread shows — never the
/// full picture — so a long conversation costs a strip's worth of memory.
class _ThumbnailStrip extends StatefulWidget {
  const _ThumbnailStrip({
    required this.images,
    required this.selected,
    required this.headers,
    required this.onSelect,
  });

  final List<GalleryImage> images;
  final int selected;
  final Future<Map<String, String>> headers;
  final ValueChanged<int> onSelect;

  /// The edge of a thumbnail, and the gap between two.
  static const size = 52.0;
  static const gap = 6.0;
  static const padding = 12.0;

  @override
  State<_ThumbnailStrip> createState() => _ThumbnailStripState();
}

class _ThumbnailStripState extends State<_ThumbnailStrip> {
  final _scroll = ScrollController();
  double? _viewport;

  @override
  void initState() {
    super.initState();
    _revealAfterLayout(animate: false);
  }

  @override
  void didUpdateWidget(_ThumbnailStrip old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected ||
        old.images.length != widget.images.length) {
      // Older images arriving in front move the selected one along: no
      // animation for that, only for a change of selection.
      _revealAfterLayout(
        animate: old.images.length == widget.images.length,
      );
    }
  }

  void _revealAfterLayout({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      const extent = _ThumbnailStrip.size + _ThumbnailStrip.gap;
      // The selected thumbnail centred, as far as the row's ends allow.
      final target =
          (_ThumbnailStrip.padding +
                  widget.selected * extent +
                  _ThumbnailStrip.size / 2 -
                  position.viewportDimension / 2)
              .clamp(position.minScrollExtent, position.maxScrollExtent);
      if ((target - position.pixels).abs() < 0.5) return;
      if (animate) {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = widget.images.length;
    final pixels =
        (_ThumbnailStrip.size * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox(
      key: const ValueKey('galleryThumbnails'),
      height: _ThumbnailStrip.size + 8,
      child: LayoutBuilder(
        builder: (context, box) {
          // A new width (the phone turned): keep the selection in view.
          if (_viewport != null && _viewport != box.maxWidth) {
            _revealAfterLayout(animate: false);
          }
          _viewport = box.maxWidth;
          return FutureBuilder<Map<String, String>>(
            future: widget.headers,
            builder: (context, headers) => ListView.builder(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: _ThumbnailStrip.padding,
                vertical: 4,
              ),
              itemExtent: _ThumbnailStrip.size + _ThumbnailStrip.gap,
              itemCount: total,
              itemBuilder: (context, index) {
                final image = widget.images[index];
                final selected = index == widget.selected;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: _ThumbnailStrip.gap,
                  ),
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: l10n.galleryCounterSemantics(
                      '${index + 1}',
                      '$total',
                    ),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: ValueKey('galleryThumb_${image.key}'),
                      onTap: () => widget.onSelect(index),
                      child: _Thumbnail(
                        image: image,
                        selected: selected,
                        headers: headers.data,
                        decodeWidth: pixels * 2,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// One thumbnail: the picture cropped to a rounded square, a quiet tile
/// while it loads (or when it cannot), outlined when selected.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.image,
    required this.selected,
    required this.headers,
    required this.decodeWidth,
  });

  final GalleryImage image;
  final bool selected;

  /// The session headers the content endpoint needs; null while they load.
  final Map<String, String>? headers;

  /// The width, in pixels, it is decoded at — never the full picture.
  final int decodeWidth;

  static const _radius = 8.0;

  Widget _tile({bool failed = false}) => ColoredBox(
    color: Colors.white.withValues(alpha: 0.08),
    child: Center(
      child: Icon(
        failed ? Icons.broken_image_outlined : Icons.image_outlined,
        size: 18,
        color: Colors.white.withValues(alpha: 0.35),
      ),
    ),
  );

  Widget _picture() {
    final attachment = image.attachment;
    final local = attachment.localFilePath;
    if (local != null && local.isNotEmpty && File(local).existsSync()) {
      return Image.file(
        File(local),
        fit: BoxFit.cover,
        cacheWidth: decodeWidth,
        frameBuilder: (_, child, frame, sync) =>
            frame == null && !sync ? _tile() : child,
        errorBuilder: (_, _, _) => _tile(failed: true),
      );
    }
    final url = SafeUrl.forImage(attachment.resolvedUrl);
    final headers = this.headers;
    if (url.isEmpty) return _tile(failed: true);
    if (headers == null) return _tile();
    return CachedNetworkImage(
      imageUrl: url,
      httpHeaders: headers,
      fit: BoxFit.cover,
      memCacheWidth: decodeWidth,
      fadeInDuration: const Duration(milliseconds: 120),
      placeholder: (_, _) => _tile(),
      errorWidget: (_, _, _) => _tile(failed: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius + 2),
        border: Border.all(
          color: selected ? Colors.white : Colors.transparent,
          width: 2,
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: selected ? 1 : 0.6,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius - 2),
          child: SizedBox.expand(child: _picture()),
        ),
      ),
    );
  }
}

class _EarlierStatus extends StatelessWidget {
  const _EarlierStatus({required this.loading, this.onRetry});

  final bool loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const style = TextStyle(color: Colors.white, fontSize: 13);
    return Container(
      key: ValueKey(loading ? 'galleryLoadingEarlier' : 'galleryEarlierFailed'),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: Text(l10n.galleryLoadingEarlier, style: style),
              ),
            ),
          ] else ...[
            Flexible(child: Text(l10n.galleryEarlierFailed, style: style)),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(l10n.retryButton),
            ),
          ],
        ],
      ),
    );
  }
}

/// One image: pinch, double-tap and pan to zoom; reports when it is zoomed
/// so the pager can stand aside.
class _GalleryPage extends StatefulWidget {
  const _GalleryPage({
    required this.image,
    this.quarterTurns = 0,
    required this.headers,
    this.inset = EdgeInsets.zero,
    required this.onRetry,
    required this.onZoomChanged,
    super.key,
  });

  final GalleryImage image;

  /// Space kept around the picture at rest — room for the arrows beside it.
  /// Inside the zoom, so a zoomed picture may grow into it.
  final EdgeInsets inset;

  /// Clockwise quarter turns to show the image at; a change animates.
  final int quarterTurns;
  final Future<Map<String, String>> headers;
  final VoidCallback onRetry;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<_GalleryPage>
    with TickerProviderStateMixin {
  static const _rotationDuration = Duration(milliseconds: 250);

  static const double _doubleTapScale = 2.5;

  final _transform = TransformationController();
  late final AnimationController _zoomAnimation;
  Animation<Matrix4>? _zoomTween;
  Offset _doubleTapAt = Offset.zero;
  bool _zoomed = false;

  /// Bumped by a retry, so the image widget starts over.
  int _attempt = 0;

  /// The turn on screen, in quarter turns — between two whole values while
  /// it animates.
  late final AnimationController _rotation = AnimationController.unbounded(
    vsync: this,
    value: widget.quarterTurns.toDouble(),
  );

  @override
  void didUpdateWidget(_GalleryPage old) {
    super.didUpdateWidget(old);
    if (widget.quarterTurns != old.quarterTurns) {
      _rotation.animateTo(
        widget.quarterTurns.toDouble(),
        duration: _rotationDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _zoomAnimation =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
        )..addListener(() {
          final tween = _zoomTween;
          if (tween != null) _transform.value = tween.value;
        });
    _transform.addListener(_onTransform);
  }

  void _onTransform() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) {
      setState(() => _zoomed = zoomed);
      widget.onZoomChanged(zoomed);
    }
  }

  void _toggleZoom() {
    final Matrix4 target;
    if (_zoomed) {
      target = Matrix4.identity();
    } else {
      // Zoom in on the tapped point: it stays under the finger.
      final p = _doubleTapAt;
      const s = _doubleTapScale;
      target = Matrix4.identity()
        ..translateByDouble(-p.dx * (s - 1), -p.dy * (s - 1), 0, 1)
        ..scaleByDouble(s, s, 1, 1);
    }
    _zoomTween = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurveTween(curve: Curves.easeOut).animate(_zoomAnimation));
    _zoomAnimation.forward(from: 0);
  }

  void _retry() {
    final url = SafeUrl.forImage(widget.image.attachment.resolvedUrl);
    if (url.isNotEmpty) CachedNetworkImage.evictFromCache(url);
    widget.onRetry();
    setState(() => _attempt++);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    _zoomAnimation.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapAt = details.localPosition,
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        key: const ValueKey('galleryZoom'),
        transformationController: _transform,
        minScale: 1,
        maxScale: 4,
        // At rest a horizontal drag belongs to the pager; only a zoomed image
        // pans.
        panEnabled: _zoomed,
        child: SizedBox.expand(
          child: Padding(
            padding: widget.inset,
            child: Center(child: _image(context)),
          ),
        ),
      ),
    );
  }

  Widget _image(BuildContext context) {
    final attachment = widget.image.attachment;
    final local = attachment.localFilePath;
    if (local != null && local.isNotEmpty && File(local).existsSync()) {
      return Image.file(
        File(local),
        key: ValueKey('galleryLocal_$_attempt'),
        fit: BoxFit.contain,
        // Turned once there is a picture to turn.
        frameBuilder: (_, child, frame, _) =>
            frame == null ? child : _turned(child),
        errorBuilder: (_, _, _) => _Failed(onRetry: _retry),
      );
    }
    final url = SafeUrl.forImage(attachment.resolvedUrl);
    if (url.isEmpty) return _Failed(onRetry: null);
    return FutureBuilder<Map<String, String>>(
      future: widget.headers,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const _Loading();
        return CachedNetworkImage(
          key: ValueKey('galleryNetwork_$_attempt'),
          imageUrl: url,
          httpHeaders: snapshot.data,
          fit: BoxFit.contain,
          // Only the loaded picture is turned — never the progress or the
          // failure. Drawn as the package would draw it (its default
          // filter quality), from the same cached provider.
          imageBuilder: (_, provider) =>
              _turned(Image(image: provider, filterQuality: FilterQuality.low)),
          progressIndicatorBuilder: (_, _, progress) =>
              _Loading(value: progress.progress),
          errorWidget: (_, _, _) => _Failed(onRetry: _retry),
        );
      },
    );
  }

  /// The loaded picture, turned — with a soft shadow that turns with it, so
  /// even a white picture stands apart from the darkened conversation.
  Widget _turned(Widget image) => _RotatedFit(
    key: const ValueKey('galleryRotation'),
    quarterTurns: _rotation,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(color: Color(0x73000000), blurRadius: 24, spreadRadius: 1),
        ],
      ),
      child: image,
    ),
  );
}

/// Shows [child] turned clockwise by [quarterTurns] (fractional while
/// animating), centred, and scaled so the turned picture fits the space —
/// never enlarged past its own size, the way the gallery always showed it.
/// The scale follows the turned bounding box at every angle, so the picture
/// neither jumps nor clips mid-turn.
///
/// Only painting and hit testing are transformed; the child keeps its own
/// size. Nothing about the image itself changes.
class _RotatedFit extends SingleChildRenderObjectWidget {
  const _RotatedFit({
    required this.quarterTurns,
    required super.child,
    super.key,
  });

  final Animation<double> quarterTurns;

  @override
  _RenderRotatedFit createRenderObject(BuildContext context) =>
      _RenderRotatedFit(quarterTurns);

  @override
  void updateRenderObject(BuildContext context, _RenderRotatedFit render) {
    render.quarterTurns = quarterTurns;
  }
}

class _RenderRotatedFit extends RenderProxyBox {
  _RenderRotatedFit(this._quarterTurns);

  Animation<double> _quarterTurns;
  set quarterTurns(Animation<double> value) {
    if (identical(value, _quarterTurns)) return;
    if (attached) _quarterTurns.removeListener(markNeedsPaint);
    _quarterTurns = value;
    if (attached) _quarterTurns.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _quarterTurns.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _quarterTurns.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    // All the room there is: the gallery page.
    size = constraints.biggest.isFinite
        ? constraints.biggest
        : constraints.constrain(Size.zero);
    // The picture at its own size; the transform fits it.
    child?.layout(const BoxConstraints(), parentUsesSize: true);
  }

  Matrix4 get _transform {
    final picture = child!.size;
    final angle = _quarterTurns.value * math.pi / 2;
    final cos = math.cos(angle).abs();
    final sin = math.sin(angle).abs();
    final boundsWidth = picture.width * cos + picture.height * sin;
    final boundsHeight = picture.width * sin + picture.height * cos;
    var scale = 1.0;
    if (boundsWidth > 0 && boundsHeight > 0) {
      scale = math.min(
        1.0,
        math.min(size.width / boundsWidth, size.height / boundsHeight),
      );
    }
    return Matrix4.identity()
      ..translateByDouble(size.width / 2, size.height / 2, 0, 1)
      ..rotateZ(angle)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-picture.width / 2, -picture.height / 2, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}

class _Loading extends StatelessWidget {
  const _Loading({this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('galleryImageLoading'),
      child: SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator(
          value: value,
          strokeWidth: 2.5,
          color: Colors.white70,
        ),
      ),
    );
  }
}

/// A broken, expired or unreachable image: says so and offers a retry.
class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('galleryImageFailed'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.broken_image_outlined,
          color: Colors.white.withValues(alpha: 0.7),
          size: 48,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.galleryImageFailed,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
        ),
        if (onRetry != null)
          TextButton(
            key: const ValueKey('galleryRetry'),
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: Text(l10n.retryButton),
          ),
      ],
    );
  }
}
