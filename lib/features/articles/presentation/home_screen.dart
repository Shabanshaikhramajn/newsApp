import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:newsapp/features/articles/presentation/widgets/article_tile.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../auth/data/auth_local.dart';
import '../../shared/controllers/articles_controller.dart';
import '../../shared/controllers/bookmarks_controller.dart';
import '../../shared/controllers/search.controller.dart';
import '../data/sources/bookmarks_local.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 300 && !_showBackToTop) {
      setState(() => _showBackToTop = true);
    } else if (_scrollController.offset <= 300 && _showBackToTop) {
      setState(() => _showBackToTop = false);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _refresh() async {
    ref.invalidate(headlinesProvider);
    await ref.read(headlinesProvider.future);
  }


  @override
  Widget build(BuildContext context) {
    final headlines = ref.watch(headlinesProvider);
    final isSearchEnabled = ref.watch(searchEnabledProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      /// ================= APP BAR =================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.colorScheme.primary,
        centerTitle: false,
        title: isSearchEnabled
            ? Container(
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.onPrimary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            autofocus: true,
            style: TextStyle(color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: 'Search news...',
              hintStyle: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              border: InputBorder.none,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16),
              prefixIcon: Icon(
                Icons.search,
                size: 20,
                color: theme.colorScheme.onSurface,
              ),
            ),
            onChanged: (value) {
              ref.read(searchQueryProvider.notifier).state = value;
            },
          ),
        )
            : Text(
          'NewsApp',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            icon: Icon(
              isSearchEnabled ? Icons.close : Icons.search,
              color: theme.colorScheme.onPrimary,
            ),
            onPressed: () {
              final isSearch = ref.read(searchEnabledProvider);
              ref.read(searchEnabledProvider.notifier).state = !isSearch;
              if (!isSearch) {
                ref.read(searchQueryProvider.notifier).state = '';
              }
            },
          ),

          IconButton(
            icon: Icon(
              Icons.bookmarks_outlined,
              color: theme.colorScheme.onPrimary,
            ),
            onPressed: () => context.push('/home/bookmarks'),
          ),

          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: theme.colorScheme.onPrimary,
            ),
            onSelected: (v) async {
              if (v == 'logout') {
                final local = ref.read(bookmarksLocalProvider);

                await local.clearAll();
                await AuthLocal().logout();

                ref.invalidate(bookmarksProvider);

                if (mounted) {
                  context.go('/login');
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),

      /// ================= BODY =================
      body: Stack(
        children: [
          headlines.when(
            loading: () => _buildLoadingSkeleton(theme),
            error: (e, _) => _buildErrorState(e.toString(), theme),
            data: (articles) {
              final query =
              ref.watch(searchQueryProvider).toLowerCase();

              final filtered = articles.where((a) {
                return a.title.toLowerCase().contains(query) ||
                    (a.description ?? '')
                        .toLowerCase()
                        .contains(query) ||
                    (a.sourceName ?? '')
                        .toLowerCase()
                        .contains(query);
              }).toList();

              if (filtered.isEmpty) {
                return _buildEmptyState(query, theme);
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                color: theme.colorScheme.primary,
                child: ListView.separated(
                  controller: _scrollController,
                  padding:
                  const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 0,
                    color: theme.colorScheme.outlineVariant
                        .withOpacity(0.2),
                  ),
                  itemBuilder: (ctx, i) {
                    final a = filtered[i];

                    final isBm = ref
                        .watch(isBookmarkedProvider(a.id))
                        .maybeWhen(
                      data: (v) => v,
                      orElse: () => false,
                    );

                    return ArticleTile(
                      article: a,
                      trailing: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isBm
                              ? theme.colorScheme.primary
                              .withOpacity(0.12)
                              : Colors.transparent,
                        ),
                        child: IconButton(
                          icon: Icon(
                            isBm
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: isBm
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          onPressed: () async {
                            final local =
                            ref.read(bookmarksLocalProvider);

                            final isSaved =
                            await local.isBookmarked(a.id);

                            if (isSaved) {
                              await local.remove(a.id);
                            } else {
                              await local.toggle(a);
                            }

                            ref.invalidate(
                                isBookmarkedProvider(a.id));
                            ref.invalidate(bookmarksProvider);
                          },
                        ),
                      ),
                      onTap: () => context.push(
                        '/home/detail',
                        extra: a,
                      ),
                    );
                  },
                ),
              );
            },
          ),

          /// BACK TO TOP
          if (_showBackToTop)
            Positioned(
              bottom: 80,
              right: 16,
              child: FloatingActionButton.small(
                onPressed: _scrollToTop,
                backgroundColor: theme.colorScheme.primary,
                elevation: 4,
                child: Icon(
                  Icons.arrow_upward,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),

      /// ================= FLOATING BUTTON =================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/home/bookmarks'),
        icon: const Icon(Icons.bookmarks),
        label: const Text('Bookmarks'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),

      drawer: _buildDrawer(context, theme),
    );
  }

  /// ================= LOADING =================
  Widget _buildLoadingSkeleton(ThemeData theme) {
    return Skeletonizer(
      enabled: true,
      child: ListView.separated(
        padding: const EdgeInsets.only(top: 8),
        itemCount: 6,
        separatorBuilder: (_, __) => Divider(
          height: 0,
          color:
          theme.colorScheme.outlineVariant.withOpacity(0.2),
        ),
        itemBuilder: (_, __) => const ListTile(
          leading: SizedBox(width: 64, height: 64),
          title: Text('Loading article title'),
          subtitle: Text('Loading source'),
        ),
      ),
    );
  }

  /// ================= ERROR =================
  Widget _buildErrorState(String error, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline,
              size: 64, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text('Something went wrong',
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(error,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  /// ================= EMPTY =================
  Widget _buildEmptyState(String query, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            query.isEmpty
                ? Icons.newspaper
                : Icons.search_off,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            query.isEmpty
                ? 'No headlines available'
                : 'No results found',
          ),
        ],
      ),
    );
  }

  /// ================= DRAWER =================
  Widget _buildDrawer(BuildContext context, ThemeData theme) {
    return Drawer(
      child: Column(
        children: [
          /// ================= HEADER =================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.onPrimary,
                  child: Icon(
                    Icons.person,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 10),
                FutureBuilder<(bool, String?)>(
                  future: AuthLocal().status(),
                  builder: (context, snapshot) {
                    final email = snapshot.data?.$2 ?? 'Guest Account';

                    return Column(
                      children: [
                        const SizedBox(height: 10),

                        /// USER NAME (STATIC OR EMAIL PREFIX)
                        Text(
                          email == 'Guest Account'
                              ? "User"
                              : email.split('@')[0], // show username part
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        /// EMAIL DISPLAY
                        Text(
                          email,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// ================= MENU =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                /// BOOKMARKS
                _drawerTile(
                  context,
                  theme,
                  icon: Icons.bookmarks_outlined,
                  title: "Bookmarks",
                  color: theme.colorScheme.primary,
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/home/bookmarks');
                  },
                ),
                _drawerTile(
                  context,
                  theme,
                  icon: Icons.newspaper,
                  title: "WSJ News",
                  color: Colors.orange,
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/home/wsj');
                  },
                ),

                const SizedBox(height: 8),

                /// LOGOUT
                _drawerTile(
                  context,
                  theme,
                  icon: Icons.logout,
                  title: "Logout",
                  color: theme.colorScheme.error,
                  onTap: () async {
                    final local = ref.read(bookmarksLocalProvider);

                    await local.clearAll();
                    await AuthLocal().logout();

                    ref.invalidate(bookmarksProvider);

                    if (mounted) {
                      context.go('/login');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
Widget _drawerTile(
    BuildContext context,
    ThemeData theme, {
      required IconData icon,
      required String title,
      required Color color,
      required VoidCallback onTap,
    }) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: color.withOpacity(0.08),
    ),
    child: ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    ),
  );
}