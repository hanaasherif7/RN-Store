import 'package:flutter/material.dart';
import 'package:store/features/customer/cart_manager.dart';
import 'package:store/themes/colors.dart';

class BottomNavbar extends StatelessWidget {
  final bool isAdmin;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavbar({
    super.key,
    this.isAdmin = false,
    required this.currentIndex,
    required this.onTap,
  });

  Widget _buildNavBarItem(int itemIndex, IconData icon, String label,
      {int badgeCount = 0}) {
    final bool isSelected = currentIndex == itemIndex;

    return GestureDetector(
      onTap: () => onTap(itemIndex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        '$badgeCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.sizeOf(context).height * 0.02,
        left: MediaQuery.sizeOf(context).width * 0.03,
        right: MediaQuery.sizeOf(context).width * 0.03,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        height: MediaQuery.sizeOf(context).height * 0.075,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListenableBuilder(
            listenable: CartManager.instance,
            builder: (context, _) {
              final cartCount = CartManager.instance.totalItemsCount;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavBarItem(
                      0, Icons.home, isAdmin ? 'Dashboard' : 'Home'),
                  _buildNavBarItem(1, Icons.receipt_long_outlined, 'Orders'),
                  if (isAdmin)
                    _buildNavBarItem(
                        2, Icons.inventory_2_outlined, 'Products')
                  else
                    _buildNavBarItem(
                      2,
                      Icons.shopping_cart,
                      'Cart',
                      badgeCount: cartCount,
                    ),
                  _buildNavBarItem(3, Icons.person, 'Profile'),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}