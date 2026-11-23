import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/feed_controller.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/post_card.dart';
import 'package:y/View/y_colors.dart';
import 'package:y/View/home.dart' show abrirPerfil;
import 'package:y/View/user_list.dart';
import 'package:y/Model/db.dart';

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
  late final Future<List<Map<String, dynamic>>> _likes = _perfil.then(
    (perfil) => _controller.postsConLike(perfil['userId'] as String),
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
    final privateLocked =
        perfil['private'] == true &&
        perfil['propio'] != true &&
        perfil['isFollowing'] != true;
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
              Text(
                perfil['nombre'],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                l10n.cantidadPosts(perfil['posts']),
                style: TextStyle(
                  fontSize: 13,
                  color: YColors.secundario(context),
                ),
              ),
            ],
          ),
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: _Cabecera(
                perfil: perfil,
                onFollowChanged: () async {
                  final count = await DB().countFollowers(
                    perfil['userId'] as String,
                  );
                  if (mounted) setState(() => perfil['seguidores'] = count);
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: YColors.divisor(context)),
                  ),
                ),
                child: TabBar(
                  labelColor: YColors.azul,
                  unselectedLabelColor: YColors.secundario(context),
                  indicatorColor: YColors.azul,
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: Colors.transparent,
                  labelStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  tabs: [
                    Tab(text: l10n.posts),
                    Tab(text: l10n.likes),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _PostsFuture(
                future: _posts,
                emptyMessage: privateLocked
                    ? l10n.privatePostsMessage
                    : l10n.emptyUserPosts,
                errorMessage: l10n.errorDesconocido,
              ),
              _PostsFuture(
                future: _likes,
                emptyMessage: privateLocked
                    ? l10n.privateLikesMessage
                    : l10n.emptyUserLikes,
                errorMessage: l10n.errorDesconocido,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner, foto, botón Seguir y datos del usuario.
class _Cabecera extends StatelessWidget {
  final Map<String, dynamic> perfil;
  final Future<void> Function()? onFollowChanged;

  const _Cabecera({required this.perfil, this.onFollowChanged});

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
                      colors: [
                        color.withValues(alpha: 0.45),
                        color,
                        Color.lerp(color, Colors.black, 0.25)!,
                      ],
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
                    child: perfil['propio'] == true
                        ? Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _PrivateSwitch(perfil: perfil),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: _FollowButton(
                              userId: perfil['userId'] as String,
                              following:
                                  perfil['isFollowing'] as bool? ?? false,
                              private: perfil['private'] as bool? ?? false,
                              requested: perfil['requested'] as bool? ?? false,
                              onChanged: onFollowChanged,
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
                decoration: BoxDecoration(
                  color: YColors.fondo(context),
                  shape: BoxShape.circle,
                ),
                child: Avatar(
                  nombre: perfil['nombre'],
                  color: color,
                  radio: 40,
                  imagenUrl: perfil['imagenUrl'],
                ),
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
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: YColors.texto(context),
                ),
              ),
              Text(
                '@${perfil['usuario']}',
                style: TextStyle(fontSize: 15, color: secundario),
              ),
              const SizedBox(height: 12),
              Text(
                perfil['bio'],
                style: TextStyle(fontSize: 15, color: YColors.texto(context)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 16,
                    color: secundario,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.seUnio(perfil['registro']),
                    style: TextStyle(fontSize: 15, color: secundario),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (perfil['private'] == true &&
                  perfil['propio'] != true &&
                  perfil['isFollowing'] != true)
                Text(l10n.privateLists)
              else
                Row(
                  children: [
                    _Contador(
                      numero: perfil['siguiendo'],
                      etiqueta: l10n.siguiendo,
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserListPage.following(userId: perfil['userId']),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    _Contador(
                      numero: perfil['seguidores'],
                      etiqueta: l10n.seguidores,
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserListPage.followers(userId: perfil['userId']),
                        ),
                      ),
                    ),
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
  final VoidCallback? onTap;

  const _Contador({required this.numero, required this.etiqueta, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$numero ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: YColors.texto(context),
              ),
            ),
            TextSpan(
              text: etiqueta,
              style: TextStyle(color: YColors.secundario(context)),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 15),
      ),
    );
  }
}

/// Interruptor "Cuenta privada" del perfil propio (#52).
class _PrivateSwitch extends StatefulWidget {
  final Map<String, dynamic> perfil;

  const _PrivateSwitch({required this.perfil});

  @override
  State<_PrivateSwitch> createState() => _PrivateSwitchState();
}

class _PrivateSwitchState extends State<_PrivateSwitch> {
  late bool _private = widget.perfil['private'] as bool? ?? false;
  bool _busy = false;

  Future<void> _cambiar(bool valor) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _private = valor;
    });
    try {
      await DB().setPrivateProfile(valor);
      widget.perfil['private'] = valor;
    } catch (error) {
      if (mounted) {
        setState(() => _private = !valor);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.followUpdateError(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: l10n.cuentaPrivadaDescripcion,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _private ? Icons.lock : Icons.lock_open,
            size: 18,
            color: YColors.secundario(context),
          ),
          const SizedBox(width: 6),
          Text(
            l10n.cuentaPrivada,
            style: TextStyle(fontSize: 15, color: YColors.texto(context)),
          ),
          Switch(
            value: _private,
            activeThumbColor: YColors.azul,
            onChanged: _busy ? null : _cambiar,
          ),
        ],
      ),
    );
  }
}

