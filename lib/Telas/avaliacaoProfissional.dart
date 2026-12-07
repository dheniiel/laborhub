import 'dart:io';
import 'package:flutter/material.dart';
import '../Repository/perfil_repository.dart';
import '../Model/avaliacao.dart';

import 'dart:convert';
import 'dart:ui';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../Model/usuarios.dart';
import '../Repository/profissional_repository.dart';
import '../Repository/sessao_repository.dart';
import '../Repository/solicitacao_repository.dart';
import 'login.dart';
import 'perfilProfissional.dart';
import 'editarPerfilProfissional.dart';
import 'historico_profissional.dart';
import 'agendamentos.dart';
import 'detalhesUsuario.dart';
import 'menuLateral.dart';
import 'avaliacaoProfissional.dart';




class Avaliacaoprofissional extends StatefulWidget {
  // final Route<void> Function() rotaHistorico;
  // final Route<void> Function() rotaAgendamentos;
  // final Future<void> Function() onEditarPerfil;
  // final Future<void> Function() onSair;
  final Usuarios usuario;

  const Avaliacaoprofissional({
    super.key,
    // required this.rotaHistorico,
    // required this.rotaAgendamentos,
    // required this.onEditarPerfil,
    // required this.onSair,
    required this.usuario
  });

  @override
  State<Avaliacaoprofissional> createState() => _AvaliacaoTelaState();
}

class _AvaliacaoTelaState extends State<Avaliacaoprofissional> {

  late final Future<List<Map<String, dynamic>>> _avaliacoes;
  final SessaoRepository _sessao = SessaoRepository();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Usuarios _usuario;
  @override
  void initState() {
    super.initState();
    _usuario = widget.usuario;
    _avaliacoes = PerfilRepository().listarMinhasAvaliacoes();
  }

  Route<void> _rotaHistorico() => MaterialPageRoute(
    builder: (context) => HistoricoProfissional(
      usuario: _usuario,
      servicos: const [],
      onConfiguracoes: _abrirEdicaoPerfil,
      onAgendamentos: () => Navigator.of(context).pushReplacement(_rotaAgendamentos()),
    ),
  );

  Route<void> _rotaAgendamentos() => MaterialPageRoute(
    builder: (context) => Agendamentos.profissional(
      usuario: _usuario,
      onHistorico: () => Navigator.of(context).pushReplacement(_rotaHistorico()),
    ),
  );
  //
  Future<void> _abrirEdicaoPerfil() async {
    final atualizado = await Navigator.of(context).push<Usuarios>(
      MaterialPageRoute(builder: (context) => EditarPerfilProfissional(usuario: _usuario)),
    );
    if (atualizado != null && mounted) {
      setState(() => _usuario = atualizado);
    }
  }

  Future<void> _sair() async {
    try {
      await _sessao.sair();
    } catch (_) {
      // Mesmo com erro local, volta ao login.
    }
    _voltarAoLogin(null);
  }

