import 'package:material_ui/material_ui.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/y_colors.dart';

/// Tarjeta de post (issue #10). La usan Inicio, Siguiendo y Perfil.
/// Recibe los datos ya listos para mostrar; todavía no tiene funcionalidad.
class PostCard extends StatelessWidget {
  final String nombre;
  final String usuario;
  final Color colorAvatar;
  final String tiempo;
  final String texto;
  final String? imagen;
  final String? respuestaA;
  final int comentarios;
  final int likes;
  final bool like;
  final VoidCallback? onAutorTap;

  const PostCard({
    super.key,
    required this.nombre,
    required this.usuario,
    required this.colorAvatar,
    required this.tiempo,
    required this.texto,
    this.imagen,
    this.respuestaA,
    required this.comentarios,
    required this.likes,
    required this.like,
    this.onAutorTap,
  });

  /// Crea la tarjeta desde un post que ya trae los datos del autor
  /// (ver FeedController).
  factory PostCard.desdeMapa(Map<String, dynamic> p, {VoidCallback? onAutorTap}) {
    return PostCard(
      nombre: p['nombre'],
      usuario: p['usuario'],
      colorAvatar: p['color'],
      tiempo: p['tiempo'],
      texto: p['texto'],
      imagen: p['imagen'],
      respuestaA: p['respuestaA'],
      comentarios: p['comentarios'],
      likes: p['likes'],
      like: p['like'],
      onAutorTap: onAutorTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secundario = YColors.secundario(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: YColors.divisor(context))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onAutorTap,
            child: Avatar(nombre: nombre, color: colorAvatar, radio: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera: nombre, @usuario, tiempo y menú
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onAutorTap,
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: nombre,
                              style: TextStyle(fontWeight: FontWeight.bold, color: YColors.texto(context)),
                            ),
                            TextSpan(
                              text: ' @$usuario · $tiempo',
                              style: TextStyle(color: secundario),
                            ),
                          ]),
                          style: const TextStyle(fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Icon(Icons.more_vert, size: 18, color: secundario),
                  ],
                ),
                if (respuestaA != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${l10n.enRespuestaA} '),
                        TextSpan(text: '@$respuestaA', style: const TextStyle(color: YColors.azul)),
                      ]),
                      style: TextStyle(fontSize: 14, color: secundario),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    texto,
                    style: TextStyle(fontSize: 15, height: 1.33, color: YColors.texto(context)),
                  ),
                ),
                if (imagen != null) ImagenPost(tipo: imagen!),
                const SizedBox(height: 12),
                // Acciones: comentarios y likes
                Row(
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 18, color: secundario),
                    const SizedBox(width: 6),
                    Text('$comentarios', style: TextStyle(fontSize: 13, color: secundario)),
                    const SizedBox(width: 48),
                    Icon(
                      like ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: like ? YColors.rosaLike : secundario,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$likes',
                      style: TextStyle(fontSize: 13, color: like ? YColors.rosaLike : secundario),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto de perfil, o las iniciales del nombre si no hay foto.
class Avatar extends StatelessWidget {
  final String nombre;
  final Color color;
  final double radio;
  /// Si existe, se muestra esta foto; si es null, las iniciales.
  final String? imagenUrl;

  const Avatar({
    super.key,
    required this.nombre,
    required this.color,
    required this.radio,
    this.imagenUrl,
  });

  @override
  Widget build(BuildContext context) {
    final iniciales = nombre.split(' ').take(2).map((p) => p[0]).join();
    return CircleAvatar(
      radius: radio,
      backgroundColor: color,
      backgroundImage: imagenUrl == null ? null : NetworkImage(imagenUrl!),
      child: imagenUrl != null
          ? null
          : Text(
              iniciales,
              style: TextStyle(color: Colors.white, fontSize: radio * 0.8, fontWeight: FontWeight.w500),
            ),
    );
  }
}

/// Imagen de ejemplo del post (un degradado en lugar de una foto real).
class ImagenPost extends StatelessWidget {
  final String tipo;

  const ImagenPost({super.key, required this.tipo});

  @override
  Widget build(BuildContext context) {
    final atardecer = tipo == 'atardecer';
    return Container(
      height: 190,
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: YColors.divisor(context)),
        gradient: atardecer
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFB74D), Color(0xFFFF8A65), Color(0xFFF06292), Color(0xFF5C6BC0), Color(0xFF3949AB)],
                stops: [0.0, 0.38, 0.58, 0.59, 1.0],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFC5E1A5), Color(0xFF7CB342), Color(0xFF33691E)],
              ),
      ),
      child: atardecer
          ? Align(
              alignment: const Alignment(0, -0.2),
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(color: Color(0xE6FFF3E0), shape: BoxShape.circle),
              ),
            )
          : null,
    );
  }
}
