import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:laborhub/Formularios/forms.dart';
import 'package:laborhub/Model/profissional.dart';
import 'package:laborhub/Model/solicitacaoProfissional.dart';
import '../Model/servico.dart';
import '../Model/pessoJuridica.dart';
import '../Model/pessoaFisica.dart';
import '../Model/usuarios.dart';
import '../Utils/validacao.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '../Repository/solicitacao_repository.dart';
import '../Repository/profissional_repository.dart';
import '../Model/avaliacao.dart';




class  DetalhesUsuario extends StatefulWidget{
  final Profissional profissional;

  const DetalhesUsuario({super.key, required this.profissional});


  @override
  State<DetalhesUsuario> createState() => _DetalhesUsuarioProfissional();


}


class _DetalhesUsuarioProfissional extends State<DetalhesUsuario> {

  final _formKey = GlobalKey<FormState>();
  final _servicos_data = TextEditingController();
  final _servicos_quantidade = TextEditingController();
  final _solicitacao_observacao = TextEditingController();

  Future<void> _enviarSolicitacao(int clienteId) async {
    if(!(_formKey.currentState?.validate() ?? false)) return;

    final textoData = _servicos_data.text.trim(); //transofmrando dateTime para String

    final partes = textoData.split('/');
    final dataServico = DateTime(
      int.parse(partes[2]),
      int.parse(partes[1]),
      int.parse(partes[0]),
    );

    final agora = DateTime.now();

  await SolicitacaoRepository().enviarSolicitacao(
      solicitacao_data: dataServico,
      solicitacao_data_atual: agora,
      solicitacao_quantidade: int.parse(_servicos_quantidade.text.trim()),
      solicitacao_observacao: _solicitacao_observacao.text.trim(),
      solicitacao_criada_em: agora,
      solicitacao_endereco_id: widget.profissional.profissional_endereco_id,
      solicitacao_usuarios_id: clienteId,
      servicos_id: widget.profissional.profissional_servicos_id,
  );


  }

  // Calendario para escolher serviço
  Future<void> _escolherDataServico() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final ultimaData = DateTime(hoje.year, hoje.month, hoje.day + 60);

    final dataEscolhida = await showDatePicker(
      context: context,
      initialDate: hoje,
      firstDate: hoje,
      lastDate: ultimaData,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Escolha a data do serviço',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      locale: const Locale('pt', 'BR'),
    );

    if (!mounted || dataEscolhida == null) return;

