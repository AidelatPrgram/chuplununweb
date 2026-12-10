import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_routes.dart';
import '../../providers/catalog_provider.dart';
import '../widgets/business_footer.dart';
import '../widgets/catalog_section.dart';
import '../widgets/category_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/product_card.dart';
import '../widgets/promotion_section.dart';
import '../widgets/public_navigation.dart';
import '../widgets/public_side_drawer.dart';
import '../widgets/section_heading.dart';

class HomePage extends StatefulWidget {
  const HomePage({this.tableNumber, super.key});

  final String? tableNumber;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _homeKey = GlobalKey();
  final _catalogKey = GlobalKey();
  final _businessKey = GlobalKey();
  final _featuredScrollController = ScrollController();

  void _scrollTo(String section) {
    final key = switch (section) {
      'inicio' => _homeKey,
      'negocio' => _businessKey,
      _ => _catalogKey,
    };
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openCart(BuildContext context) {
    final route = widget.tableNumber == null
        ? AppRoutes.cart
        : '${AppRoutes.cart}?mesa=${Uri.encodeQueryComponent(widget.tableNumber!)}';
    context.push(route);
  }

  @override
  void dispose() {
    _featuredScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final hasWhatsapp = catalog.settings.whatsappNumber.trim().isNotEmpty;
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: PublicSideDrawer(onAboutTap: () => _scrollTo('negocio')),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Container(
            color: AppConstants.primary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.pageMaxWidth,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () => _openCart(context),
                    icon: Icon(
                      hasWhatsapp ? Icons.chat : Icons.shopping_cart_outlined,
                    ),
                    label: Text(
                      hasWhatsapp
                          ? MediaQuery.sizeOf(context).width < 400
                                ? 'Pedir por WhatsApp'
                                : 'Pedir por WhatsApp ahora'
                          : 'Ver mi carrito',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: hasWhatsapp
                          ? AppConstants.whatsappGreen
                          : AppConstants.charcoal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: TextStyle(
                        fontSize: MediaQuery.sizeOf(context).width < 360
                            ? 13
                            : 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SelectionArea(
        child: CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _NavigationHeader(
                child: PublicNavigation(
                  onSectionTap: _scrollTo,
                  onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                  tableNumber: widget.tableNumber,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                key: _homeKey,
                child: HeroSection(
                  onMenuTap: () => _scrollTo('catalogo'),
                  onOrderTap: () => _openCart(context),
                  hasWhatsapp: hasWhatsapp,
                ),
              ),
            ),
            if (catalog.notice != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.pageMaxWidth,
                      ),
                      child: Text(
                        catalog.notice!,
                        style: const TextStyle(
                          color: AppConstants.mutedInk,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: CategorySection(
                onSelect: (id) {
                  catalog.selectCategory(id);
                  _scrollTo('catalogo');
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.pageMaxWidth,
                    ),
                    child: const Divider(color: AppConstants.line, height: 1),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 44,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.pageMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeading(
                          eyebrow: 'Los favoritos de la casa',
                          title: 'Platos destacados',
                          subtitle: 'Los más pedidos de nuestra casa.',
                        ),
                        const SizedBox(height: 20),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 1000
                                ? 3
                                : constraints.maxWidth >= 640
                                ? 2
                                : 1;
                            final products = catalog.featuredProducts;
                            if (products.isEmpty) {
                              return const Text(
                                'Pronto habrá nuevos favoritos.',
                              );
                            }
                            if (constraints.maxWidth < 920) {
                              return SizedBox(
                                height: 218,
                                child: Scrollbar(
                                  controller: _featuredScrollController,
                                  thumbVisibility: true,
                                  trackVisibility: true,
                                  thickness: 3,
                                  scrollbarOrientation:
                                      ScrollbarOrientation.bottom,
                                  child: ListView.separated(
                                    controller: _featuredScrollController,
                                    padding: const EdgeInsets.only(bottom: 16),
                                    scrollDirection: Axis.horizontal,
                                    itemCount: products.length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(width: 14),
                                    itemBuilder: (context, index) => SizedBox(
                                      width: constraints.maxWidth < 500
                                          ? constraints.maxWidth - 10
                                          : 370,
                                      height: 194,
                                      child: ProductCard(
                                        product: products[index],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: products.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisExtent: 194,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                  ),
                              itemBuilder: (context, index) =>
                                  ProductCard(product: products[index]),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: PromotionSection()),
            SliverToBoxAdapter(child: CatalogSection(key: _catalogKey)),
            SliverToBoxAdapter(
              child: Container(
                key: _businessKey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 58,
                ),
                color: AppConstants.softOrange,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.pageMaxWidth,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_outlined,
                          size: 36,
                          color: AppConstants.accent,
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            'Un lugar para hacer una pausa y disfrutar.',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: BusinessFooter()),
          ],
        ),
      ),
    );
  }
}

class _NavigationHeader extends SliverPersistentHeaderDelegate {
  const _NavigationHeader({required this.child});

  final Widget child;

  @override
  double get minExtent => 68;

  @override
  double get maxExtent => 68;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: AppConstants.card,
      elevation: overlapsContent ? 2 : 0,
      child: SizedBox(height: 68, child: child),
    );
  }

  @override
  bool shouldRebuild(covariant _NavigationHeader oldDelegate) =>
      oldDelegate.child != child;
}
