import 'package:flutter/material.dart';

/// [GRADIENT TITLE WIDGET]
/// Komponen antarmuka yang dapat digunakan ulang (reusable) untuk merender teks
/// dengan efek warna gradasi (LinearGradient) menggunakan ShaderMask.
/// Dirancang untuk konsistensi desain tipografi pada judul aplikasi.
class GradientTitle extends StatelessWidget {
	final String text;
	final double fontSize;

	const GradientTitle({
		super.key,
		required this.text,
		this.fontSize = 36,
	});

	@override
	Widget build(BuildContext context) {
		return ShaderMask(
			blendMode: BlendMode.srcIn,
			shaderCallback: (bounds) => const LinearGradient(
				colors: [Color(0xFF7A23E8), Color(0xFFFF4F9A)],
				begin: Alignment.centerLeft,
				end: Alignment.centerRight,
			).createShader(bounds),
			child: Text(
				text,
				style: TextStyle(
					fontSize: fontSize,
					fontWeight: FontWeight.w900,
					letterSpacing: 0.2,
				),
			),
		);
	}
}

/// [APP BOTTOM NAVIGATION BAR]
/// Komponen bilah navigasi bawah kustom dengan efek gradasi dan bayangan (box shadow).
/// Mengatur perpindahan state aplikasi antara layar Home (Index 0) dan layar Deteksi Kamera (Index 1).
class AppBottomNavBar extends StatelessWidget {
	final int currentIndex;
	final Gradient backgroundGradient;
	final VoidCallback onHomeTap;
	final VoidCallback onTranslateTap;

	const AppBottomNavBar({
		super.key,
		required this.currentIndex,
		required this.backgroundGradient,
		required this.onHomeTap,
		required this.onTranslateTap,
	});

	@override
	Widget build(BuildContext context) {
		return Container(
			margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
			padding: const EdgeInsets.symmetric(vertical: 10),
			decoration: BoxDecoration(
				gradient: backgroundGradient,
				borderRadius: BorderRadius.circular(24),
				boxShadow: [
					BoxShadow(
						color: Colors.black.withOpacity(0.12),
						blurRadius: 18,
						offset: const Offset(0, 8),
					),
				],
			),
			child: Row(
				children: [
					Expanded(
						child: _NavItem(
							icon: Icons.home_outlined,
							isActive: currentIndex == 0,
							onTap: onHomeTap,
						),
					),
					Expanded(
						child: _NavItem(
							icon: Icons.camera_alt_outlined,
							isActive: currentIndex == 1,
							onTap: onTranslateTap,
						),
					),
				],
			),
		);
	}
}

/// [PRIVATE NAVIGATION ITEM]
/// Widget bantuan (helper) internal untuk merender ikon tombol pada bilah navigasi.
/// Mendeteksi status aktif (isActive) untuk memberikan umpan balik visual kepada pengguna.
class _NavItem extends StatelessWidget {
	final IconData icon;
	final bool isActive;
	final VoidCallback onTap;

	const _NavItem({
		required this.icon,
		required this.isActive,
		required this.onTap,
	});

	@override
	Widget build(BuildContext context) {
		return InkWell(
			onTap: onTap,
			borderRadius: BorderRadius.circular(18),
			child: SizedBox(
				height: 50,
				child: Center(
					child: Icon(
						icon,
						size: 30,
						color: isActive ? Colors.black : Colors.black87,
					),
				),
			),
		);
	}
}