  void _voltarAoLogin(String? mensagem) {
    if (!mounted) return;
    final mensageiro = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Login()),
          (route) => false,
    );
    if (mensagem != null) {
      mensageiro.showSnackBar(SnackBar(content: Text(mensagem)));
    }
  }




  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: MenuLateral(
        onEditarPerfil: _abrirEdicaoPerfil,
        onSair: _sair,
      ),
      body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 16, 0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, size: 25),
                            color: Colors.black,
                            tooltip: 'Menu',
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.notifications, size: 25),
                            color: Colors.black,
                            tooltip: 'Notificações',
                            onPressed: () {
                              // Navegação para tela de notificações
                            },
                          ),
                          const SizedBox(width: 4),
                          _Avatar(
                            caminho: widget.usuario.usuarios_imagem,
                            raio: 23,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 55),

                    Text(
                      "Veja suas avaliações",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 30),

                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _avaliacoes,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError) {
                          return const Center(
                            child: Text('Não foi possível carregar suas avaliações.'),
                          );
                        }

                        final linhas = snapshot.data ?? const <Map<String, dynamic>>[];

                        if (linhas.isEmpty) {
                          return const Center(
                            child: Text('Você ainda não recebeu avaliações.'),
                          );
                        }

                        final resumo = linhas.first;
                        final media = double.tryParse('${resumo['media_avaliacoes']}');
                        final mediaFormatada =
                            media?.toStringAsFixed(2).replaceAll('.', ',') ?? '—';

                        final totalPessoas = int.tryParse('${resumo['total_pessoas']}') ?? 0;
                        final textoTotal = totalPessoas == 1
                            ? '1 pessoa avaliou'
                            : '$totalPessoas pessoas avaliaram';

                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '⭐ $mediaFormatada · $textoTotal',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 16),
                              for (final linha in linhas)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _cardComentario(Avaliacao.fromMap(linha)),
                                ),
                            ],
                          ),
                        );
                      },
                    ),


                  ],
                ),

              ),




            ),

          )
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 8, 24, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6),
            borderRadius: BorderRadius.circular(40),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.assignment_outlined),
                color: Colors.black,
                tooltip: 'Histórico',
                onPressed: () =>
                    Navigator.of(context).pushReplacement(_rotaHistorico()),
              ),
              IconButton(
                tooltip: 'Início',
                color: Colors.black,
                icon: const Icon(Icons.home_rounded),
                onPressed: () {
                  Navigator.of(context).popUntil((rota) => rota.isFirst);
                },
              ),
              IconButton(
                icon: const Icon(Icons.star_border_outlined),
                tooltip: 'Avaliações',
                isSelected: true,
                onPressed: () {},
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(48, 48),
                  shape: const CircleBorder(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.event_available_outlined),
                color: Colors.black,
                tooltip: 'Agendamentos',
                onPressed: () =>
                    Navigator.of(context).pushReplacement(_rotaAgendamentos()),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

Widget _cardComentario(Avaliacao avaliacao) {
  final caminhoImagem = avaliacao.avaliadorImagem.trim();
  ImageProvider? imagemAvaliador;

  if (caminhoImagem.startsWith('/data/user/')) {
    final arquivo = File(caminhoImagem);

    if (arquivo.existsSync()) {
      imagemAvaliador = FileImage(arquivo);
    }
  } else {
    final uri = Uri.tryParse(caminhoImagem);

    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      imagemAvaliador = NetworkImage(uri.toString());
    }
  }

  final data = DateTime.tryParse(avaliacao.data);
  final dataFormatada = data == null
      ? avaliacao.data
      : '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/${data.year}';

  final descricao = avaliacao.descricao?.trim() ?? '';

  return Card(
    margin: EdgeInsets.zero,
    color: Colors.white,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            foregroundImage: imagemAvaliador,
            onForegroundImageError: imagemAvaliador == null
                ? null
                : (erro, _) => debugPrint('[Comentários] Erro na foto: $erro'),
            child: const Icon(Icons.person_outline),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        avaliacao.avaliadorNome,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dataFormatada,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (var estrela = 1; estrela <= 5; estrela++)
                      Icon(
                        estrela <= avaliacao.nota
                            ? Icons.star
                            : Icons.star_border,
                        size: 16,
                        color: Colors.amber,
                      ),
                    const SizedBox(width: 6),
                    Text('${avaliacao.nota}/5'),
                  ],
                ),
                if (descricao.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(descricao),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}



class _Avatar extends StatelessWidget {

  final String caminho;
  final double raio;

  const _Avatar({required this.caminho, required this.raio});

  @override
  Widget build(BuildContext context) {
    // A foto é salva como caminho de arquivo no cadastro (EnderecoTela).
    final temFoto = caminho.isNotEmpty && File(caminho).existsSync();

    return CircleAvatar(
      radius: raio,
      backgroundColor: const Color(0xFFF4F4F4),
      backgroundImage: temFoto ? FileImage(File(caminho)) : null,
      child: temFoto
          ? null
          : Icon(
        Icons.person,
        size: raio * 1.4,
        color: const Color(0xFF3B82F6),
      ),
    );
  }
}