/// Botón Seguir / Siguiendo. Si el perfil es privado, en vez de seguir
/// envía una solicitud (Solicitar / Solicitado) (#52).
class _FollowButton extends StatefulWidget {
  final String userId;
  final bool following;
  final bool private;
  final bool requested;
  final Future<void> Function()? onChanged;

  const _FollowButton({
    required this.userId,
    required this.following,
    this.private = false,
    this.requested = false,
    this.onChanged,
  });

  @override
  State<_FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<_FollowButton> {
  late bool _following = widget.following;
  late bool _requested = widget.requested;
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final db = DB();
      if (_following) {
        _following = await db.toggleFollow(widget.userId);
      } else if (_requested) {
        await db.cancelFollowRequest(widget.userId);
        _requested = false;
      } else if (widget.private) {
        await db.sendFollowRequest(widget.userId);
        _requested = true;
      } else {
        _following = await db.toggleFollow(widget.userId);
      }
      if (mounted) setState(() {});
      await widget.onChanged?.call();
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.followUpdateError(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activo = _following || _requested;
    final String texto;
    if (_following) {
      texto = l10n.siguiendo;
    } else if (_requested) {
      texto = l10n.solicitado;
    } else if (widget.private) {
      texto = l10n.solicitar;
    } else {
      texto = l10n.seguir;
    }
    return ElevatedButton(
      onPressed: _busy ? null : _toggle,
      style: ElevatedButton.styleFrom(
        backgroundColor: activo ? YColors.fondo(context) : YColors.azul,
        foregroundColor: activo ? YColors.texto(context) : Colors.white,
        elevation: 0,
        side: activo ? BorderSide(color: YColors.divisor(context)) : null,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
      child: Text(texto),
    );
  }
}

class _PostsFuture extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> future;
  final String emptyMessage;
  final String errorMessage;

  const _PostsFuture({
    required this.future,
    required this.emptyMessage,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(errorMessage));
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) return Center(child: Text(emptyMessage));
          return _ListaPosts(posts: snapshot.data!);
        },
      );
}

class _ListaPosts extends StatelessWidget {
  final List<Map<String, dynamic>> posts;

  const _ListaPosts({required this.posts});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: posts.length,
      itemBuilder: (context, i) => PostCard.desdeMapa(
        posts[i],
        onAutorTap: () => abrirPerfil(context, posts[i]['usuario'] as String),
      ),
    );
  }
}
