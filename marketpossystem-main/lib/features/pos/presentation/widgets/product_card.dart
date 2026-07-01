import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../l10n/s.dart';
import '../../../shared/models/entities.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isVegetable,
    required this.lowStock,
    required this.formatMoney,
    required this.formatQtyValue,
    required this.onTap,
  });

  final ProductEntity product;
  final bool isVegetable;
  final bool lowStock;
  final String Function(double) formatMoney;
  final String Function(double, {required bool asKg}) formatQtyValue;
  final VoidCallback onTap;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -6 : 0, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.lowStock
                  ? [const Color(0xFFFFF7F2), const Color(0xFFFFF2E8)]
                  : [Colors.white, const Color(0xFFF8FCFA)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF0D7B72) // Teal primary
                  : (widget.lowStock
                        ? const Color(0xFFF2C7A5)
                        : const Color(0xFFE2EFEA)),
              width: _isHovered ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? const Color(0x300D7B72)
                    : const Color(0x0A000000), // Soft diffused shadow
                blurRadius: _isHovered ? 24 : 12,
                offset: Offset(0, _isHovered ? 12 : 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16), // just inside the border
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top half: Edge-to-edge image
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.product.imagePath != null &&
                          widget.product.imagePath!.isNotEmpty)
                        Image.file(
                          File(widget.product.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFFE8EFEC),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: Color(0xFF88A09A),
                                    size: 40,
                                  ),
                                ),
                              ),
                        )
                      else
                        const DecoratedBox(
                          decoration: BoxDecoration(color: Color(0xFFE8EFEC)),
                          child: Center(
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: Color(0xFF88A09A),
                              size: 44,
                            ),
                          ),
                        ),
                      if (widget.lowStock)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD7BE),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x20000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              s.tr('product.low_stock_badge'),
                              style: const TextStyle(
                                color: Color(0xFFA34F0F),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Bottom half: Content
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xFF1E293B), // Slate 800
                            height: 1.2,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isVegetable
                                  ? s.tr('product.per_kg', {
                                      'value': widget.formatMoney(
                                        widget.product.salePrice,
                                      ),
                                    })
                                  : widget.formatMoney(
                                      widget.product.salePrice,
                                    ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: Color(0xFF0D7B72), // Teal primary
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9), // Slate 100
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                s.tr('product.in_stock', {
                                  'value': widget.formatQtyValue(
                                    widget.product.currentQty,
                                    asKg: widget.isVegetable,
                                  ),
                                }),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF64748B), // Slate 500
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