    final dia = dataEscolhida.day.toString().padLeft(2, '0');
    final mes = dataEscolhida.month.toString().padLeft(2, '0');
    _servicos_data.text = '$dia/$mes/${dataEscolhida.year}';
  }



  final _mascaraData = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  Widget _barraAvaliacao(
      int estrelas,
      int quantidade,
      int total,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$estrelas ${estrelas == 1 ? 'estrela' : 'estrelas'}',
            style: const TextStyle(
              fontSize: 9,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : quantidade / total,
                minHeight: 6,
                backgroundColor: const Color(0xFFD9D9D9),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF3B82F6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$quantidade',
            style: const TextStyle(
              fontSize: 9,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }




  @override
  Widget build(BuildContext context) {

    final profissional = widget.profissional;
    final caminho = profissional.profissional_imagem;
    final temFoto = caminho.isNotEmpty && File(caminho).existsSync();

    // TODO: implement build
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Perfil do Profissional',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'MontSerrat',
            fontSize: 20,
            color: Colors.black,
          ),
        ),

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Voltar',
          onPressed: (){
            Navigator.pop(context);
          },
        ),
      ),



      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 120,
                    height: 150,
                    color: const Color(0xFFF4F4F4),
                    alignment: Alignment.center,
                    child: temFoto
                        ? Image.file(
                      File(caminho),
                      width: 120,
                      height: 150,
                      fit: BoxFit.cover,
                    )
                        : const Icon(
                      Icons.person,
                      size: 60,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Texto do nome
                      Text(
                          widget.profissional.profissional_nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,

                        ),
                      ),

                      const SizedBox(height: 4),

                      // Campo de localização
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 17,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              "${widget.profissional.profissional_cidade} - ${widget.profissional.profissional_uf}",
                              style: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          )
                        ],
                      ),

                      const SizedBox(height: 4),

                      // Campo de telefone
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            size: 17,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              "${widget.profissional.profissional_telefone}",
                              style: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          )
                        ],
                      ),


                      const SizedBox(height: 4),

                      // Campo de email
                      Row(
                        children: [
                          const Icon(
                            Icons.mail,
                            size: 17,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              "${widget.profissional.profissional_email}",
                              style: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          )
                        ],
                      ),


                      const SizedBox(height: 4),

                      // Campo de email
                      Row(
                        children: [
                         Expanded(
                           child: Text.rich(
                             TextSpan(
                               children: [
                                 TextSpan(
                                   text: widget.profissional.profissional_servicos_nome,
                                   style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                                 ),

                                 TextSpan(
                                   text: " - ${widget.profissional.profissional_data}",
                                   style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                                 ),
                               ],
                               style: TextStyle(
                                 fontSize: 14,
                               )
                             ),
                           ),
                         )
                        ],
                      ),

                      const SizedBox(height: 6),

                      if(widget.profissional.profissional_tipo_cobranca == 'Negociar') ... [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Valor a negociar",
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  color: Color.fromARGB(1000, 34, 197, 94),
                                ),

                              ),
                            )
                          ],
                        ),

                      ] else ... [

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'R\$ ${profissional.profissional_preco.toStringAsFixed(2).replaceAll('.', ',')} - ${widget.profissional.profissional_tipo_cobranca}',
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 20,
                                  color: Color.fromARGB(1000, 34, 197, 94),
                                ),

                              ),
                            )
                          ],
                        ),
                      ],
                    ],
                  ),
                )
              ],

            ),

            const SizedBox(height: 20),

            // Row de descrição
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descrição',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                          "Profissional: ${widget.profissional.profissional_experiencia} - ${widget.profissional.profissional_observacao}",
                        textAlign: TextAlign.justify,
                        style: const TextStyle(
                          fontSize: 12,
                        ),

                      ),
                    ],
                  ),
                )
              ],

            ),

            const SizedBox(height: 20),

            // card de avaliacao
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFFF0F0F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // NOTA E ESTRELAS
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            widget.profissional.profissional_avaliacao
                                .toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              final nota =
                                  widget.profissional.profissional_avaliacao;

                              return Icon(
                                nota >= index + 1
                                    ? Icons.star
                                    : nota >= index + 0.5
                                    ? Icons.star_half
                                    : Icons.star_border,
                                color: const Color(0xFFFFC107),
                                size: 22,
                              );
                            }),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'de 5 estrelas',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: 1,
                      height: 80,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: const Color(0xFFEEEEEE),
                    ),

                    // QUANTIDADE POR NOTA
                    Expanded(
                      child: Column(
                        children: [
                          for (int estrela = 5; estrela >= 1; estrela--)
                            _barraAvaliacao(
                              estrela,
                              widget.profissional.avaliacoesPorEstrela[estrela - 1],
                              widget.profissional.profissional_total_avaliacoes,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Ver Comentario
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  _abrirComentarios(context, widget.profissional.profissional_usuarios_id);
                },
                child: const Text(
                  'Ver comentarios',
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Montserrat',
                    color: Color(0xFF3B82F6),
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFF3B82F6),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 160),




          ],
        ),
      ),

        bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsetsGeometry.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child:FilledButton(
                        onPressed: () async {
                          bool enviando = false;
                          final messenger = ScaffoldMessenger.of(context);
                          await showDialog<void>(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) {
                              return StatefulBuilder(
                                builder: (modalContext, setStateModal) {
                                  return PopScope(
                                    canPop: !enviando,
                                    child: Dialog(
                                      backgroundColor: Colors.white,
                                      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: SizedBox(
                                        width: 500,
                                        child: SingleChildScrollView(
                                          padding: const EdgeInsets.all(20),
                                          child: Form(
                                            key: _formKey,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Solicitação de Serviço',
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 30),

                                                const Text(
                                                  'Data para serviço',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),

                                                Forms(
                                                  controlador: _servicos_data,
                                                  tipagemValor: TextInputType.datetime,
                                                  rotulo: 'dd/mm/aaaa',
                                                  validador: Validacao.servicosData,
                                                  somenteLeitura: true,
                                                  icone: Icons.calendar_today_outlined,
                                                  onTap: _escolherDataServico,
                                                ),
                                                const SizedBox(height: 24),

                                                const Text(
                                                  'Quantidade de dias',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),

                                                Forms(
                                                  controlador: _servicos_quantidade,
                                                  tipagemValor: TextInputType.number,
                                                  rotulo: 'Quantidade de dias',
                                                  validador: Validacao.quantidade,
                                                ),
                                                const SizedBox(height: 24),

                                                const Text(
                                                  'Observação',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),

                                                Forms(
                                                  controlador: _solicitacao_observacao,
                                                  tipagemValor: TextInputType.multiline,
                                                  rotulo: 'Descreva um pouco da solicitação...',
                                                  maxLinha: 5,
                                                ),
                                                const SizedBox(height: 24),

                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    TextButton(
                                                      onPressed: enviando
                                                          ? null
                                                          : () {
                                                        Navigator.of(dialogContext).pop();
                                                      },
                                                      child: const Text('Cancelar'),
                                                    ),
                                                    const SizedBox(width: 12),

                                                    FilledButton(
                                                      onPressed: enviando
                                                          ? null
                                                          : () async {
                                                        if (!(_formKey.currentState
                                                            ?.validate() ??
                                                            false)) {
                                                          return;
                                                        }

                                                        setStateModal(() {
                                                          enviando = true;
                                                        });

                                                        try {
                                                          await _enviarSolicitacao(
                                                            widget.profissional
                                                                .profissional_usuarios_id,
                                                          );
                                                        } catch (erro) {
                                                          if (!modalContext.mounted) return;

                                                          setStateModal(() {
                                                            enviando = false;
                                                          });

                                                          messenger.showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Não foi possível enviar: $erro',
                                                              ),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                          return;
                                                        }

                                                        if (!dialogContext.mounted) return;

                                                        Navigator.of(dialogContext).pop();

                                                        messenger.showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                              'Solicitação de serviço enviada!',
                                                              style: TextStyle(
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                            ),
                                                            backgroundColor: Colors.green,

                                                          ),
                                                        );
                                                      },
                                                      style: FilledButton.styleFrom(
                                                        backgroundColor: const Color(0xFF3B82F6),
                                                        minimumSize: const Size(100, 40),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(5),
                                                        ),
                                                      ),
                                                      child: enviando
                                                          ? const SizedBox(
                                                        width: 20,
                                                        height: 20,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Color(0xFF3B82F6),
                                                        ),
                                                      )
                                                          : const Text('Enviar'),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          minimumSize: const Size(500, 35),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: const Text('Enviar solicitação'),
                      ),

                    ),
                  ],
                ),
            ),
        ),

    );
  }

  // Função para abrir a listagem de comentarios do profissiona
  void _abrirComentarios(BuildContext context, int profissionalId) {
    final futureAvaliacoes = ProfissionalRepository().
    listarAvaliacoes(profissionalId);

    var maioresNotas = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF4F2FC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.72,
          child: SafeArea(
            top: false,
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Comentários',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Fechar comentários',
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      // DropdownButton<bool>(
                      //   value: maioresNotas,
                      //   borderRadius: BorderRadius.circular(12),
                      //   // items: const [
                      //   //   DropdownMenuItem(
                      //   //     value: true,
                      //   //     child: Text('Maiores notas'),
                      //   //   ),
                      //   //   DropdownMenuItem(
                      //   //     value: false,
                      //   //     child: Text('Mais recentes'),
                      //   //   ),
                      //   // ],
                      //   onChanged: (valor) {
                      //     if (valor == null) return;
                      //     setModalState(() => maioresNotas = valor);
                      //   },
                      // ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: FutureBuilder<List<Avaliacao>>(
                          future: futureAvaliacoes,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (snapshot.hasError) {
                              debugPrint('Erro ao carregar avaliações: ${snapshot.error}');
                              return const Center(
                                child: Text(
                                  'Não foi possível carregar os comentários.',
                                ),
                              );
                            }

                            final avaliacoes = [...?snapshot.data];

                            if (avaliacoes.isEmpty) {
                              return const Center(
                                child: Text('Ainda não há avaliações.'),
                              );
                            }

                            avaliacoes.sort((a, b) {
                              if (maioresNotas) {
                                final porNota = b.nota.compareTo(a.nota);
                                if (porNota != 0) return porNota;
                              }

                              final porData = b.data.compareTo(a.data);
                              return porData == 0
                                  ? b.id.compareTo(a.id)
                                  : porData;
                            });

                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount: avaliacoes.length,
                              separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                              itemBuilder: (context, index) =>
                                  _cardComentario(avaliacoes[index]),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }


  // Estilização para cards dos comentarios listados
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





}