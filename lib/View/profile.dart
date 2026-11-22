import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/View/home.dart' show abrirPerfil;

/// Vista Perfil (issue #23) con las pestañas Posts (#24) y Likes (#25).
/// Se abre al tocar el autor de un post (usuario = su username)
/// o desde el menú "Ver perfil" (usuario = null: perfil propio, con datos de Supabase).
class Profile extends StatefulWidget {
  final String? usuario;

  const Profile({super.key, this.usuario});

  @override
  State<Profile> createState() => _Profile();
}

class _Profile extends State<Profile> {
  final FeedController _controller = FeedController();

  late final Future<Map<String, dynamic>> _perfil = widget.usuario == null
      ? _controller.perfilPropio()
      : _controller.perfil(widget.usuario!);
  late final Future<List<Map<String, dynamic>>> _posts = _perfil.then(
    (perfil) => _controller.cargarPosts(userId: perfil['userId'] as String),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _perfil,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Error cargando perfil: ${snapshot.error}');
          return _esqueleto(
            context,
            Text(AppLocalizations.of(context)!.errorDesconocido),
          );
        }
        if (!snapshot.hasData) {
          return _esqueleto(context, const CircularProgressIndicator());
        }
        return _contenido(context, snapshot.data!);
      },
    );
  }

  /// Pantalla vacía con botón de volver, para la carga y los errores.
  Widget _esqueleto(BuildContext context, Widget hijo) {
    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
        surfaceTintColor: Colors.transparent,
      ),
      body: Center(child: hijo),
    );
  }

  Widget _contenido(BuildContext context, Map<String, dynamic> perfil) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: YColors.fondo(context),
        appBar: AppBar(
          backgroundColor: YColors.fondo(context),
          foregroundColor: YColors.texto(context),
          surfaceTintColor: Colors.transparent,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(perfil['nombre'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(
                l10n.cantidadPosts(perfil['posts']),
                style: TextStyle(fontSize: 13, color: YColors.secundario(context)),
              ),
            ],
          ),
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Cabecera(perfil: perfil)),
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: YColors.divisor(context))),
                ),
                child: TabBar(
                  labelColor: YColors.azul,
                  unselectedLabelColor: YColors.secundario(context),
                  indicatorColor: YColors.azul,
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: Colors.transparent,
                  labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  tabs: [Tab(text: l10n.posts), Tab(text: l10n.likes)],
                ),
              ),
            ),
          ],
          body: FutureBuilder<List<Map<String, dynamic>>>(
            future: _posts,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Center(child: Text(l10n.errorDesconocido));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              return TabBarView(children: [
                _ListaPosts(posts: snapshot.data!, usuario: perfil['usuario']),
                const Center(child: Text('Aún no hay likes.')),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

/// Banner, foto, botón Seguir y datos del usuario.
class _Cabecera extends StatelessWidget {
  final Map<String, dynamic> perfil;

  const _Cabecera({required this.perfil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final secundario = YColors.secundario(context);
    final color = perfil['color'] as Color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                // Banner del perfil (por ahora un degradado del color del usuario)
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.45), color, Color.lerp(color, Colors.black, 0.25)!],
                    ),
                    image: perfil['bannerUrl'] == null
                        ? null
                        : DecorationImage(
                            image: NetworkImage(perfil['bannerUrl']),
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                // Fila del botón Seguir
                SizedBox(
                  height: 56,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: perfil['propio'] == true ? null : Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: YColors.azul,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        child: Text(l10n.seguir),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Foto de perfil encima del banner
            Positioned(
              left: 16,
              top: 96,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: YColors.fondo(context), shape: BoxShape.circle),
                child: Avatar(nombre: perfil['nombre'], color: color, radio: 40, imagenUrl: perfil['imagenUrl']),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                perfil['nombre'],
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: YColors.texto(context)),
              ),
              Text('@${perfil['usuario']}', style: TextStyle(fontSize: 15, color: secundario)),
              const SizedBox(height: 12),
              Text(perfil['bio'], style: TextStyle(fontSize: 15, color: YColors.texto(context))),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_month_outlined, size: 16, color: secundario),
                  const SizedBox(width: 6),
                  Text(l10n.seUnio(perfil['registro']), style: TextStyle(fontSize: 15, color: secundario)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _Contador(numero: perfil['siguiendo'], etiqueta: l10n.siguiendo),
                  const SizedBox(width: 20),
                  _Contador(numero: perfil['seguidores'], etiqueta: l10n.seguidores),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Contador extends StatelessWidget {
  final int numero;
  final String etiqueta;

  const _Contador({required this.numero, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: '$numero ',
          style: TextStyle(fontWeight: FontWeight.bold, color: YColors.texto(context)),
        ),
        TextSpan(text: etiqueta, style: TextStyle(color: YColors.secundario(context))),
      ]),
      style: const TextStyle(fontSize: 15),
    );
  }
}

class _ListaPosts extends StatelessWidget {
  final List<Map<String, dynamic>> posts;
  final String? usuario;

  const _ListaPosts({required this.posts, this.usuario});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const Center(child: Text('Este usuario todavía no ha publicado.'));
    }
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: posts.length,
      itemBuilder: (context, i) => PostCard.desdeMapa(posts[i],
        onAutorTap: () => abrirPerfil(context, usuario ?? posts[i]['usuario'])),
    );
  }
}
