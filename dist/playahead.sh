#!/usr/bin/env bash
# ============================================================
# VOCÊ ESTÁ LENDO UM ARQUIVO. NADA FOI INSTALADO AINDA.
#
# Se esta tela apareceu depois de um comando `less`, é o
# `less` que está mostrando o arquivo para você conferir.
#
#   seta para baixo, seta para cima    rolam uma linha
#   Espaço                             rola uma tela
#   q                                  sai e volta para o terminal
#
# Para instalar, aperte q e rode o próximo comando do tutorial.
# ============================================================
# PLAY AHEAD INSTALLER
# Menu de instaladores
# https://playahead.com.br
#
# Versão: 0.1.1
# Build:  2026-12-10T18:16:25Z
# Fonte:  https://github.com/play-ahead/playahead-installer
#
# Licença MIT. Consulte o arquivo LICENSE.
#
# AVISO
# Este script altera a configuração do servidor onde é executado:
# instala pacotes, cria containers, volumes e regras de rede.
# Execute apenas em servidor dedicado a esta finalidade e do qual
# você tenha cópia de segurança.
#
# O software é fornecido "como está", sem garantia de qualquer
# espécie. A Play Ahead não se responsabiliza por perda de dados,
# indisponibilidade ou danos decorrentes do uso.
#
# Leia o código antes de executar.
# ============================================================
#
# ARQUIVO GERADO POR build.sh. NÃO EDITE AQUI.
# O código-fonte é modular e vive em lib/*.sh, em https://github.com/play-ahead/playahead-installer
# ============================================================

set -euo pipefail

# ============================================================
# lib/ui.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/ui.sh
# Cores, mensagens, perguntas e esperas.
#
# Esta é uma biblioteca: carregar o arquivo não executa nada,
# só define funções. Quem liga as cores é ui_init, chamada pelo
# orquestrador depois do parse das flags.
#
# Depois do build.sh este arquivo vira um trecho do
# dist/mautic7.sh e passa a dividir o escopo global com as
# outras libs. Daí duas regras que valem para o arquivo todo:
#
#   1. Todo nome público leva prefixo ui_ ou PA_.
#   2. Nada de `return` fora de função e nada de `readonly` no
#      topo. Num arquivo concatenado isso deixa de ser código
#      de biblioteca e vira código de script, onde `return`
#      é erro de sintaxe.
#
# Toda mensagem passa por ui_linha. Quando o log de execução
# for decidido, é o único ponto que precisa mudar.
# ============================================================

# ============================================================
# TEMA
#
# A cara do instalador está toda neste bloco: o logo, as cores, os
# símbolos, a moldura e o formato dos títulos. Trocar o visual é
# mexer só aqui. O resto do arquivo desenha a tela a partir destas
# variáveis, e nenhuma outra lib escolhe cor ou caractere.
#
# Há outros dois temas prontos em docs/visual/, cada um com este
# mesmo bloco preenchido de outro jeito. Para trocar, copie o bloco
# de lá por cima deste, do "TEMA" ao "FIM DO TEMA", e rode
# ./build.sh. Para ver um tema na tela sem instalar nada:
#
#     bash docs/visual/previa.sh docs/visual/tema-1-marca-na-moldura.sh
#
# Tema em uso: 2, letras em bloco entre duas linhas.
# ============================================================

# O logo, como aparece na tela. Está escrito com os mesmos caracteres
# que vão para o terminal, para quem lê este arquivo antes de rodar
# ver o desenho, e não uma lista de códigos.
PA_TEMA_LOGO=(
	'█▀█ █   █▀█ █ █   █▀█ █ █ █▀▀ █▀█ █▀▄'
	'█▀▀ █   █▀█ ▀█▀   █▀█ █▀█ █▀▀ █▀█ █ █'
	'▀   ▀▀▀ ▀ ▀  ▀    ▀ ▀ ▀ ▀ ▀▀▀ ▀ ▀ ▀▀'
)

# O nome por extenso, para o tema em que o logo é um desenho e o nome
# precisa vir escrito ao lado. Aqui o logo já é o nome.
PA_TEMA_NOME=""

# Como o logo é apresentado:
#   linhas   entre uma linha em cima e outra embaixo
#   caixa    dentro de uma moldura fechada, com o nome ao lado
#   barra    com uma barra vertical à esquerda
PA_TEMA_CABECALHO="linhas"

# O quadro final, com o endereço e as senhas: "linhas" ou "caixa".
PA_TEMA_QUADRO="linhas"

# Largura do que é desenhado, sem a margem. Com a margem e as bordas
# cabe nas 80 colunas de um terminal padrão.
PA_TEMA_LARGURA=68

# Margens, em colunas: onde começam as linhas e as molduras, os
# títulos, e o que acontece dentro de cada etapa. O detalhe de cada
# coisa fica duas colunas depois.
PA_TEMA_MARGEM_MOLDURA=2
PA_TEMA_MARGEM_TITULO=3
PA_TEMA_MARGEM_ITEM=3

# Título de etapa. {n} é o número da etapa e {t} o total. O que vem
# antes do título sai na cor da marca; o que vem depois, apagado. O
# teste fixo lê estas duas linhas para conferir o contador.
PA_TEMA_ETAPA_ANTES="[{n}/{t}] "
PA_TEMA_ETAPA_DEPOIS=""

# 1 para passar uma linha embaixo do título de etapa.
PA_TEMA_ETAPA_LINHA=0

# Título sem número: o que vem antes dele, e se leva linha embaixo.
PA_TEMA_SECAO_ANTES=""
PA_TEMA_SECAO_LINHA=1

# Lista do menu: o número de cada item ({n}), e se a lista fecha com
# outra linha.
PA_TEMA_LISTA_NUMERO="{n}"
PA_TEMA_LISTA_FECHA=1

# Símbolos: o passo em andamento, os três resultados, e a marca do
# que veio da pessoa na tela de confirmação.
PA_TEMA_SIMBOLO_PASSO="›"
PA_TEMA_SIMBOLO_OK="✓"
PA_TEMA_SIMBOLO_AVISO="!"
PA_TEMA_SIMBOLO_ERRO="✗"
PA_TEMA_SIMBOLO_INFORMADO=">"

# Peças das linhas e da moldura. Os cantos na ordem: de cima à
# esquerda, de cima à direita, de baixo à esquerda, de baixo à
# direita.
PA_TEMA_TRACO="─"
PA_TEMA_LADO="│"
PA_TEMA_CANTOS=("┌" "┐" "└" "┘")
PA_TEMA_BARRA="▌"

# Cores, em códigos ANSI: o que vai entre "ESC[" e "m". São poucas de
# propósito. A da marca fica só na identidade: o logo, as linhas do
# cabeçalho, o contador de etapas e os números do menu. Verde,
# amarelo e vermelho dizem o resultado de cada passo, e mais nada. O
# resto é texto normal, em negrito ou apagado.
#
# A cor da marca e o cinza do texto apagado só existem na paleta de
# 256 cores. Terminal que não a anuncia recebe as "BASICA", das 8
# cores. Sem terminal, ou com NO_COLOR, não sai cor nenhuma.
PA_TEMA_COR_MARCA="38;5;135"
PA_TEMA_COR_MARCA_BASICA="0;35"
PA_TEMA_COR_FRACA="38;5;245"
PA_TEMA_COR_FRACA_BASICA="0;90"
PA_TEMA_COR_OK="0;32"
PA_TEMA_COR_AVISO="0;33"
PA_TEMA_COR_ERRO="1;31"
PA_TEMA_COR_DESTAQUE="1"

# ============================================================
# FIM DO TEMA
# ============================================================

# ------------------------------------------------------------
# Estado
# ------------------------------------------------------------

# Preenchidas por ui_init, a partir das cores do tema. Vazias por
# padrão para que o arquivo funcione mesmo se alguém esquecer de
# inicializar, e para a saída sem terminal não levar código nenhum.
PA_COR_RESET=""
PA_COR_MARCA=""
PA_COR_OK=""
PA_COR_AVISO=""
PA_COR_ERRO=""
PA_COR_FRACA=""
PA_COR_DESTAQUE=""

# 1 quando dá para perguntar: --yes ausente e stdin é terminal.
PA_INTERATIVO=0

# O que o cabeçalho diz embaixo do logo, no lugar do nome da
# ferramenta. Só o menu preenche. Nasce vazia aqui, e não só no menu,
# para um valor herdado do ambiente de quem roda nunca chegar ao
# cabeçalho de um instalador: é ele que diz ao suporte qual instalador
# rodou.
PA_TITULO=""

# Modo do terminal, guardado pelo ui_init e devolvido no EXIT.
PA_TERMINAL_MODO=""

# Contador de etapas. Cada instalador diz o total com ui_etapas, e
# cada ui_etapa avança um. Com o total em zero, que é o caso do menu,
# ui_etapa vira um título sem número.
PA_UI_ETAPAS_TOTAL=0
PA_UI_ETAPA_N=0

# As margens do tema, já em espaços, e a largura das linhas. Quem
# preenche é ui_tema_aplicar.
PA_UI_M_MOLDURA=""
PA_UI_M_TITULO=""
PA_UI_M_ITEM=""
PA_UI_M_DETALHE=""
PA_UI_LARGURA_LINHA=0

# ui_tema_aplicar
#
# Calcula o que é derivado do tema. Roda quando este arquivo é
# carregado e de novo no ui_init, para valer também quando um tema é
# carregado por cima deste, como faz o docs/visual/previa.sh.
ui_tema_aplicar() {
	printf -v PA_UI_M_MOLDURA '%*s' "$PA_TEMA_MARGEM_MOLDURA" ''
	printf -v PA_UI_M_TITULO '%*s' "$PA_TEMA_MARGEM_TITULO" ''
	printf -v PA_UI_M_ITEM '%*s' "$PA_TEMA_MARGEM_ITEM" ''
	printf -v PA_UI_M_DETALHE '%*s' "$((PA_TEMA_MARGEM_ITEM + 2))" ''

	# As linhas que separam as etapas fecham na mesma coluna do
	# cabeçalho. Na caixa isso inclui as duas bordas.
	PA_UI_LARGURA_LINHA="$PA_TEMA_LARGURA"
	if [[ "$PA_TEMA_CABECALHO" == "caixa" ]]; then
		PA_UI_LARGURA_LINHA=$((PA_TEMA_LARGURA + 2))
	fi
}

ui_tema_aplicar

# Coluna onde os valores do resumo começam, em caracteres.
PA_RESUMO_COLUNA=20

# ------------------------------------------------------------
# Inicialização
# ------------------------------------------------------------

# ui_init [nao_interativo]
#
# Liga cores quando a saída é um terminal, respeitando a
# convenção NO_COLOR (https://no-color.org).
#
# O modo interativo cai sozinho quando stdin não é terminal.
# Sem isso, um `curl | bash` (que o tutorial desaconselha mas
# que alguém vai tentar) leria EOF em cada pergunta e adotaria
# todos os defaults em silêncio.
ui_init() {
	local nao_interativo="${1:-0}"

	ui_tema_aplicar

	if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-dumb}" != "dumb" ]]; then
		local esc=$'\033['
		PA_COR_RESET="${esc}0m"
		PA_COR_OK="${esc}${PA_TEMA_COR_OK}m"
		PA_COR_AVISO="${esc}${PA_TEMA_COR_AVISO}m"
		PA_COR_ERRO="${esc}${PA_TEMA_COR_ERRO}m"
		PA_COR_DESTAQUE="${esc}${PA_TEMA_COR_DESTAQUE}m"

		# A cor da marca só existe na paleta de 256 cores. Terminal
		# que não a anuncia recebe a das 8 cores básicas.
		if [[ "${TERM}" == *256color* ]]; then
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA}m"
		else
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA_BASICA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA_BASICA}m"
		fi
	fi

	if [[ "$nao_interativo" == "1" ]]; then
		PA_INTERATIVO=0
	elif [[ -t 0 ]]; then
		PA_INTERATIVO=1
	else
		PA_INTERATIVO=0
	fi

	# Guarda o modo do terminal e promete devolvê-lo.
	#
	# O ui_descartar_entrada troca o modo por alguns
	# milissegundos e devolve em seguida. O trap cobre a morte
	# dentro dessa janela: um Ctrl-C ali deixaria o terminal sem
	# edição de linha depois de o script sair, e a pessoa não
	# teria como saber por que o Backspace parou de funcionar.
	if ui_interativo; then
		PA_TERMINAL_MODO="$(stty -g 2>/dev/null || true)"
		[[ -n "$PA_TERMINAL_MODO" ]] &&
			trap ui_restaurar_terminal EXIT
	fi
}

# ------------------------------------------------------------
# Ctrl-C
# ------------------------------------------------------------

# Etapa em andamento, guardada por ui_passo e ui_secao, e o que o
# tratador do Ctrl-C precisa saber para dizer algo útil.
PA_UI_ETAPA=""
PA_UI_ALTEROU=0
PA_UI_DICA_INTERRUPCAO=()
PA_UI_FD_TELA=1

# ui_tratar_interrupcao <linhas da dica...>
#
# Cada instalador chama depois do ui_init, com a dica do que fazer
# para continuar. O menu não chama: o filho que ele roda morre com
# 130, e o menu já mostra "interrompido" e volta para a lista.
#
# Até 2026-10-22 o Ctrl-C matava o instalador sem imprimir nada:
# medido num pty, a tela terminava no "^C". A pessoa não sabia em
# que etapa tinha parado, nem se rodar de novo era seguro.
ui_tratar_interrupcao() {
	PA_UI_DICA_INTERRUPCAO=("$@")

	# Cópia da saída de agora, que é a tela. Ver ui_mensagem_interrupcao.
	exec {PA_UI_FD_TELA}>&1

	trap ui_ao_interromper INT
}

# ui_marcar_alteracao
#
# Chamada pelo instalador quando começa a mexer na máquina. Antes
# disso, o Ctrl-C pode dizer que nada foi alterado.
ui_marcar_alteracao() {
	PA_UI_ALTEROU=1
}

# ui_ao_interromper
#
# Sai com 130, o código de quem morre por SIGINT, para o menu
# continuar reconhecendo a interrupção. O trap de EXIT do ui_init
# roda em seguida e devolve o terminal.
ui_ao_interromper() {
	trap - INT
	ui_mensagem_interrupcao >&"$PA_UI_FD_TELA" 2>&1
	exit 130
}

# ui_mensagem_interrupcao
#
# Escrita sempre na cópia da saída guardada por
# ui_tratar_interrupcao, e não na saída do momento. O trap roda
# com os redirecionamentos do comando interrompido ainda ativos:
# medido em 2026-10-22, o Ctrl-C caiu dentro do ui_aguardar_ate,
# que roda a checagem com >/dev/null, e a mensagem inteira foi
# para o /dev/null. A tela terminava no "^C", com saída 130.
ui_mensagem_interrupcao() {
	ui_vazio
	ui_erro "Interrompido (Ctrl-C)${PA_UI_ETAPA:+ em: ${PA_UI_ETAPA}}"

	if [[ "$PA_UI_ALTEROU" -eq 0 ]]; then
		ui_detalhe "Nada foi alterado nesta máquina ainda."
		ui_detalhe "Rode de novo quando quiser."
	else
		ui_detalhe "Nada foi desfeito: o que já foi feito continua aí."
		local linha
		for linha in "${PA_UI_DICA_INTERRUPCAO[@]}"; do
			ui_detalhe "$linha"
		done
	fi
	ui_vazio
}

# ui_restaurar_terminal
#
# Devolve o modo salvo pelo ui_init. Roda no EXIT, e por isso
# não imprime nada: no caminho de erro a mensagem útil já foi
# impressa pelo ui_fatal, e ruído depois dela atrapalha.
ui_restaurar_terminal() {
	[[ -n "${PA_TERMINAL_MODO:-}" ]] || return 0
	stty "$PA_TERMINAL_MODO" 2>/dev/null || true
	return 0
}

# ui_interativo
#
# Verdadeiro quando ainda dá para perguntar alguma coisa.
ui_interativo() {
	[[ "$PA_INTERATIVO" == "1" ]]
}

# ------------------------------------------------------------
# Primitiva de saída
# ------------------------------------------------------------

# ui_linha <texto...>
#
# Único ponto de escrita do módulo.
#
# Só o ui_fatal vai para stderr. Todo o resto fica no stdout,
# inclusive ui_aviso e ui_erro.
#
# A razão é ordem. Aviso e erro quase sempre vêm seguidos de
# ui_info e ui_detalhe explicando o que aconteceu, e separar os
# dois fluxos faz as linhas trocarem de lugar assim que a saída é
# redirecionada para um arquivo: a linha mais importante aparece
# no meio da explicação dela mesma.
#
# Visto duas vezes. Primeiro na tabela de detecção do Traefik,
# onde o aviso aparecia depois dos próprios detalhes, o que moveu
# ui_aviso para o stdout. Depois na verificação de roteamento, com
# ui_erro, o que fechou a regra.
#
# O ui_fatal é a exceção porque o bloco dele é inteiro no stderr,
# cabeçalho e ajuda juntos, então não se parte.
ui_linha() {
	printf '%s\n' "$*"
}

ui_linha_erro() {
	printf '%s\n' "$*" >&2
}

# ------------------------------------------------------------
# Mensagens
# ------------------------------------------------------------

# As margens vêm do tema. O que acontece dentro de uma etapa começa
# sempre na mesma coluna, e o detalhe de cada coisa duas colunas
# depois. Assim a marca de resultado fica sempre no mesmo lugar, e o
# texto dela alinha com o detalhe de baixo.

ui_info() {
	ui_linha "${PA_UI_M_ITEM}$*"
}

# ui_passo <texto...>
#
# O que o instalador está fazendo agora, dentro de uma etapa.
ui_passo() {
	PA_UI_ETAPA="$*"
	ui_linha "${PA_UI_M_ITEM}${PA_COR_MARCA}${PA_TEMA_SIMBOLO_PASSO}${PA_COR_RESET} ${PA_COR_DESTAQUE}$*${PA_COR_RESET}"
}

ui_ok() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_OK}${PA_TEMA_SIMBOLO_OK}${PA_COR_RESET} $*"
}

ui_aviso() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_AVISO}${PA_TEMA_SIMBOLO_AVISO}${PA_COR_RESET} $*"
}

# ui_erro <texto...>
#
# Diagnóstico que NÃO encerra o script, e por isso vai no stdout,
# junto com as linhas de ui_info e ui_detalhe que o explicam.
#
# Isso corrige um defeito de ordem: com a mensagem no stderr e a
# explicação no stdout, quem redireciona a saída para arquivo
# recebe os dois blocos embaralhados, e a linha mais importante
# aparece no meio da explicação dela mesma. Foi visto ao testar a
# verificacao de roteamento.
#
# A regra passou a ser simples: só o ui_fatal escreve no stderr,
# porque só ele encerra o script.
ui_erro() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} $*"
}

# ui_detalhe <texto...>
#
# Informação secundária: caminho de arquivo, valor detectado,
# comando sugerido. Recuada e apagada de propósito, para não
# competir com a mensagem principal.
ui_detalhe() {
	ui_linha "${PA_UI_M_DETALHE}${PA_COR_FRACA}$*${PA_COR_RESET}"
}

ui_vazio() {
	ui_linha ""
}

# ui_repetir <caractere> <vezes>
ui_repetir() {
	local preenchido
	printf -v preenchido '%*s' "$2" ''
	printf '%s' "${preenchido// /$1}"
}

ui_separador() {
	ui_linha "${PA_UI_M_MOLDURA}${PA_COR_FRACA}$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")${PA_COR_RESET}"
}

# ui_numeros <formato> <n> [total]
#
# Troca {n} e {t} de um formato do tema pelos números.
ui_numeros() {
	local texto="$1"
	texto="${texto//\{n\}/$2}"
	texto="${texto//\{t\}/${3:-}}"
	printf '%s' "$texto"
}

# ui_secao <titulo>
#
# Título sem número, para o que acontece dentro de uma etapa ou fora
# da contagem: o que foi encontrado no Traefik, uma instalação que já
# existia.
ui_secao() {
	PA_UI_ETAPA="$1"
	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${PA_TEMA_SECAO_ANTES}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}"
	if [[ "$PA_TEMA_SECAO_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ui_etapas <total>
#
# Diz quantas etapas este instalador tem e zera a contagem. O total
# é do caminho inteiro: uma etapa que não tem nada a fazer ainda
# aparece, dizendo isso, para o contador nunca pular número.
ui_etapas() {
	PA_UI_ETAPAS_TOTAL="$1"
	PA_UI_ETAPA_N=0
}

# ui_etapa <titulo>
#
# Título de etapa, com o contador no formato do tema.
ui_etapa() {
	if [[ "$PA_UI_ETAPAS_TOTAL" -eq 0 ]]; then
		ui_secao "$1"
		return 0
	fi

	PA_UI_ETAPA_N=$((PA_UI_ETAPA_N + 1))
	PA_UI_ETAPA="$1"

	local antes depois
	antes="$(ui_numeros "$PA_TEMA_ETAPA_ANTES" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"
	depois="$(ui_numeros "$PA_TEMA_ETAPA_DEPOIS" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"

	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${antes}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}${PA_COR_FRACA}${depois}${PA_COR_RESET}"
	if [[ "$PA_TEMA_ETAPA_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ------------------------------------------------------------
# Resumo
# ------------------------------------------------------------

# ui_largura <texto>
#
# Largura de exibição em caracteres.
#
# Nem `${#texto}` nem o `%-16s` do printf servem: os dois contam
# bytes quando o locale não é UTF-8, e daí todo rótulo acentuado
# desloca a coluna. Em vez de depender do locale da máquina, conta
# removendo os bytes de continuação do UTF-8, os que começam com
# 10xxxxxx, na faixa 0x80 a 0xBF.
ui_largura() {
	LC_ALL=C printf '%s' "$1" | LC_ALL=C tr -d '\200-\277' | LC_ALL=C wc -c
}

# ui_resumo <titulo> [<rotulo> <valor> <origem>]...
#
# A tela de confirmação antes de começar. Existe por dois
# motivos, e os dois são de gente, não de código: pegar domínio
# digitado errado antes de o Let's Encrypt falhar, e dar um
# momento de narrar, no vídeo, o que vai acontecer.
#
# A <origem> de cada linha é uma destas três:
#
#   informado   veio da pessoa, digitado ou por flag
#   detectado   lido desta máquina
#   padrao      valor que o script traz de fábrica
#
# Só o "informado" recebe marca na tela, e a razão vem do teste
# de 2026-09-30: o resumo mostrou um e-mail errado, fruto de
# colagem, e passou batido no meio de dez linhas todas com o
# mesmo peso visual. Detectado e padrão a pessoa não tem como
# conferir; informado é o único grupo em que ela é a fonte, e
# portanto o único em que ela pode achar o erro.
#
# A marca é um caractere, e não só cor, porque cor não existe com
# NO_COLOR nem quando a saída vai para arquivo.
ui_resumo() {
	local titulo="$1"
	shift

	ui_etapa "$titulo"

	local rotulo valor origem preenchimento marca cor reset
	local tem_informado=0

	while [[ "$#" -ge 3 ]]; do
		rotulo="$1"
		valor="${2//[[:cntrl:]]/}"
		origem="$3"
		shift 3

		preenchimento=$((PA_RESUMO_COLUNA - $(ui_largura "$rotulo")))
		[[ "$preenchimento" -lt 1 ]] && preenchimento=1

		if [[ "$origem" == "informado" ]]; then
			marca="${PA_TEMA_SIMBOLO_INFORMADO} "
			cor="$PA_COR_DESTAQUE"
			reset="$PA_COR_RESET"
			tem_informado=1
		else
			marca="  "
			cor=""
			reset=""
		fi

		printf '%s%s%s%*s%s%s%s\n' \
			"$PA_UI_M_ITEM" "$marca" "$rotulo" "$preenchimento" "" \
			"$cor" "$valor" "$reset"
	done

	# Sobra de argumento é erro de programação, não de quem roda:
	# alguém passou um par onde o formato pede trio. Falhar alto
	# aqui é melhor que imprimir um resumo incompleto na tela em
	# que a pessoa vai confiar para decidir.
	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_resumo recebeu $# argumento(s) sobrando (erro interno)."
	fi

	if [[ "$tem_informado" -eq 1 ]]; then
		ui_vazio
		ui_detalhe "${PA_TEMA_SIMBOLO_INFORMADO} veio de você. Confira estes com atenção."
	fi

	ui_vazio
}

# ui_confirmar_resumo
#
# Pergunta se pode começar, depois do resumo.
#
# O resumo é impresso sempre, inclusive com --yes: ele vale como
# registro do que foi decidido naquela execução. A pergunta é que
# não aparece no modo automático.
ui_confirmar_resumo() {
	ui_interativo || return 0

	if ui_confirmar "Posso começar?" 1; then
		return 0
	fi

	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio
	exit 0
}

# ------------------------------------------------------------
# Falha
# ------------------------------------------------------------

# ui_fatal <mensagem> [linha_de_ajuda...]
#
# Encerra com código 1. As linhas seguintes à mensagem são
# impressas como detalhe: é onde entra o "como resolver".
#
# Nunca chamar dentro de $( ). Numa substituição de comando o
# exit encerra apenas o subshell e o script segue como se nada
# tivesse acontecido. É por isso que ui_perguntar devolve o
# valor por nameref em vez de imprimir no stdout.
ui_fatal() {
	local mensagem="$1"
	shift

	# Tudo no stderr, inclusive o cabecalho: aqui o bloco inteiro
	# e o erro final, e parti-lo entre dois fluxos embaralha a
	# mensagem com a ajuda dela.
	ui_linha_erro ""
	ui_linha_erro "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} ${mensagem}"

	local ajuda
	for ajuda in "$@"; do
		ui_linha_erro "${PA_UI_M_DETALHE}${PA_COR_FRACA}${ajuda}${PA_COR_RESET}"
	done

	ui_linha_erro ""
	exit 1
}

# ------------------------------------------------------------
# Cabeçalho
# ------------------------------------------------------------

# ui_aviso_legal <margem>
#
# O aviso que o CLAUDE.md exige em toda execução. Em texto corrido,
# fora de qualquer moldura: é para ser lido, e moldura em volta de
# parágrafo atrapalha.
ui_aviso_legal() {
	local m="$1"

	ui_linha "${m}${PA_COR_AVISO}AVISO${PA_COR_RESET}"
	ui_linha "${m}Este script altera a configuração do servidor onde é executado:"
	ui_linha "${m}instala pacotes, cria containers, volumes e regras de rede."
	ui_linha "${m}Execute apenas em servidor dedicado a esta finalidade e do qual"
	ui_linha "${m}você tenha cópia de segurança."
	ui_vazio
	ui_linha "${m}O software é fornecido \"como está\", sem garantia de qualquer"
	ui_linha "${m}espécie. A Play Ahead não se responsabiliza por perda de dados,"
	ui_linha "${m}indisponibilidade ou danos decorrentes do uso."
	ui_vazio
	ui_linha "${m}Leia o código antes de executar."
}

# ui_cabecalho
#
# O logo, o que este arquivo instala, a versão, o site, a licença e o
# aviso. Imprime e faz uma pausa curta, sem pedir confirmação
# digitada: "digite concordo" travaria a instalação automatizada e
# atrapalharia a gravação do vídeo.
#
# O nome da empresa e o CNPJ não aparecem aqui, por decisão do Fabio
# em 2026-11-12. O titular da licença está no arquivo LICENSE, que é
# onde a licença MIT o exige.
#
# São três jeitos de apresentar o logo, e quem escolhe é o tema, em
# PA_TEMA_CABECALHO.
ui_cabecalho() {
	# PA_TITULO só existe no menu, que não é de ferramenta nenhuma.
	local ferramenta="${PA_TITULO:-${PA_FERRAMENTA:-Instalador}}"
	local versao="versão ${PA_VERSAO:-dev}"
	local site="playahead.com.br"
	local licenca="Licença MIT. Consulte o arquivo LICENSE."

	local margem="$PA_UI_M_TITULO"
	local traco i texto

	ui_vazio

	case "$PA_TEMA_CABECALHO" in
		caixa)
			margem="$PA_UI_M_MOLDURA"

			# Ao lado do desenho: o nome por extenso, o que este
			# arquivo instala e a versão, encostados na última linha
			# do logo.
			local ao_lado=() estilo=()
			if [[ -n "$PA_TEMA_NOME" ]]; then
				ao_lado+=("$PA_TEMA_NOME")
				estilo+=("$PA_COR_DESTAQUE")
			fi
			ao_lado+=("$ferramenta" "$versao")
			estilo+=("" "$PA_COR_FRACA")

			local coluna=0 largura
			for i in "${!PA_TEMA_LOGO[@]}"; do
				largura="$(ui_largura "${PA_TEMA_LOGO[i]}")"
				[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
			done
			coluna=$((coluna + 5))

			local altura="${#PA_TEMA_LOGO[@]}"
			[[ "${#ao_lado[@]}" -gt "$altura" ]] && altura="${#ao_lado[@]}"
			local desce=$((altura - ${#ao_lado[@]}))

			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""

			local desenho lado cor espaco pintado
			for ((i = 0; i < altura; i++)); do
				desenho="${PA_TEMA_LOGO[i]:-}"
				lado=""
				cor=""
				if [[ "$i" -ge "$desce" ]]; then
					lado="${ao_lado[i - desce]}"
					cor="${estilo[i - desce]}"
				fi

				espaco=$((coluna - $(ui_largura "$desenho")))
				printf -v texto '%s%*s%s' "$desenho" "$espaco" '' "$lado"
				printf -v pintado '%s%s%s%*s%s%s%s' \
					"$PA_COR_MARCA" "$desenho" "$PA_COR_RESET" "$espaco" '' \
					"$cor" "$lado" "$PA_COR_RESET"
				ui_moldura_linha "$PA_TEMA_LARGURA" 1 "$texto" "$pintado"
			done

			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
			ui_vazio
			ui_linha "${margem}${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		barra)
			margem="${PA_UI_M_MOLDURA}  "
			local barra="${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_BARRA}${PA_COR_RESET}"

			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${barra} ${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_linha "$barra"
			ui_linha "${barra} ${PA_COR_DESTAQUE}${ferramenta}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${versao}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		*)
			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_vazio
			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_vazio

			# O que este arquivo instala à esquerda, a versão à
			# direita. A versão termina antes do fim da linha o mesmo
			# tanto que o texto começa depois do começo dela.
			local sobra
			sobra=$((PA_TEMA_LARGURA - 2 * (PA_TEMA_MARGEM_TITULO - PA_TEMA_MARGEM_MOLDURA)))
			sobra=$((sobra - $(ui_largura "$ferramenta") - $(ui_largura "$versao")))
			[[ "$sobra" -lt 2 ]] && sobra=2
			printf -v texto '%s%s%s%*s%s%s%s' \
				"$PA_COR_DESTAQUE" "$ferramenta" "$PA_COR_RESET" "$sobra" '' \
				"$PA_COR_FRACA" "$versao" "$PA_COR_RESET"
			ui_linha "${margem}${texto}"

			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${site}   ${licenca}${PA_COR_RESET}"
			;;
	esac

	ui_vazio
	ui_aviso_legal "$margem"
	ui_vazio

	sleep 3
}

# ------------------------------------------------------------
# Perguntas
#
# Todas devolvem o valor por nameref, não pelo stdout. Assim a
# função roda no mesmo shell e ui_fatal consegue encerrar o
# script de verdade quando falta dado no modo --yes.
# ------------------------------------------------------------

# ui_descartar_entrada
#
# Joga fora o que estiver esperando no stdin.
#
# Existe por causa de colagem. No teste de 2026-09-30 a pessoa
# colou texto numa pergunta, a quebra de linha do começo da
# colagem foi lida como resposta vazia, e a sobra ficou na fila
# do terminal esperando a próxima leitura. Resultado: a resposta
# seguinte nasceu grudada na sobra, e o e-mail do admin foi
# gravado como o domínio mais o e-mail, numa string só.
#
# Descartar antes de cada pergunta é a única defesa que funciona
# aqui, porque quem digita não vê o que ficou na fila. O custo é
# que colar as várias respostas de uma vez deixa de funcionar, e
# esse custo é desejado: era exatamente o que produzia a resposta
# errada em silencio.
#
# Precisa passar o terminal para modo não canônico, e isso não é
# preciosismo: foi medido. Em modo canônico, que é o normal, a
# linha só fica disponível para leitura depois do Enter. Uma
# sobra de colagem sem Enter no fim fica parada no buffer do
# terminal, onde `read -t 0` não a vê, e o descarte não descarta
# nada. Testado num pty: com `read -t 0` sozinho, a sobra
# "testemautic.colado.com" continuou grudando na resposta
# seguinte, exatamente como no teste de 2026-09-30.
#
# Com -icanon cada caractere fica disponível na hora, e a sobra
# parcial aparece para o descarte.
#
# O echo fica ligado de propósito. Se o script morrer entre o
# stty de ida e o de volta, um terminal sem icanon ainda mostra o
# que a pessoa digita; sem echo ela digitaria no escuro. O
# ui_init também registra um trap de EXIT que devolve o modo
# original, para o caso de a morte acontecer aqui dentro.
#
# O contador existe para o laço nunca ser infinito.
ui_descartar_entrada() {
	ui_interativo || return 0

	local modo
	modo="$(stty -g 2>/dev/null)" || return 0

	stty -icanon min 0 time 0 2>/dev/null || {
		stty "$modo" 2>/dev/null
		return 0
	}

	local voltas=0

	# Sem nome de variável: o que for lido cai em REPLY e morre
	# ali. Nomear uma variável só para descartar renderia um
	# aviso de valor não usado, com razão. (E comentario não pode
	# começar com a palavra shellcheck: vira diretiva e quebra o
	# build.)
	while [[ "$voltas" -lt 200 ]] && read -r -t 0 2>/dev/null; do
		read -r -n 4096 -t 0.2 2>/dev/null
		voltas=$((voltas + 1))
	done

	stty "$modo" 2>/dev/null
	return 0
}

# ui_limpar_resposta <var>
#
# Tira da resposta o que não é conteúdo: retorno de carro, que
# vem em toda colagem feita a partir do Windows, tabulação, e
# espaço nas duas pontas.
#
# Um domínio colado com retorno de carro no fim carrega o
# caractere invisível junto. Ele passa pelo validador, porque nem
# todo locale o considera espaço, e chega ao label do Traefik. O
# roteador sobe com um Host que nunca casa, e o domínio devolve
# 404 sem nada no log.
ui_limpar_resposta() {
	local -n _bruta="$1"

	# Retorno de carro, tabulação e quebra de linha, e junto com eles
	# todo caractere de controle. Um ESC colado numa resposta iria
	# para a tela de confirmação e para o quadro final, e ali vira
	# comando para o terminal: limpar a tela, trocar o título da
	# janela.
	_bruta="${_bruta//[[:cntrl:]]/}"

	# Espaço das duas pontas, sem sed e sem subshell.
	_bruta="${_bruta#"${_bruta%%[![:space:]]*}"}"
	_bruta="${_bruta%"${_bruta##*[![:space:]]}"}"
}

# ui_perguntar <var_destino> <texto> [padrao] [funcao_validadora]
#
# A validadora recebe a resposta e devolve 0 quando aceita. Ela
# mesma explica o problema na tela; aqui só repetimos a pergunta.
#
# Sem interação: adota o padrão. Não havendo padrão, é dado que
# falta, e o script para: o comportamento prometido para --yes.
ui_perguntar() {
	local -n _destino="$1"
	local texto="$2"
	local padrao="${3:-}"
	local validadora="${4:-}"

	local rotulo="$texto"
	[[ -n "$padrao" ]] && rotulo+=" ${PA_COR_FRACA}[${padrao}]${PA_COR_RESET}"

	if ! ui_interativo; then
		if [[ -z "$padrao" ]]; then
			ui_fatal \
				"Falta um dado obrigatório: ${texto}" \
				"O modo não interativo não pergunta nada." \
				"Informe o valor por flag e rode de novo."
		fi
		_destino="$padrao"
		return 0
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s: ' "$PA_UI_M_ITEM" "$rotulo"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		[[ -z "$resposta" ]] && resposta="$padrao"

		if [[ -z "$resposta" ]]; then
			ui_aviso "Este campo é obrigatório."
			continue
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino="$resposta"
		return 0
	done
}

# ui_perguntar_opcional <var_destino> <texto> [funcao_validadora]
#
# Como ui_perguntar, mas Enter também é resposta: devolve 1 e
# deixa a variável vazia. Serve para dado que o script sabe
# dispensar, como o subdomínio do Portainer.
#
# Não trata o modo automático, de propósito. Lá o vazio não seria
# escolha de ninguém, e deixar esta função decidir espalharia a
# regra do --yes por dentro do ui.sh. Quem chama confere
# ui_interativo antes e diz, com o nome da flag na tela, o que
# falta.
ui_perguntar_opcional() {
	local -n _destino_opcional="$1"
	local texto="$2"
	local validadora="${3:-}"

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[Enter pula]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		if [[ -z "$resposta" ]]; then
			_destino_opcional=""
			return 1
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino_opcional="$resposta"
		return 0
	done
}

# ui_confirmar <texto> [padrao_sim]
#
# Devolve 0 para sim. Sem interação, adota o padrão em silêncio:
# no modo --yes ninguém está lendo a tela.
ui_confirmar() {
	local texto="$1"
	local padrao_sim="${2:-0}"

	local dica="s/N"
	[[ "$padrao_sim" == "1" ]] && dica="S/n"

	if ! ui_interativo; then
		[[ "$padrao_sim" == "1" ]]
		return $?
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[%s]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$dica" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		case "${resposta,,}" in
			s | sim | y | yes) return 0 ;;
			n | nao | não | no) return 1 ;;
			"") [[ "$padrao_sim" == "1" ]] && return 0 || return 1 ;;
			*) ui_aviso "Responda s ou n." ;;
		esac
	done
}

# ui_escolher <var_destino> <texto> <opcao...>
#
# Menu numerado. Usado quando a máquina tem mais de um Traefik
# ou mais de uma rede candidata: casos em que chutar dá 404
# silencioso, então perguntar é obrigatório.
ui_escolher() {
	local -n _escolhido="$1"
	local texto="$2"
	shift 2
	local opcoes=("$@")

	if [[ "${#opcoes[@]}" -eq 0 ]]; then
		ui_fatal "ui_escolher chamada sem opções (erro interno do instalador)."
	fi

	if [[ "${#opcoes[@]}" -eq 1 ]]; then
		_escolhido="${opcoes[0]}"
		return 0
	fi

	if ! ui_interativo; then
		ui_fatal \
			"Mais de uma opção possível para: ${texto}" \
			"Encontradas: ${opcoes[*]}" \
			"O modo não interativo não escolhe sozinho." \
			"Informe o valor por flag e rode de novo."
	fi

	ui_vazio
	ui_info "$texto"

	local i
	for i in "${!opcoes[@]}"; do
		ui_linha "${PA_UI_M_DETALHE}${PA_COR_MARCA}$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "$((i + 1))")${PA_COR_RESET}  ${opcoes[i]}"
	done

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%sNúmero da opção %s[1]%s: ' \
			"$PA_UI_M_ITEM" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta
		[[ -z "$resposta" ]] && resposta=1

		if [[ "$resposta" =~ ^[0-9]+$ ]] &&
			[[ "$resposta" -ge 1 ]] &&
			[[ "$resposta" -le "${#opcoes[@]}" ]]; then
			_escolhido="${opcoes[resposta - 1]}"
			return 0
		fi

		ui_aviso "Escolha um número entre 1 e ${#opcoes[@]}."
	done
}

# ------------------------------------------------------------
# Lista
# ------------------------------------------------------------

# ui_comando <texto...>
#
# Um comando para a pessoa copiar. Recuado, e na cor normal do
# texto: o apagado do ui_detalhe é para o que se lê, não para o que
# se digita.
ui_comando() {
	ui_linha "${PA_UI_M_DETALHE}  $*"
}

# ui_lista <titulo> [<numero> <nome> <estado> <descricao>]...
#
# A lista numerada do menu. Cada item são quatro textos: o número, o
# nome, o estado (por exemplo "instalado", ou vazio) e a descrição.
# O nome sai em negrito e a descrição apagada, em colunas alinhadas
# pelo texto mais comprido de cada uma. A coluna do estado só existe
# quando algum item tem estado.
#
# O item de número 0 é a saída, e vai sem negrito.
ui_lista() {
	local titulo="$1"
	shift

	local numeros=() nomes=() estados=() descricoes=()
	while [[ "$#" -ge 4 ]]; do
		numeros+=("$1")
		nomes+=("$2")
		estados+=("$3")
		descricoes+=("$4")
		shift 4
	done

	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_lista recebeu $# argumento(s) sobrando (erro interno)."
	fi

	local i largura coluna_numero=0 coluna_nome=0 coluna_estado=0
	local rotulos=()
	for i in "${!nomes[@]}"; do
		rotulos+=("$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "${numeros[i]}")")

		largura="$(ui_largura "${rotulos[i]}")"
		[[ "$largura" -gt "$coluna_numero" ]] && coluna_numero="$largura"

		largura="$(ui_largura "${nomes[i]}")"
		[[ "$largura" -gt "$coluna_nome" ]] && coluna_nome="$largura"

		largura="$(ui_largura "${estados[i]}")"
		[[ "$largura" -gt "$coluna_estado" ]] && coluna_estado="$largura"
	done

	ui_secao "$titulo"
	if [[ "$PA_TEMA_SECAO_LINHA" -ne 1 ]]; then
		ui_vazio
	fi

	local linha negrito espaco
	for i in "${!nomes[@]}"; do
		negrito="$PA_COR_DESTAQUE"
		[[ "${numeros[i]}" == "0" ]] && negrito=""

		espaco=$((coluna_numero - $(ui_largura "${rotulos[i]}") + 2))
		printf -v linha '%s%s%s%s%*s%s%s%s' \
			"$PA_UI_M_ITEM" "$PA_COR_MARCA" "${rotulos[i]}" "$PA_COR_RESET" \
			"$espaco" '' "$negrito" "${nomes[i]}" "$PA_COR_RESET"

		if [[ -n "${estados[i]}${descricoes[i]}" ]]; then
			espaco=$((coluna_nome - $(ui_largura "${nomes[i]}") + 3))
			printf -v linha '%s%*s' "$linha" "$espaco" ''

			if [[ "$coluna_estado" -gt 0 ]]; then
				espaco=$((coluna_estado - $(ui_largura "${estados[i]}") + 3))
				printf -v linha '%s%s%*s' "$linha" "${estados[i]}" "$espaco" ''
			fi

			linha+="${PA_COR_FRACA}${descricoes[i]}${PA_COR_RESET}"
		fi

		ui_linha "$linha"
	done

	if [[ "$PA_TEMA_LISTA_FECHA" -eq 1 ]]; then
		ui_separador
	else
		ui_vazio
	fi
}

# ------------------------------------------------------------
# Esperas
# ------------------------------------------------------------

# ui_aguardar_ate <descricao> <timeout_seg> <comando...>
#
# Repete o comando até ele passar ou o tempo acabar. Devolve 0
# quando passou.
#
# É a alternativa ao `sleep 120` que o CLAUDE.md proíbe: o
# script espera a condição real, diz na tela o que está
# esperando e desiste num prazo conhecido em vez de travar.
ui_aguardar_ate() {
	local descricao="$1"
	local timeout="$2"
	shift 2

	local intervalo=3
	local decorrido=0

	# Os pontinhos só existem para quem está olhando a tela. Sem
	# terminal eles viram lixo no log, então a linha de progresso é
	# suprimida e fica só o resultado.
	#
	# Num terminal com cor, a linha dos pontinhos é apagada quando a
	# espera acaba, e o resultado ocupa o lugar dela: uma linha por
	# espera, e não duas dizendo a mesma coisa. Sem cor (NO_COLOR) o
	# script não manda código de controle nenhum, e o resultado vai
	# na linha de baixo.
	local animar=0
	local fim_da_linha=$'\n'
	if [[ "$PA_INTERATIVO" == "1" ]]; then
		animar=1
		[[ -n "$PA_COR_RESET" ]] && fim_da_linha=$'\r\033[K'
		printf '%s%s ' "$PA_UI_M_ITEM" "$descricao"
	fi

	while true; do
		if "$@" >/dev/null 2>&1; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_ok "${descricao}: pronto em ${decorrido}s"
			return 0
		fi

		if [[ "$decorrido" -ge "$timeout" ]]; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_erro "${descricao}: nada respondeu em ${timeout}s"
			return 1
		fi

		[[ "$animar" == "1" ]] && printf '.'
		sleep "$intervalo"
		decorrido=$((decorrido + intervalo))
	done
}

# ------------------------------------------------------------
# Quadro
# ------------------------------------------------------------

# ui_moldura_linha <largura interna> <fechada> <texto sem cor> <texto para a tela>
#
# Uma linha de dentro da moldura. O texto vem duas vezes: sem cor,
# para a conta do espaço que falta até a borda da direita, e como
# vai para a tela. Com a moldura aberta (fechada=0) não há borda dos
# lados nem preenchimento.
ui_moldura_linha() {
	local interna="$1" fechada="$2" simples="$3" colorido="$4"

	if [[ "$fechada" -ne 1 ]]; then
		if [[ -n "$simples" ]]; then
			ui_linha "${PA_UI_M_ITEM}${colorido}"
		else
			ui_vazio
		fi
		return 0
	fi

	local sobra=$((interna - 3 - $(ui_largura "$simples")))
	[[ "$sobra" -lt 0 ]] && sobra=0

	local linha
	printf -v linha '%s%s%s%s   %s%*s%s%s%s' \
		"$PA_UI_M_MOLDURA" "$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET" \
		"$colorido" "$sobra" '' \
		"$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET"
	ui_linha "$linha"
}

# ui_colunas
#
# Largura do terminal. Sem terminal, 80.
ui_colunas() {
	local colunas=""
	colunas="$(stty size 2>/dev/null | awk '{print $2}')" || true
	[[ "$colunas" =~ ^[0-9]+$ && "$colunas" -ge 40 ]] || colunas=80
	printf '%s\n' "$colunas"
}

# ui_quadro <titulo> [<linha>]...
#
# O que a pessoa precisa levar da tela: o endereço, o usuário, a
# senha. É o único destaque além do cabeçalho.
#
# Cada linha é um texto, ou "rótulo<TAB>valor", que sai em duas
# colunas com o valor em negrito. Linha vazia vira respiro.
#
# O tema escolhe, em PA_TEMA_QUADRO, entre "linhas" (uma linha em
# cima e outra embaixo) e "caixa" (moldura fechada).
#
# Nada é cortado. Na caixa, se uma linha não cabe, o quadro alarga;
# se o quadro alargado não cabe no terminal, as bordas dos lados
# somem e ficam só a de cima e a de baixo: uma senha partida no meio
# pela moldura seria pior que moldura nenhuma.
ui_quadro() {
	local titulo="${1//[[:cntrl:]]/}"
	shift

	# O que chega aqui pode ter vindo de fora: um e-mail lido do banco
	# numa retomada, um nome detectado no Traefik de outra pessoa.
	# Nenhum caractere de controle vai para a tela. A tabulação que
	# separa o rótulo do valor é guardada antes.
	local linhas=() linha rotulo valor largura
	for linha in "$@"; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			linhas+=("${rotulo//[[:cntrl:]]/}"$'\t'"${valor//[[:cntrl:]]/}")
		else
			linhas+=("${linha//[[:cntrl:]]/}")
		fi
	done

	local coluna=0
	local maior
	maior="$(ui_largura "$titulo")"

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		[[ "$linha" == *$'\t'* ]] || continue
		largura="$(ui_largura "${linha%%$'\t'*}")"
		[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
	done

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			largura=$((coluna + 3 + $(ui_largura "${linha#*$'\t'}")))
		else
			largura="$(ui_largura "$linha")"
		fi
		[[ "$largura" -gt "$maior" ]] && maior="$largura"
	done

	local interna="$PA_TEMA_LARGURA"
	[[ $((maior + 6)) -gt "$interna" ]] && interna=$((maior + 6))

	local fechado=1
	[[ "$PA_TEMA_QUADRO" == "caixa" ]] || fechado=0
	[[ $((interna + PA_TEMA_MARGEM_MOLDURA + 2)) -gt "$(ui_colunas)" ]] && fechado=0

	local traco
	if [[ "$fechado" -eq 1 ]]; then
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$interna")"
	else
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")"
	fi

	ui_vazio
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi

	ui_moldura_linha "$interna" "$fechado" "" ""
	ui_moldura_linha "$interna" "$fechado" "$titulo" "${PA_COR_DESTAQUE}${titulo}${PA_COR_RESET}"
	ui_moldura_linha "$interna" "$fechado" "" ""

	local simples pintado
	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			largura=$((coluna - $(ui_largura "$rotulo") + 3))
			printf -v simples '%s%*s%s' "$rotulo" "$largura" '' "$valor"
			printf -v pintado '%s%*s%s%s%s' \
				"$rotulo" "$largura" '' "$PA_COR_DESTAQUE" "$valor" "$PA_COR_RESET"
			ui_moldura_linha "$interna" "$fechado" "$simples" "$pintado"
		else
			ui_moldura_linha "$interna" "$fechado" "$linha" "$linha"
		fi
	done

	ui_moldura_linha "$interna" "$fechado" "" ""
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi
	ui_vazio
}

# ------------------------------------------------------------
# Segredos
# ------------------------------------------------------------

# ui_mascarar <segredo>
#
# Ecoa o valor com o miolo trocado por asteriscos. Serve para
# confirmar na tela que a senha certa foi usada sem imprimir a
# senha, e para o dia em que o log de execução existir.
ui_mascarar() {
	local segredo="$1"
	local tamanho="${#segredo}"

	if [[ "$tamanho" -le 8 ]]; then
		printf '%s\n' "********"
		return 0
	fi

	printf '%s********%s\n' "${segredo:0:3}" "${segredo: -2}"
}

# ============================================================
# lib/menu_main.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/menu_main.sh
# Menu: a porta de entrada. Lista os instaladores da Play Ahead e
# chama o escolhido.
#
# Depende de lib/ui.sh e das funções que o build.sh embute.
#
# O MENU CONTÉM OS INSTALADORES, não os busca.
#
# Essa é a decisão que faz o menu conviver com a regra de que um
# instalador não baixa nem executa outro. O build.sh embute cada
# instalador publicado aqui dentro, como heredoc citado, mesmo
# mecanismo já validado para o template do compose.
# Escolhido o número, o menu grava o instalador no diretório atual,
# roda, e volta para a lista quando ele termina.
#
# O que se ganha com isso:
#
#   - nada é buscado na rede, então um download e um `less` bastam
#     para auditar tudo que pode rodar;
#   - sem colisão de nomes: os instaladores entram como texto, não
#     como código concatenado, e cada um mantém o seu `main`, o seu
#     PA_VERSAO e o seu PA_FERRAMENTA;
#   - o $0 do instalador fica certo, porque ele roda de um arquivo
#     com o nome real em vez de um temporário;
#   - a pessoa fica com os scripts no disco, para reler e reusar.
#
# O preço é o tamanho. Como `less` num arquivo destes é pesado, o
# cabeçalho impresso na tela diz em que linha cada instalador
# começa, e `--extrair` grava todos em arquivos separados para
# quem preferir auditar um por um.
#
# A lista não mora neste arquivo. Quem a escreve é o build.sh, com
# uma chamada a menu_registrar para cada instalador que ele embute:
# entrou um instalador novo no build, ele aparece na lista.
# ============================================================

# ------------------------------------------------------------
# Versão
#
# O menu não decide versão de ninguém: ele só reporta a de quem
# carrega dentro, que chega pelo menu_registrar.
# ------------------------------------------------------------

PA_VERSAO="0.1.1"
PA_BUILD="2026-12-10T18:16:25Z"
PA_FONTE="https://github.com/play-ahead/playahead-installer"
PA_FERRAMENTA="Menu de instaladores"

# O que o cabeçalho de tela diz embaixo do logo. Nos instaladores é o
# nome da ferramenta; aqui é o nome do conjunto, porque o menu é a
# entrada para todas elas.
PA_TITULO="Play Ahead Installer"

# ------------------------------------------------------------
# Catálogo
#
# Uma posição por instalador embutido, na ordem em que o build.sh os
# registrou. Vazio no código-fonte: sem build não há instalador
# nenhum aqui dentro.
# ------------------------------------------------------------

PA_MENU_ARQUIVO=()
PA_MENU_VERSAO=()
PA_MENU_NOME=()
PA_MENU_DESCRICAO=()
PA_MENU_INSTALADO=()
PA_MENU_EXTRATOR=()
PA_MENU_MARCADOR=()

# O grupo de cada instalador (infraestrutura, marketing, atendimento).
# Ainda não aparece na tela: com duas ferramentas, título de grupo
# seria mais linha que conteúdo. Fica guardado para o dia em que a
# lista crescer, e aí o menu_listar passa a imprimir o nome do grupo
# antes do primeiro item de cada um. Ver "O menu", no CLAUDE.md.
# shellcheck disable=SC2034
PA_MENU_GRUPO=()

# menu_registrar <arquivo> <versão> <nome> <descrição> <grupo> <marca de instalado>
#
# Põe um instalador na lista. Quem chama é o trecho que o build.sh
# gera, logo depois de embutir cada instalador.
#
# A <marca de instalado> é um arquivo que só existe nesta máquina
# depois de aquele instalador ter terminado, ou mais de um, separados
# por espaço. O menu olha se o arquivo existe, e mais nada: detectar
# de verdade é trabalho do instalador, quando roda.
menu_registrar() {
	local arquivo="$1"

	PA_MENU_ARQUIVO+=("$arquivo")
	PA_MENU_VERSAO+=("$2")
	PA_MENU_NOME+=("$3")
	PA_MENU_DESCRICAO+=("$4")
	PA_MENU_GRUPO+=("$5")
	PA_MENU_INSTALADO+=("$6")
	PA_MENU_EXTRATOR+=("menu_conteudo_${arquivo%.sh}")
	PA_MENU_MARCADOR+=("# ===== INSTALADOR ${arquivo} =====")
}

# menu_instalado <indice>
#
# Verdadeiro quando a marca daquele instalador existe nesta máquina.
menu_instalado() {
	local marcas=() marca

	# Pode ser mais de um caminho, separados por espaço, e basta um
	# deles existir. O read separa as palavras sem expandir curinga,
	# o que um "for" sem aspas faria.
	read -ra marcas <<<"${PA_MENU_INSTALADO[$1]}"

	for marca in ${marcas[@]+"${marcas[@]}"}; do
		[[ -e "$marca" ]] && return 0
	done

	return 1
}

# ------------------------------------------------------------
# Ajuda e versão
# ------------------------------------------------------------

main_versao() {
	printf 'Play Ahead Installer - %s\n' "$PA_FERRAMENTA"
	printf 'Versão: %s\n' "$PA_VERSAO"
	printf 'Build:  %s\n' "$PA_BUILD"
	printf 'Fonte:  %s\n' "$PA_FONTE"
	printf '\n'
	printf 'Instaladores embutidos:\n'

	local i
	for i in "${!PA_MENU_ARQUIVO[@]}"; do
		printf '  %-12s %s\n' "${PA_MENU_ARQUIVO[i]}" "${PA_MENU_VERSAO[i]}"
	done
}

main_ajuda() {
	cat <<'AJUDA'
Play Ahead Installer - Menu

Lista os instaladores da Play Ahead e roda o que você escolher. Os
instaladores vêm dentro deste arquivo: nada é baixado na hora.

USO
    sudo bash playahead.sh

OPÇÕES
    --extrair     grava os instaladores em arquivos separados e sai,
                  sem instalar nada
    --help        mostra esta ajuda
    --version     mostra a versão do menu e dos embutidos

Cada instalador também tem URL própria, para quem chega por um
vídeo específico:

AJUDA

	local i
	for i in "${!PA_MENU_ARQUIVO[@]}"; do
		printf '    https://get.playahead.com.br/%s\n' "${PA_MENU_ARQUIVO[i]%.sh}"
	done

	cat <<'AJUDA'

DOCUMENTAÇÃO
    https://github.com/play-ahead/playahead-installer
AJUDA
}

# ------------------------------------------------------------
# Onde auditar
# ------------------------------------------------------------

# menu_linha_de <marcador>
#
# Em que linha deste arquivo o instalador começa.
#
# Lê o próprio arquivo em vez de usar um número gravado no build:
# o número sai do arquivo que a pessoa tem na mão, e não de uma
# promessa feita em outra máquina. Rodando por um cano, sem arquivo
# nenhum, devolve vazio em vez de quebrar.
#
# O -x é o que faz a conta certa: só serve a linha que é o marcador
# inteiro, e não uma linha qualquer que o cite.
menu_linha_de() {
	local marcador="$1"

	[[ -f "$0" ]] || return 0

	grep -n -F -x -m1 -- "$marcador" "$0" 2>/dev/null | cut -d: -f1
}

# menu_onde_auditar
#
# O arquivo é grande, e um `less` nele é pesado. Dizer em que linha
# cada instalador começa transforma "leia 6.700 linhas" em "pule
# para a linha 180".
menu_onde_auditar() {
	local total=""
	[[ -f "$0" ]] && total="$(wc -l <"$0" | tr -d '[:space:]')"

	ui_info "Os instaladores vêm dentro deste arquivo. Nada é baixado."
	[[ -n "$total" ]] && ui_detalhe "São ${total} linhas no total."
	ui_vazio
	ui_info "Para ler antes de rodar, cada um começa em:"

	local i linha
	for i in "${!PA_MENU_ARQUIVO[@]}"; do
		linha="$(menu_linha_de "${PA_MENU_MARCADOR[i]}")"

		if [[ -n "$linha" ]]; then
			ui_detalhe "$(printf '%-12s linha %s' \
				"${PA_MENU_ARQUIVO[i]}" "$linha")"
		else
			ui_detalhe "$(printf '%-12s linha não localizada' \
				"${PA_MENU_ARQUIVO[i]}")"
		fi
	done

	ui_vazio
	ui_info "No less, digite dois-pontos, o número e Enter para pular."
}

# ------------------------------------------------------------
# Gravação e execução
# ------------------------------------------------------------

# menu_gravar <indice>
#
# Grava o instalador no diretório atual, com o nome real.
#
# Nome real e não arquivo temporário por dois motivos: o $0 do
# instalador aparece certo nas mensagens de "rode de novo assim", e
# a pessoa fica com o script no disco para reler e reexecutar.
menu_gravar() {
	local i="$1"
	local arquivo="${PA_MENU_ARQUIVO[i]}"
	local extrator="${PA_MENU_EXTRATOR[i]}"

	if ! declare -F "$extrator" >/dev/null; then
		ui_fatal \
			"O instalador ${arquivo} não está embutido neste arquivo." \
			"Sinal de build quebrado. Baixe o menu de novo, ou use a" \
			"URL própria do instalador:" \
			"" \
			"    https://get.playahead.com.br/${arquivo%.sh}"
	fi

	# Arquivo já na pasta: comparar antes de perguntar.
	#
	# Perguntar sempre tinha um efeito ruim e silencioso. Quem
	# respondia "não" mandava o menu rodar uma cópia que podia ser
	# de outra versão, e o menu não tinha como saber nem avisar. O
	# resultado seria um instalador antigo rodando enquanto a tela
	# anunciou a versão do menu.
	#
	# Comparar resolve os dois casos sem pergunta desnecessária:
	# igual ao embutido, não há o que decidir; diferente, é
	# informação que muda a resposta e precisa aparecer.
	#
	# A comparação é byte a byte. Comparar versão declarada no
	# cabeçalho não serviria: uma cópia editada à mão mantém o
	# número e muda o código.
	# Link simbólico com o nome do instalador: para. Gravar por cima
	# seguiria o link e sobrescreveria, como root, o arquivo para onde
	# ele aponta. Medido em 2026-11-11, numa pasta de teste: o arquivo
	# apontado virou o base.sh. Em pasta compartilhada como /tmp,
	# qualquer usuário da máquina consegue deixar um link desses.
	if [[ -L "$arquivo" ]]; then
		ui_fatal \
			"${arquivo} nesta pasta é um link simbólico, e não um arquivo." \
			"Gravar por cima sobrescreveria o arquivo para onde ele aponta:" \
			"" \
			"    $(readlink -- "$arquivo")" \
			"" \
			"Apague o link, ou rode o menu de outra pasta."
	fi

	# Mesmo igual ao embutido, o arquivo é gravado de novo, sem
	# pergunta. Entre a comparação e a execução, quem fosse dono dele
	# numa pasta compartilhada poderia trocá-lo. Gravado agora, por
	# troca de nome, ele é de root e é o que este menu carrega.
	local igual=0

	if [[ -e "$arquivo" ]]; then
		if "$extrator" | cmp -s - "$arquivo"; then
			igual=1
		fi
	fi

	if [[ -e "$arquivo" && "$igual" -eq 0 ]]; then
		# A mensagem precisa dizer que o que existe é o ARQUIVO do
		# instalador, e não a ferramenta instalada. No teste de
		# 2026-09-30 a versão anterior, "mautic7.sh já existe neste
		# diretório", foi lida como "o Mautic já está instalado", e
		# é uma leitura razoável: quem está no meio de uma
		# instalação pensa na ferramenta, não em arquivo.
		ui_aviso "O arquivo ${arquivo} já está nesta pasta, e é DIFERENTE"
		ui_aviso "da cópia que vem dentro deste menu."
		ui_detalhe "É o instalador em si, gravado ou baixado antes."
		ui_detalhe "Isso não diz nada sobre a ferramenta estar"
		ui_detalhe "instalada nesta máquina: quem verifica isso é o"
		ui_detalhe "próprio instalador, quando rodar."
		ui_vazio
		ui_detalhe "Pode ser de outra versão, ou ter sido editado."
		ui_detalhe "Substituir é o padrão, porque é o único conteúdo"
		ui_detalhe "que este menu conhece e acabou de anunciar."

		if ! ui_confirmar "Substituir pela cópia que vem neste menu?" 1; then
			ui_aviso "Arquivo mantido. Vou rodar o que já estava aqui,"
			ui_aviso "que não é o que este menu carrega."
			return 0
		fi
	fi

	# Grava num arquivo novo, de nome que ninguém adivinha, e só
	# então troca pelo nome final. A troca substitui a entrada da
	# pasta em vez de escrever dentro do que estiver lá, e quem roda o
	# instalador em seguida nunca pega um arquivo pela metade.
	local novo
	if ! novo="$(mktemp "./${arquivo}.XXXXXXXX")" ||
		! "$extrator" >"$novo" ||
		! chmod 755 "$novo" ||
		! mv -f -- "$novo" "$arquivo"; then
		rm -f -- "${novo:-}"
		ui_fatal \
			"Não consegui gravar ${arquivo} neste diretório." \
			"Verifique a permissão de escrita em: $(pwd)"
	fi

	if [[ "$igual" -eq 1 ]]; then
		ui_ok "${arquivo} já estava aqui, igual ao deste menu"
	else
		ui_ok "${arquivo} gravado em $(pwd)"
	fi
}

# menu_executar <indice>
#
# Roda o instalador como processo filho e volta.
#
# Até 2026-10-06 era `exec`: o instalador virava dono da sessão e
# o menu sumia. Depois de instalar a base a pessoa tinha de rodar
# o menu de novo para chegar no Mautic, que é o passo seguinte de
# todo mundo. Agora o menu espera o instalador terminar e mostra
# a lista outra vez.
#
# Continua sendo uma ferramenta por vez, e cada instalador
# continua dono da própria conversa: ele roda num bash próprio,
# com o seu main, as suas variáveis e o seu exit. O menu não lê
# nada do que ele fez, só o código de saída.
#
# PA_PELO_MENU=1 vai no ambiente do filho para ele trocar duas
# mensagens que mandariam baixar por `curl` um instalador que o
# menu já tem. Rodando o instalador direto, a variável não existe
# e nada muda.
#
# Ctrl-C: o menu instala um tratador vazio enquanto o filho roda.
# Tratador, e não `trap '' INT`: sinal IGNORADO é herdado pelo
# filho, e o bash não deixa um script desfazer isso, então o
# Ctrl-C pararia de funcionar dentro do instalador. Com tratador,
# o filho recebe o sinal normalmente e morre, e o menu sobrevive
# para mostrar a lista.
menu_executar() {
	local i="$1"
	local arquivo="${PA_MENU_ARQUIVO[i]}"

	ui_vazio
	ui_info "Rodando: bash ./${arquivo}"
	ui_separador
	ui_vazio

	local codigo=0
	trap ':' INT
	PA_PELO_MENU=1 bash "./${arquivo}" || codigo="$?"
	trap - INT

	ui_vazio
	ui_separador

	case "$codigo" in
		0)
			ui_ok "${arquivo} terminou."
			;;
		130)
			ui_aviso "${arquivo} foi interrompido (Ctrl-C)."
			ui_detalhe "O que já tinha sido feito continua feito; o instalador"
			ui_detalhe "não desfaz nada. Rodar de novo retoma de onde dá."
			;;
		*)
			ui_aviso "${arquivo} terminou com erro (código ${codigo})."
			ui_detalhe "A explicação está logo acima, na saída dele."
			;;
	esac
}

# ------------------------------------------------------------
# Menu
# ------------------------------------------------------------

# menu_listar
#
# A lista sai do catálogo, na ordem em que os instaladores foram
# registrados. "instalado" aparece ao lado do que já existe nesta
# máquina, olhando só a marca de cada um (ver menu_registrar).
#
# Quando a lista crescer, os itens passam a vir agrupados: o nome do
# grupo numa linha, e embaixo os instaladores dele, com a numeração
# seguindo de um grupo para o outro. O grupo de cada instalador já
# está em PA_MENU_GRUPO.
menu_listar() {
	local itens=()
	local i estado

	for i in "${!PA_MENU_NOME[@]}"; do
		estado=""
		menu_instalado "$i" && estado="instalado"

		itens+=("$((i + 1))" "${PA_MENU_NOME[i]}" "$estado" "${PA_MENU_DESCRICAO[i]}")
	done
	itens+=("0" "Sair" "" "")

	ui_lista "Instaladores" "${itens[@]}"
	ui_detalhe "Para só gravar os instaladores e ler antes: --extrair"
	ui_vazio
}

# menu_escolher <var_destino>
#
# Lista numerada e escolha por número, uma por vez. Sem seleção
# múltipla e sem "instalar tudo": cada instalador é dono da própria
# conversa, e juntar duas numa só traz de volta o problema que a
# separação da base resolveu.
#
# Devolve por nameref, e não pelo stdout, pelo mesmo motivo de
# ui_perguntar: dentro de $( ) o prompt seria capturado junto com a
# resposta, e o ui_fatal encerraria só o subshell.
menu_escolher() {
	local -n _escolhido="$1"

	if ! ui_interativo; then
		ui_fatal \
			"O menu precisa de um terminal para perguntar." \
			"Sem terminal, use cada instalador direto. Para gravar" \
			"todos nesta pasta, sem instalar nada:" \
			"" \
			"    bash ${0} --extrair"
	fi

	local total="${#PA_MENU_NOME[@]}"
	local resposta

	while true; do
		# Mesma higiene das perguntas dos instaladores. Aqui ela
		# importa ainda mais: o menu reaparece logo depois de um
		# instalador terminar, e qualquer Enter apertado durante a
		# instalação estaria esperando na fila.
		ui_descartar_entrada
		printf '%sNúmero da opção: ' "$PA_UI_M_ITEM"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		if [[ "$resposta" == "0" ]]; then
			ui_vazio
			ui_info "Nada foi alterado nesta máquina."
			ui_vazio
			exit 0
		fi

		if [[ "$resposta" =~ ^[0-9]+$ ]] &&
			[[ "$resposta" -ge 1 ]] &&
			[[ "$resposta" -le "$total" ]]; then

			_escolhido="$((resposta - 1))"
			return 0
		fi

		ui_aviso "Escolha um número entre 0 e ${total}."
	done
}

# ------------------------------------------------------------
# Extração sem instalar
# ------------------------------------------------------------

menu_extrair_todos() {
	ui_secao "Gravando os instaladores"

	local i
	for i in "${!PA_MENU_ARQUIVO[@]}"; do
		menu_gravar "$i"
	done

	ui_vazio
	ui_info "Leia cada um antes de rodar:"

	for i in "${!PA_MENU_ARQUIVO[@]}"; do
		ui_vazio
		ui_comando "less ${PA_MENU_ARQUIVO[i]}"
		ui_comando "sudo bash ${PA_MENU_ARQUIVO[i]}"
	done
	ui_vazio
}

# ------------------------------------------------------------
# main
# ------------------------------------------------------------

main() {
	local modo="menu"
	local arg

	for arg in "$@"; do
		case "$arg" in
			--extrair) modo="extrair" ;;
			--help | -h)
				main_ajuda
				exit 0
				;;
			--version | -V)
				main_versao
				exit 0
				;;
			*)
				printf 'Opção desconhecida: %s\n\n' "$arg" >&2
				main_ajuda >&2
				exit 1
				;;
		esac
	done

	ui_init 0
	ui_cabecalho

	menu_onde_auditar

	if [[ "$modo" == "extrair" ]]; then
		menu_extrair_todos
		exit 0
	fi

	# Volta para a lista depois de cada instalador. Sai só pelo 0,
	# que o menu_escolher trata, ou por Ctrl-C fora de instalador.
	local escolhido
	while true; do
		menu_listar

		escolhido=""
		menu_escolher escolhido

		menu_gravar "$escolhido"
		menu_executar "$escolhido"
	done
}

# ============================================================
# Instaladores embutidos pelo build.sh
# ============================================================

# ===== INSTALADOR base.sh =====
menu_conteudo_base() {
	cat <<'PA_FIM_DO_INSTALADOR_BASE'
#!/usr/bin/env bash
# ============================================================
# VOCÊ ESTÁ LENDO UM ARQUIVO. NADA FOI INSTALADO AINDA.
#
# Se esta tela apareceu depois de um comando `less`, é o
# `less` que está mostrando o arquivo para você conferir.
#
#   seta para baixo, seta para cima    rolam uma linha
#   Espaço                             rola uma tela
#   q                                  sai e volta para o terminal
#
# Para instalar, aperte q e rode o próximo comando do tutorial.
# ============================================================
# PLAY AHEAD INSTALLER
# Base: Docker, Traefik e Portainer
# https://playahead.com.br
#
# Versão: 0.1.1
# Build:  2026-12-10T18:16:25Z
# Fonte:  https://github.com/play-ahead/playahead-installer
#
# Licença MIT. Consulte o arquivo LICENSE.
#
# AVISO
# Este script altera a configuração do servidor onde é executado:
# instala pacotes, cria containers, volumes e regras de rede.
# Execute apenas em servidor dedicado a esta finalidade e do qual
# você tenha cópia de segurança.
#
# O software é fornecido "como está", sem garantia de qualquer
# espécie. A Play Ahead não se responsabiliza por perda de dados,
# indisponibilidade ou danos decorrentes do uso.
#
# Leia o código antes de executar.
# ============================================================
#
# ARQUIVO GERADO POR build.sh. NÃO EDITE AQUI.
# O código-fonte é modular e vive em lib/*.sh, em https://github.com/play-ahead/playahead-installer
# ============================================================

set -euo pipefail

# ============================================================
# lib/ui.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/ui.sh
# Cores, mensagens, perguntas e esperas.
#
# Esta é uma biblioteca: carregar o arquivo não executa nada,
# só define funções. Quem liga as cores é ui_init, chamada pelo
# orquestrador depois do parse das flags.
#
# Depois do build.sh este arquivo vira um trecho do
# dist/mautic7.sh e passa a dividir o escopo global com as
# outras libs. Daí duas regras que valem para o arquivo todo:
#
#   1. Todo nome público leva prefixo ui_ ou PA_.
#   2. Nada de `return` fora de função e nada de `readonly` no
#      topo. Num arquivo concatenado isso deixa de ser código
#      de biblioteca e vira código de script, onde `return`
#      é erro de sintaxe.
#
# Toda mensagem passa por ui_linha. Quando o log de execução
# for decidido, é o único ponto que precisa mudar.
# ============================================================

# ============================================================
# TEMA
#
# A cara do instalador está toda neste bloco: o logo, as cores, os
# símbolos, a moldura e o formato dos títulos. Trocar o visual é
# mexer só aqui. O resto do arquivo desenha a tela a partir destas
# variáveis, e nenhuma outra lib escolhe cor ou caractere.
#
# Há outros dois temas prontos em docs/visual/, cada um com este
# mesmo bloco preenchido de outro jeito. Para trocar, copie o bloco
# de lá por cima deste, do "TEMA" ao "FIM DO TEMA", e rode
# ./build.sh. Para ver um tema na tela sem instalar nada:
#
#     bash docs/visual/previa.sh docs/visual/tema-1-marca-na-moldura.sh
#
# Tema em uso: 2, letras em bloco entre duas linhas.
# ============================================================

# O logo, como aparece na tela. Está escrito com os mesmos caracteres
# que vão para o terminal, para quem lê este arquivo antes de rodar
# ver o desenho, e não uma lista de códigos.
PA_TEMA_LOGO=(
	'█▀█ █   █▀█ █ █   █▀█ █ █ █▀▀ █▀█ █▀▄'
	'█▀▀ █   █▀█ ▀█▀   █▀█ █▀█ █▀▀ █▀█ █ █'
	'▀   ▀▀▀ ▀ ▀  ▀    ▀ ▀ ▀ ▀ ▀▀▀ ▀ ▀ ▀▀'
)

# O nome por extenso, para o tema em que o logo é um desenho e o nome
# precisa vir escrito ao lado. Aqui o logo já é o nome.
PA_TEMA_NOME=""

# Como o logo é apresentado:
#   linhas   entre uma linha em cima e outra embaixo
#   caixa    dentro de uma moldura fechada, com o nome ao lado
#   barra    com uma barra vertical à esquerda
PA_TEMA_CABECALHO="linhas"

# O quadro final, com o endereço e as senhas: "linhas" ou "caixa".
PA_TEMA_QUADRO="linhas"

# Largura do que é desenhado, sem a margem. Com a margem e as bordas
# cabe nas 80 colunas de um terminal padrão.
PA_TEMA_LARGURA=68

# Margens, em colunas: onde começam as linhas e as molduras, os
# títulos, e o que acontece dentro de cada etapa. O detalhe de cada
# coisa fica duas colunas depois.
PA_TEMA_MARGEM_MOLDURA=2
PA_TEMA_MARGEM_TITULO=3
PA_TEMA_MARGEM_ITEM=3

# Título de etapa. {n} é o número da etapa e {t} o total. O que vem
# antes do título sai na cor da marca; o que vem depois, apagado. O
# teste fixo lê estas duas linhas para conferir o contador.
PA_TEMA_ETAPA_ANTES="[{n}/{t}] "
PA_TEMA_ETAPA_DEPOIS=""

# 1 para passar uma linha embaixo do título de etapa.
PA_TEMA_ETAPA_LINHA=0

# Título sem número: o que vem antes dele, e se leva linha embaixo.
PA_TEMA_SECAO_ANTES=""
PA_TEMA_SECAO_LINHA=1

# Lista do menu: o número de cada item ({n}), e se a lista fecha com
# outra linha.
PA_TEMA_LISTA_NUMERO="{n}"
PA_TEMA_LISTA_FECHA=1

# Símbolos: o passo em andamento, os três resultados, e a marca do
# que veio da pessoa na tela de confirmação.
PA_TEMA_SIMBOLO_PASSO="›"
PA_TEMA_SIMBOLO_OK="✓"
PA_TEMA_SIMBOLO_AVISO="!"
PA_TEMA_SIMBOLO_ERRO="✗"
PA_TEMA_SIMBOLO_INFORMADO=">"

# Peças das linhas e da moldura. Os cantos na ordem: de cima à
# esquerda, de cima à direita, de baixo à esquerda, de baixo à
# direita.
PA_TEMA_TRACO="─"
PA_TEMA_LADO="│"
PA_TEMA_CANTOS=("┌" "┐" "└" "┘")
PA_TEMA_BARRA="▌"

# Cores, em códigos ANSI: o que vai entre "ESC[" e "m". São poucas de
# propósito. A da marca fica só na identidade: o logo, as linhas do
# cabeçalho, o contador de etapas e os números do menu. Verde,
# amarelo e vermelho dizem o resultado de cada passo, e mais nada. O
# resto é texto normal, em negrito ou apagado.
#
# A cor da marca e o cinza do texto apagado só existem na paleta de
# 256 cores. Terminal que não a anuncia recebe as "BASICA", das 8
# cores. Sem terminal, ou com NO_COLOR, não sai cor nenhuma.
PA_TEMA_COR_MARCA="38;5;135"
PA_TEMA_COR_MARCA_BASICA="0;35"
PA_TEMA_COR_FRACA="38;5;245"
PA_TEMA_COR_FRACA_BASICA="0;90"
PA_TEMA_COR_OK="0;32"
PA_TEMA_COR_AVISO="0;33"
PA_TEMA_COR_ERRO="1;31"
PA_TEMA_COR_DESTAQUE="1"

# ============================================================
# FIM DO TEMA
# ============================================================

# ------------------------------------------------------------
# Estado
# ------------------------------------------------------------

# Preenchidas por ui_init, a partir das cores do tema. Vazias por
# padrão para que o arquivo funcione mesmo se alguém esquecer de
# inicializar, e para a saída sem terminal não levar código nenhum.
PA_COR_RESET=""
PA_COR_MARCA=""
PA_COR_OK=""
PA_COR_AVISO=""
PA_COR_ERRO=""
PA_COR_FRACA=""
PA_COR_DESTAQUE=""

# 1 quando dá para perguntar: --yes ausente e stdin é terminal.
PA_INTERATIVO=0

# O que o cabeçalho diz embaixo do logo, no lugar do nome da
# ferramenta. Só o menu preenche. Nasce vazia aqui, e não só no menu,
# para um valor herdado do ambiente de quem roda nunca chegar ao
# cabeçalho de um instalador: é ele que diz ao suporte qual instalador
# rodou.
PA_TITULO=""

# Modo do terminal, guardado pelo ui_init e devolvido no EXIT.
PA_TERMINAL_MODO=""

# Contador de etapas. Cada instalador diz o total com ui_etapas, e
# cada ui_etapa avança um. Com o total em zero, que é o caso do menu,
# ui_etapa vira um título sem número.
PA_UI_ETAPAS_TOTAL=0
PA_UI_ETAPA_N=0

# As margens do tema, já em espaços, e a largura das linhas. Quem
# preenche é ui_tema_aplicar.
PA_UI_M_MOLDURA=""
PA_UI_M_TITULO=""
PA_UI_M_ITEM=""
PA_UI_M_DETALHE=""
PA_UI_LARGURA_LINHA=0

# ui_tema_aplicar
#
# Calcula o que é derivado do tema. Roda quando este arquivo é
# carregado e de novo no ui_init, para valer também quando um tema é
# carregado por cima deste, como faz o docs/visual/previa.sh.
ui_tema_aplicar() {
	printf -v PA_UI_M_MOLDURA '%*s' "$PA_TEMA_MARGEM_MOLDURA" ''
	printf -v PA_UI_M_TITULO '%*s' "$PA_TEMA_MARGEM_TITULO" ''
	printf -v PA_UI_M_ITEM '%*s' "$PA_TEMA_MARGEM_ITEM" ''
	printf -v PA_UI_M_DETALHE '%*s' "$((PA_TEMA_MARGEM_ITEM + 2))" ''

	# As linhas que separam as etapas fecham na mesma coluna do
	# cabeçalho. Na caixa isso inclui as duas bordas.
	PA_UI_LARGURA_LINHA="$PA_TEMA_LARGURA"
	if [[ "$PA_TEMA_CABECALHO" == "caixa" ]]; then
		PA_UI_LARGURA_LINHA=$((PA_TEMA_LARGURA + 2))
	fi
}

ui_tema_aplicar

# Coluna onde os valores do resumo começam, em caracteres.
PA_RESUMO_COLUNA=20

# ------------------------------------------------------------
# Inicialização
# ------------------------------------------------------------

# ui_init [nao_interativo]
#
# Liga cores quando a saída é um terminal, respeitando a
# convenção NO_COLOR (https://no-color.org).
#
# O modo interativo cai sozinho quando stdin não é terminal.
# Sem isso, um `curl | bash` (que o tutorial desaconselha mas
# que alguém vai tentar) leria EOF em cada pergunta e adotaria
# todos os defaults em silêncio.
ui_init() {
	local nao_interativo="${1:-0}"

	ui_tema_aplicar

	if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-dumb}" != "dumb" ]]; then
		local esc=$'\033['
		PA_COR_RESET="${esc}0m"
		PA_COR_OK="${esc}${PA_TEMA_COR_OK}m"
		PA_COR_AVISO="${esc}${PA_TEMA_COR_AVISO}m"
		PA_COR_ERRO="${esc}${PA_TEMA_COR_ERRO}m"
		PA_COR_DESTAQUE="${esc}${PA_TEMA_COR_DESTAQUE}m"

		# A cor da marca só existe na paleta de 256 cores. Terminal
		# que não a anuncia recebe a das 8 cores básicas.
		if [[ "${TERM}" == *256color* ]]; then
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA}m"
		else
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA_BASICA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA_BASICA}m"
		fi
	fi

	if [[ "$nao_interativo" == "1" ]]; then
		PA_INTERATIVO=0
	elif [[ -t 0 ]]; then
		PA_INTERATIVO=1
	else
		PA_INTERATIVO=0
	fi

	# Guarda o modo do terminal e promete devolvê-lo.
	#
	# O ui_descartar_entrada troca o modo por alguns
	# milissegundos e devolve em seguida. O trap cobre a morte
	# dentro dessa janela: um Ctrl-C ali deixaria o terminal sem
	# edição de linha depois de o script sair, e a pessoa não
	# teria como saber por que o Backspace parou de funcionar.
	if ui_interativo; then
		PA_TERMINAL_MODO="$(stty -g 2>/dev/null || true)"
		[[ -n "$PA_TERMINAL_MODO" ]] &&
			trap ui_restaurar_terminal EXIT
	fi
}

# ------------------------------------------------------------
# Ctrl-C
# ------------------------------------------------------------

# Etapa em andamento, guardada por ui_passo e ui_secao, e o que o
# tratador do Ctrl-C precisa saber para dizer algo útil.
PA_UI_ETAPA=""
PA_UI_ALTEROU=0
PA_UI_DICA_INTERRUPCAO=()
PA_UI_FD_TELA=1

# ui_tratar_interrupcao <linhas da dica...>
#
# Cada instalador chama depois do ui_init, com a dica do que fazer
# para continuar. O menu não chama: o filho que ele roda morre com
# 130, e o menu já mostra "interrompido" e volta para a lista.
#
# Até 2026-10-22 o Ctrl-C matava o instalador sem imprimir nada:
# medido num pty, a tela terminava no "^C". A pessoa não sabia em
# que etapa tinha parado, nem se rodar de novo era seguro.
ui_tratar_interrupcao() {
	PA_UI_DICA_INTERRUPCAO=("$@")

	# Cópia da saída de agora, que é a tela. Ver ui_mensagem_interrupcao.
	exec {PA_UI_FD_TELA}>&1

	trap ui_ao_interromper INT
}

# ui_marcar_alteracao
#
# Chamada pelo instalador quando começa a mexer na máquina. Antes
# disso, o Ctrl-C pode dizer que nada foi alterado.
ui_marcar_alteracao() {
	PA_UI_ALTEROU=1
}

# ui_ao_interromper
#
# Sai com 130, o código de quem morre por SIGINT, para o menu
# continuar reconhecendo a interrupção. O trap de EXIT do ui_init
# roda em seguida e devolve o terminal.
ui_ao_interromper() {
	trap - INT
	ui_mensagem_interrupcao >&"$PA_UI_FD_TELA" 2>&1
	exit 130
}

# ui_mensagem_interrupcao
#
# Escrita sempre na cópia da saída guardada por
# ui_tratar_interrupcao, e não na saída do momento. O trap roda
# com os redirecionamentos do comando interrompido ainda ativos:
# medido em 2026-10-22, o Ctrl-C caiu dentro do ui_aguardar_ate,
# que roda a checagem com >/dev/null, e a mensagem inteira foi
# para o /dev/null. A tela terminava no "^C", com saída 130.
ui_mensagem_interrupcao() {
	ui_vazio
	ui_erro "Interrompido (Ctrl-C)${PA_UI_ETAPA:+ em: ${PA_UI_ETAPA}}"

	if [[ "$PA_UI_ALTEROU" -eq 0 ]]; then
		ui_detalhe "Nada foi alterado nesta máquina ainda."
		ui_detalhe "Rode de novo quando quiser."
	else
		ui_detalhe "Nada foi desfeito: o que já foi feito continua aí."
		local linha
		for linha in "${PA_UI_DICA_INTERRUPCAO[@]}"; do
			ui_detalhe "$linha"
		done
	fi
	ui_vazio
}

# ui_restaurar_terminal
#
# Devolve o modo salvo pelo ui_init. Roda no EXIT, e por isso
# não imprime nada: no caminho de erro a mensagem útil já foi
# impressa pelo ui_fatal, e ruído depois dela atrapalha.
ui_restaurar_terminal() {
	[[ -n "${PA_TERMINAL_MODO:-}" ]] || return 0
	stty "$PA_TERMINAL_MODO" 2>/dev/null || true
	return 0
}

# ui_interativo
#
# Verdadeiro quando ainda dá para perguntar alguma coisa.
ui_interativo() {
	[[ "$PA_INTERATIVO" == "1" ]]
}

# ------------------------------------------------------------
# Primitiva de saída
# ------------------------------------------------------------

# ui_linha <texto...>
#
# Único ponto de escrita do módulo.
#
# Só o ui_fatal vai para stderr. Todo o resto fica no stdout,
# inclusive ui_aviso e ui_erro.
#
# A razão é ordem. Aviso e erro quase sempre vêm seguidos de
# ui_info e ui_detalhe explicando o que aconteceu, e separar os
# dois fluxos faz as linhas trocarem de lugar assim que a saída é
# redirecionada para um arquivo: a linha mais importante aparece
# no meio da explicação dela mesma.
#
# Visto duas vezes. Primeiro na tabela de detecção do Traefik,
# onde o aviso aparecia depois dos próprios detalhes, o que moveu
# ui_aviso para o stdout. Depois na verificação de roteamento, com
# ui_erro, o que fechou a regra.
#
# O ui_fatal é a exceção porque o bloco dele é inteiro no stderr,
# cabeçalho e ajuda juntos, então não se parte.
ui_linha() {
	printf '%s\n' "$*"
}

ui_linha_erro() {
	printf '%s\n' "$*" >&2
}

# ------------------------------------------------------------
# Mensagens
# ------------------------------------------------------------

# As margens vêm do tema. O que acontece dentro de uma etapa começa
# sempre na mesma coluna, e o detalhe de cada coisa duas colunas
# depois. Assim a marca de resultado fica sempre no mesmo lugar, e o
# texto dela alinha com o detalhe de baixo.

ui_info() {
	ui_linha "${PA_UI_M_ITEM}$*"
}

# ui_passo <texto...>
#
# O que o instalador está fazendo agora, dentro de uma etapa.
ui_passo() {
	PA_UI_ETAPA="$*"
	ui_linha "${PA_UI_M_ITEM}${PA_COR_MARCA}${PA_TEMA_SIMBOLO_PASSO}${PA_COR_RESET} ${PA_COR_DESTAQUE}$*${PA_COR_RESET}"
}

ui_ok() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_OK}${PA_TEMA_SIMBOLO_OK}${PA_COR_RESET} $*"
}

ui_aviso() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_AVISO}${PA_TEMA_SIMBOLO_AVISO}${PA_COR_RESET} $*"
}

# ui_erro <texto...>
#
# Diagnóstico que NÃO encerra o script, e por isso vai no stdout,
# junto com as linhas de ui_info e ui_detalhe que o explicam.
#
# Isso corrige um defeito de ordem: com a mensagem no stderr e a
# explicação no stdout, quem redireciona a saída para arquivo
# recebe os dois blocos embaralhados, e a linha mais importante
# aparece no meio da explicação dela mesma. Foi visto ao testar a
# verificacao de roteamento.
#
# A regra passou a ser simples: só o ui_fatal escreve no stderr,
# porque só ele encerra o script.
ui_erro() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} $*"
}

# ui_detalhe <texto...>
#
# Informação secundária: caminho de arquivo, valor detectado,
# comando sugerido. Recuada e apagada de propósito, para não
# competir com a mensagem principal.
ui_detalhe() {
	ui_linha "${PA_UI_M_DETALHE}${PA_COR_FRACA}$*${PA_COR_RESET}"
}

ui_vazio() {
	ui_linha ""
}

# ui_repetir <caractere> <vezes>
ui_repetir() {
	local preenchido
	printf -v preenchido '%*s' "$2" ''
	printf '%s' "${preenchido// /$1}"
}

ui_separador() {
	ui_linha "${PA_UI_M_MOLDURA}${PA_COR_FRACA}$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")${PA_COR_RESET}"
}

# ui_numeros <formato> <n> [total]
#
# Troca {n} e {t} de um formato do tema pelos números.
ui_numeros() {
	local texto="$1"
	texto="${texto//\{n\}/$2}"
	texto="${texto//\{t\}/${3:-}}"
	printf '%s' "$texto"
}

# ui_secao <titulo>
#
# Título sem número, para o que acontece dentro de uma etapa ou fora
# da contagem: o que foi encontrado no Traefik, uma instalação que já
# existia.
ui_secao() {
	PA_UI_ETAPA="$1"
	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${PA_TEMA_SECAO_ANTES}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}"
	if [[ "$PA_TEMA_SECAO_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ui_etapas <total>
#
# Diz quantas etapas este instalador tem e zera a contagem. O total
# é do caminho inteiro: uma etapa que não tem nada a fazer ainda
# aparece, dizendo isso, para o contador nunca pular número.
ui_etapas() {
	PA_UI_ETAPAS_TOTAL="$1"
	PA_UI_ETAPA_N=0
}

# ui_etapa <titulo>
#
# Título de etapa, com o contador no formato do tema.
ui_etapa() {
	if [[ "$PA_UI_ETAPAS_TOTAL" -eq 0 ]]; then
		ui_secao "$1"
		return 0
	fi

	PA_UI_ETAPA_N=$((PA_UI_ETAPA_N + 1))
	PA_UI_ETAPA="$1"

	local antes depois
	antes="$(ui_numeros "$PA_TEMA_ETAPA_ANTES" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"
	depois="$(ui_numeros "$PA_TEMA_ETAPA_DEPOIS" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"

	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${antes}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}${PA_COR_FRACA}${depois}${PA_COR_RESET}"
	if [[ "$PA_TEMA_ETAPA_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ------------------------------------------------------------
# Resumo
# ------------------------------------------------------------

# ui_largura <texto>
#
# Largura de exibição em caracteres.
#
# Nem `${#texto}` nem o `%-16s` do printf servem: os dois contam
# bytes quando o locale não é UTF-8, e daí todo rótulo acentuado
# desloca a coluna. Em vez de depender do locale da máquina, conta
# removendo os bytes de continuação do UTF-8, os que começam com
# 10xxxxxx, na faixa 0x80 a 0xBF.
ui_largura() {
	LC_ALL=C printf '%s' "$1" | LC_ALL=C tr -d '\200-\277' | LC_ALL=C wc -c
}

# ui_resumo <titulo> [<rotulo> <valor> <origem>]...
#
# A tela de confirmação antes de começar. Existe por dois
# motivos, e os dois são de gente, não de código: pegar domínio
# digitado errado antes de o Let's Encrypt falhar, e dar um
# momento de narrar, no vídeo, o que vai acontecer.
#
# A <origem> de cada linha é uma destas três:
#
#   informado   veio da pessoa, digitado ou por flag
#   detectado   lido desta máquina
#   padrao      valor que o script traz de fábrica
#
# Só o "informado" recebe marca na tela, e a razão vem do teste
# de 2026-09-30: o resumo mostrou um e-mail errado, fruto de
# colagem, e passou batido no meio de dez linhas todas com o
# mesmo peso visual. Detectado e padrão a pessoa não tem como
# conferir; informado é o único grupo em que ela é a fonte, e
# portanto o único em que ela pode achar o erro.
#
# A marca é um caractere, e não só cor, porque cor não existe com
# NO_COLOR nem quando a saída vai para arquivo.
ui_resumo() {
	local titulo="$1"
	shift

	ui_etapa "$titulo"

	local rotulo valor origem preenchimento marca cor reset
	local tem_informado=0

	while [[ "$#" -ge 3 ]]; do
		rotulo="$1"
		valor="${2//[[:cntrl:]]/}"
		origem="$3"
		shift 3

		preenchimento=$((PA_RESUMO_COLUNA - $(ui_largura "$rotulo")))
		[[ "$preenchimento" -lt 1 ]] && preenchimento=1

		if [[ "$origem" == "informado" ]]; then
			marca="${PA_TEMA_SIMBOLO_INFORMADO} "
			cor="$PA_COR_DESTAQUE"
			reset="$PA_COR_RESET"
			tem_informado=1
		else
			marca="  "
			cor=""
			reset=""
		fi

		printf '%s%s%s%*s%s%s%s\n' \
			"$PA_UI_M_ITEM" "$marca" "$rotulo" "$preenchimento" "" \
			"$cor" "$valor" "$reset"
	done

	# Sobra de argumento é erro de programação, não de quem roda:
	# alguém passou um par onde o formato pede trio. Falhar alto
	# aqui é melhor que imprimir um resumo incompleto na tela em
	# que a pessoa vai confiar para decidir.
	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_resumo recebeu $# argumento(s) sobrando (erro interno)."
	fi

	if [[ "$tem_informado" -eq 1 ]]; then
		ui_vazio
		ui_detalhe "${PA_TEMA_SIMBOLO_INFORMADO} veio de você. Confira estes com atenção."
	fi

	ui_vazio
}

# ui_confirmar_resumo
#
# Pergunta se pode começar, depois do resumo.
#
# O resumo é impresso sempre, inclusive com --yes: ele vale como
# registro do que foi decidido naquela execução. A pergunta é que
# não aparece no modo automático.
ui_confirmar_resumo() {
	ui_interativo || return 0

	if ui_confirmar "Posso começar?" 1; then
		return 0
	fi

	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio
	exit 0
}

# ------------------------------------------------------------
# Falha
# ------------------------------------------------------------

# ui_fatal <mensagem> [linha_de_ajuda...]
#
# Encerra com código 1. As linhas seguintes à mensagem são
# impressas como detalhe: é onde entra o "como resolver".
#
# Nunca chamar dentro de $( ). Numa substituição de comando o
# exit encerra apenas o subshell e o script segue como se nada
# tivesse acontecido. É por isso que ui_perguntar devolve o
# valor por nameref em vez de imprimir no stdout.
ui_fatal() {
	local mensagem="$1"
	shift

	# Tudo no stderr, inclusive o cabecalho: aqui o bloco inteiro
	# e o erro final, e parti-lo entre dois fluxos embaralha a
	# mensagem com a ajuda dela.
	ui_linha_erro ""
	ui_linha_erro "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} ${mensagem}"

	local ajuda
	for ajuda in "$@"; do
		ui_linha_erro "${PA_UI_M_DETALHE}${PA_COR_FRACA}${ajuda}${PA_COR_RESET}"
	done

	ui_linha_erro ""
	exit 1
}

# ------------------------------------------------------------
# Cabeçalho
# ------------------------------------------------------------

# ui_aviso_legal <margem>
#
# O aviso que o CLAUDE.md exige em toda execução. Em texto corrido,
# fora de qualquer moldura: é para ser lido, e moldura em volta de
# parágrafo atrapalha.
ui_aviso_legal() {
	local m="$1"

	ui_linha "${m}${PA_COR_AVISO}AVISO${PA_COR_RESET}"
	ui_linha "${m}Este script altera a configuração do servidor onde é executado:"
	ui_linha "${m}instala pacotes, cria containers, volumes e regras de rede."
	ui_linha "${m}Execute apenas em servidor dedicado a esta finalidade e do qual"
	ui_linha "${m}você tenha cópia de segurança."
	ui_vazio
	ui_linha "${m}O software é fornecido \"como está\", sem garantia de qualquer"
	ui_linha "${m}espécie. A Play Ahead não se responsabiliza por perda de dados,"
	ui_linha "${m}indisponibilidade ou danos decorrentes do uso."
	ui_vazio
	ui_linha "${m}Leia o código antes de executar."
}

# ui_cabecalho
#
# O logo, o que este arquivo instala, a versão, o site, a licença e o
# aviso. Imprime e faz uma pausa curta, sem pedir confirmação
# digitada: "digite concordo" travaria a instalação automatizada e
# atrapalharia a gravação do vídeo.
#
# O nome da empresa e o CNPJ não aparecem aqui, por decisão do Fabio
# em 2026-11-12. O titular da licença está no arquivo LICENSE, que é
# onde a licença MIT o exige.
#
# São três jeitos de apresentar o logo, e quem escolhe é o tema, em
# PA_TEMA_CABECALHO.
ui_cabecalho() {
	# PA_TITULO só existe no menu, que não é de ferramenta nenhuma.
	local ferramenta="${PA_TITULO:-${PA_FERRAMENTA:-Instalador}}"
	local versao="versão ${PA_VERSAO:-dev}"
	local site="playahead.com.br"
	local licenca="Licença MIT. Consulte o arquivo LICENSE."

	local margem="$PA_UI_M_TITULO"
	local traco i texto

	ui_vazio

	case "$PA_TEMA_CABECALHO" in
		caixa)
			margem="$PA_UI_M_MOLDURA"

			# Ao lado do desenho: o nome por extenso, o que este
			# arquivo instala e a versão, encostados na última linha
			# do logo.
			local ao_lado=() estilo=()
			if [[ -n "$PA_TEMA_NOME" ]]; then
				ao_lado+=("$PA_TEMA_NOME")
				estilo+=("$PA_COR_DESTAQUE")
			fi
			ao_lado+=("$ferramenta" "$versao")
			estilo+=("" "$PA_COR_FRACA")

			local coluna=0 largura
			for i in "${!PA_TEMA_LOGO[@]}"; do
				largura="$(ui_largura "${PA_TEMA_LOGO[i]}")"
				[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
			done
			coluna=$((coluna + 5))

			local altura="${#PA_TEMA_LOGO[@]}"
			[[ "${#ao_lado[@]}" -gt "$altura" ]] && altura="${#ao_lado[@]}"
			local desce=$((altura - ${#ao_lado[@]}))

			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""

			local desenho lado cor espaco pintado
			for ((i = 0; i < altura; i++)); do
				desenho="${PA_TEMA_LOGO[i]:-}"
				lado=""
				cor=""
				if [[ "$i" -ge "$desce" ]]; then
					lado="${ao_lado[i - desce]}"
					cor="${estilo[i - desce]}"
				fi

				espaco=$((coluna - $(ui_largura "$desenho")))
				printf -v texto '%s%*s%s' "$desenho" "$espaco" '' "$lado"
				printf -v pintado '%s%s%s%*s%s%s%s' \
					"$PA_COR_MARCA" "$desenho" "$PA_COR_RESET" "$espaco" '' \
					"$cor" "$lado" "$PA_COR_RESET"
				ui_moldura_linha "$PA_TEMA_LARGURA" 1 "$texto" "$pintado"
			done

			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
			ui_vazio
			ui_linha "${margem}${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		barra)
			margem="${PA_UI_M_MOLDURA}  "
			local barra="${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_BARRA}${PA_COR_RESET}"

			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${barra} ${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_linha "$barra"
			ui_linha "${barra} ${PA_COR_DESTAQUE}${ferramenta}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${versao}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		*)
			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_vazio
			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_vazio

			# O que este arquivo instala à esquerda, a versão à
			# direita. A versão termina antes do fim da linha o mesmo
			# tanto que o texto começa depois do começo dela.
			local sobra
			sobra=$((PA_TEMA_LARGURA - 2 * (PA_TEMA_MARGEM_TITULO - PA_TEMA_MARGEM_MOLDURA)))
			sobra=$((sobra - $(ui_largura "$ferramenta") - $(ui_largura "$versao")))
			[[ "$sobra" -lt 2 ]] && sobra=2
			printf -v texto '%s%s%s%*s%s%s%s' \
				"$PA_COR_DESTAQUE" "$ferramenta" "$PA_COR_RESET" "$sobra" '' \
				"$PA_COR_FRACA" "$versao" "$PA_COR_RESET"
			ui_linha "${margem}${texto}"

			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${site}   ${licenca}${PA_COR_RESET}"
			;;
	esac

	ui_vazio
	ui_aviso_legal "$margem"
	ui_vazio

	sleep 3
}

# ------------------------------------------------------------
# Perguntas
#
# Todas devolvem o valor por nameref, não pelo stdout. Assim a
# função roda no mesmo shell e ui_fatal consegue encerrar o
# script de verdade quando falta dado no modo --yes.
# ------------------------------------------------------------

# ui_descartar_entrada
#
# Joga fora o que estiver esperando no stdin.
#
# Existe por causa de colagem. No teste de 2026-09-30 a pessoa
# colou texto numa pergunta, a quebra de linha do começo da
# colagem foi lida como resposta vazia, e a sobra ficou na fila
# do terminal esperando a próxima leitura. Resultado: a resposta
# seguinte nasceu grudada na sobra, e o e-mail do admin foi
# gravado como o domínio mais o e-mail, numa string só.
#
# Descartar antes de cada pergunta é a única defesa que funciona
# aqui, porque quem digita não vê o que ficou na fila. O custo é
# que colar as várias respostas de uma vez deixa de funcionar, e
# esse custo é desejado: era exatamente o que produzia a resposta
# errada em silencio.
#
# Precisa passar o terminal para modo não canônico, e isso não é
# preciosismo: foi medido. Em modo canônico, que é o normal, a
# linha só fica disponível para leitura depois do Enter. Uma
# sobra de colagem sem Enter no fim fica parada no buffer do
# terminal, onde `read -t 0` não a vê, e o descarte não descarta
# nada. Testado num pty: com `read -t 0` sozinho, a sobra
# "testemautic.colado.com" continuou grudando na resposta
# seguinte, exatamente como no teste de 2026-09-30.
#
# Com -icanon cada caractere fica disponível na hora, e a sobra
# parcial aparece para o descarte.
#
# O echo fica ligado de propósito. Se o script morrer entre o
# stty de ida e o de volta, um terminal sem icanon ainda mostra o
# que a pessoa digita; sem echo ela digitaria no escuro. O
# ui_init também registra um trap de EXIT que devolve o modo
# original, para o caso de a morte acontecer aqui dentro.
#
# O contador existe para o laço nunca ser infinito.
ui_descartar_entrada() {
	ui_interativo || return 0

	local modo
	modo="$(stty -g 2>/dev/null)" || return 0

	stty -icanon min 0 time 0 2>/dev/null || {
		stty "$modo" 2>/dev/null
		return 0
	}

	local voltas=0

	# Sem nome de variável: o que for lido cai em REPLY e morre
	# ali. Nomear uma variável só para descartar renderia um
	# aviso de valor não usado, com razão. (E comentario não pode
	# começar com a palavra shellcheck: vira diretiva e quebra o
	# build.)
	while [[ "$voltas" -lt 200 ]] && read -r -t 0 2>/dev/null; do
		read -r -n 4096 -t 0.2 2>/dev/null
		voltas=$((voltas + 1))
	done

	stty "$modo" 2>/dev/null
	return 0
}

# ui_limpar_resposta <var>
#
# Tira da resposta o que não é conteúdo: retorno de carro, que
# vem em toda colagem feita a partir do Windows, tabulação, e
# espaço nas duas pontas.
#
# Um domínio colado com retorno de carro no fim carrega o
# caractere invisível junto. Ele passa pelo validador, porque nem
# todo locale o considera espaço, e chega ao label do Traefik. O
# roteador sobe com um Host que nunca casa, e o domínio devolve
# 404 sem nada no log.
ui_limpar_resposta() {
	local -n _bruta="$1"

	# Retorno de carro, tabulação e quebra de linha, e junto com eles
	# todo caractere de controle. Um ESC colado numa resposta iria
	# para a tela de confirmação e para o quadro final, e ali vira
	# comando para o terminal: limpar a tela, trocar o título da
	# janela.
	_bruta="${_bruta//[[:cntrl:]]/}"

	# Espaço das duas pontas, sem sed e sem subshell.
	_bruta="${_bruta#"${_bruta%%[![:space:]]*}"}"
	_bruta="${_bruta%"${_bruta##*[![:space:]]}"}"
}

# ui_perguntar <var_destino> <texto> [padrao] [funcao_validadora]
#
# A validadora recebe a resposta e devolve 0 quando aceita. Ela
# mesma explica o problema na tela; aqui só repetimos a pergunta.
#
# Sem interação: adota o padrão. Não havendo padrão, é dado que
# falta, e o script para: o comportamento prometido para --yes.
ui_perguntar() {
	local -n _destino="$1"
	local texto="$2"
	local padrao="${3:-}"
	local validadora="${4:-}"

	local rotulo="$texto"
	[[ -n "$padrao" ]] && rotulo+=" ${PA_COR_FRACA}[${padrao}]${PA_COR_RESET}"

	if ! ui_interativo; then
		if [[ -z "$padrao" ]]; then
			ui_fatal \
				"Falta um dado obrigatório: ${texto}" \
				"O modo não interativo não pergunta nada." \
				"Informe o valor por flag e rode de novo."
		fi
		_destino="$padrao"
		return 0
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s: ' "$PA_UI_M_ITEM" "$rotulo"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		[[ -z "$resposta" ]] && resposta="$padrao"

		if [[ -z "$resposta" ]]; then
			ui_aviso "Este campo é obrigatório."
			continue
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino="$resposta"
		return 0
	done
}

# ui_perguntar_opcional <var_destino> <texto> [funcao_validadora]
#
# Como ui_perguntar, mas Enter também é resposta: devolve 1 e
# deixa a variável vazia. Serve para dado que o script sabe
# dispensar, como o subdomínio do Portainer.
#
# Não trata o modo automático, de propósito. Lá o vazio não seria
# escolha de ninguém, e deixar esta função decidir espalharia a
# regra do --yes por dentro do ui.sh. Quem chama confere
# ui_interativo antes e diz, com o nome da flag na tela, o que
# falta.
ui_perguntar_opcional() {
	local -n _destino_opcional="$1"
	local texto="$2"
	local validadora="${3:-}"

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[Enter pula]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		if [[ -z "$resposta" ]]; then
			_destino_opcional=""
			return 1
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino_opcional="$resposta"
		return 0
	done
}

# ui_confirmar <texto> [padrao_sim]
#
# Devolve 0 para sim. Sem interação, adota o padrão em silêncio:
# no modo --yes ninguém está lendo a tela.
ui_confirmar() {
	local texto="$1"
	local padrao_sim="${2:-0}"

	local dica="s/N"
	[[ "$padrao_sim" == "1" ]] && dica="S/n"

	if ! ui_interativo; then
		[[ "$padrao_sim" == "1" ]]
		return $?
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[%s]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$dica" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		case "${resposta,,}" in
			s | sim | y | yes) return 0 ;;
			n | nao | não | no) return 1 ;;
			"") [[ "$padrao_sim" == "1" ]] && return 0 || return 1 ;;
			*) ui_aviso "Responda s ou n." ;;
		esac
	done
}

# ui_escolher <var_destino> <texto> <opcao...>
#
# Menu numerado. Usado quando a máquina tem mais de um Traefik
# ou mais de uma rede candidata: casos em que chutar dá 404
# silencioso, então perguntar é obrigatório.
ui_escolher() {
	local -n _escolhido="$1"
	local texto="$2"
	shift 2
	local opcoes=("$@")

	if [[ "${#opcoes[@]}" -eq 0 ]]; then
		ui_fatal "ui_escolher chamada sem opções (erro interno do instalador)."
	fi

	if [[ "${#opcoes[@]}" -eq 1 ]]; then
		_escolhido="${opcoes[0]}"
		return 0
	fi

	if ! ui_interativo; then
		ui_fatal \
			"Mais de uma opção possível para: ${texto}" \
			"Encontradas: ${opcoes[*]}" \
			"O modo não interativo não escolhe sozinho." \
			"Informe o valor por flag e rode de novo."
	fi

	ui_vazio
	ui_info "$texto"

	local i
	for i in "${!opcoes[@]}"; do
		ui_linha "${PA_UI_M_DETALHE}${PA_COR_MARCA}$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "$((i + 1))")${PA_COR_RESET}  ${opcoes[i]}"
	done

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%sNúmero da opção %s[1]%s: ' \
			"$PA_UI_M_ITEM" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta
		[[ -z "$resposta" ]] && resposta=1

		if [[ "$resposta" =~ ^[0-9]+$ ]] &&
			[[ "$resposta" -ge 1 ]] &&
			[[ "$resposta" -le "${#opcoes[@]}" ]]; then
			_escolhido="${opcoes[resposta - 1]}"
			return 0
		fi

		ui_aviso "Escolha um número entre 1 e ${#opcoes[@]}."
	done
}

# ------------------------------------------------------------
# Lista
# ------------------------------------------------------------

# ui_comando <texto...>
#
# Um comando para a pessoa copiar. Recuado, e na cor normal do
# texto: o apagado do ui_detalhe é para o que se lê, não para o que
# se digita.
ui_comando() {
	ui_linha "${PA_UI_M_DETALHE}  $*"
}

# ui_lista <titulo> [<numero> <nome> <estado> <descricao>]...
#
# A lista numerada do menu. Cada item são quatro textos: o número, o
# nome, o estado (por exemplo "instalado", ou vazio) e a descrição.
# O nome sai em negrito e a descrição apagada, em colunas alinhadas
# pelo texto mais comprido de cada uma. A coluna do estado só existe
# quando algum item tem estado.
#
# O item de número 0 é a saída, e vai sem negrito.
ui_lista() {
	local titulo="$1"
	shift

	local numeros=() nomes=() estados=() descricoes=()
	while [[ "$#" -ge 4 ]]; do
		numeros+=("$1")
		nomes+=("$2")
		estados+=("$3")
		descricoes+=("$4")
		shift 4
	done

	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_lista recebeu $# argumento(s) sobrando (erro interno)."
	fi

	local i largura coluna_numero=0 coluna_nome=0 coluna_estado=0
	local rotulos=()
	for i in "${!nomes[@]}"; do
		rotulos+=("$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "${numeros[i]}")")

		largura="$(ui_largura "${rotulos[i]}")"
		[[ "$largura" -gt "$coluna_numero" ]] && coluna_numero="$largura"

		largura="$(ui_largura "${nomes[i]}")"
		[[ "$largura" -gt "$coluna_nome" ]] && coluna_nome="$largura"

		largura="$(ui_largura "${estados[i]}")"
		[[ "$largura" -gt "$coluna_estado" ]] && coluna_estado="$largura"
	done

	ui_secao "$titulo"
	if [[ "$PA_TEMA_SECAO_LINHA" -ne 1 ]]; then
		ui_vazio
	fi

	local linha negrito espaco
	for i in "${!nomes[@]}"; do
		negrito="$PA_COR_DESTAQUE"
		[[ "${numeros[i]}" == "0" ]] && negrito=""

		espaco=$((coluna_numero - $(ui_largura "${rotulos[i]}") + 2))
		printf -v linha '%s%s%s%s%*s%s%s%s' \
			"$PA_UI_M_ITEM" "$PA_COR_MARCA" "${rotulos[i]}" "$PA_COR_RESET" \
			"$espaco" '' "$negrito" "${nomes[i]}" "$PA_COR_RESET"

		if [[ -n "${estados[i]}${descricoes[i]}" ]]; then
			espaco=$((coluna_nome - $(ui_largura "${nomes[i]}") + 3))
			printf -v linha '%s%*s' "$linha" "$espaco" ''

			if [[ "$coluna_estado" -gt 0 ]]; then
				espaco=$((coluna_estado - $(ui_largura "${estados[i]}") + 3))
				printf -v linha '%s%s%*s' "$linha" "${estados[i]}" "$espaco" ''
			fi

			linha+="${PA_COR_FRACA}${descricoes[i]}${PA_COR_RESET}"
		fi

		ui_linha "$linha"
	done

	if [[ "$PA_TEMA_LISTA_FECHA" -eq 1 ]]; then
		ui_separador
	else
		ui_vazio
	fi
}

# ------------------------------------------------------------
# Esperas
# ------------------------------------------------------------

# ui_aguardar_ate <descricao> <timeout_seg> <comando...>
#
# Repete o comando até ele passar ou o tempo acabar. Devolve 0
# quando passou.
#
# É a alternativa ao `sleep 120` que o CLAUDE.md proíbe: o
# script espera a condição real, diz na tela o que está
# esperando e desiste num prazo conhecido em vez de travar.
ui_aguardar_ate() {
	local descricao="$1"
	local timeout="$2"
	shift 2

	local intervalo=3
	local decorrido=0

	# Os pontinhos só existem para quem está olhando a tela. Sem
	# terminal eles viram lixo no log, então a linha de progresso é
	# suprimida e fica só o resultado.
	#
	# Num terminal com cor, a linha dos pontinhos é apagada quando a
	# espera acaba, e o resultado ocupa o lugar dela: uma linha por
	# espera, e não duas dizendo a mesma coisa. Sem cor (NO_COLOR) o
	# script não manda código de controle nenhum, e o resultado vai
	# na linha de baixo.
	local animar=0
	local fim_da_linha=$'\n'
	if [[ "$PA_INTERATIVO" == "1" ]]; then
		animar=1
		[[ -n "$PA_COR_RESET" ]] && fim_da_linha=$'\r\033[K'
		printf '%s%s ' "$PA_UI_M_ITEM" "$descricao"
	fi

	while true; do
		if "$@" >/dev/null 2>&1; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_ok "${descricao}: pronto em ${decorrido}s"
			return 0
		fi

		if [[ "$decorrido" -ge "$timeout" ]]; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_erro "${descricao}: nada respondeu em ${timeout}s"
			return 1
		fi

		[[ "$animar" == "1" ]] && printf '.'
		sleep "$intervalo"
		decorrido=$((decorrido + intervalo))
	done
}

# ------------------------------------------------------------
# Quadro
# ------------------------------------------------------------

# ui_moldura_linha <largura interna> <fechada> <texto sem cor> <texto para a tela>
#
# Uma linha de dentro da moldura. O texto vem duas vezes: sem cor,
# para a conta do espaço que falta até a borda da direita, e como
# vai para a tela. Com a moldura aberta (fechada=0) não há borda dos
# lados nem preenchimento.
ui_moldura_linha() {
	local interna="$1" fechada="$2" simples="$3" colorido="$4"

	if [[ "$fechada" -ne 1 ]]; then
		if [[ -n "$simples" ]]; then
			ui_linha "${PA_UI_M_ITEM}${colorido}"
		else
			ui_vazio
		fi
		return 0
	fi

	local sobra=$((interna - 3 - $(ui_largura "$simples")))
	[[ "$sobra" -lt 0 ]] && sobra=0

	local linha
	printf -v linha '%s%s%s%s   %s%*s%s%s%s' \
		"$PA_UI_M_MOLDURA" "$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET" \
		"$colorido" "$sobra" '' \
		"$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET"
	ui_linha "$linha"
}

# ui_colunas
#
# Largura do terminal. Sem terminal, 80.
ui_colunas() {
	local colunas=""
	colunas="$(stty size 2>/dev/null | awk '{print $2}')" || true
	[[ "$colunas" =~ ^[0-9]+$ && "$colunas" -ge 40 ]] || colunas=80
	printf '%s\n' "$colunas"
}

# ui_quadro <titulo> [<linha>]...
#
# O que a pessoa precisa levar da tela: o endereço, o usuário, a
# senha. É o único destaque além do cabeçalho.
#
# Cada linha é um texto, ou "rótulo<TAB>valor", que sai em duas
# colunas com o valor em negrito. Linha vazia vira respiro.
#
# O tema escolhe, em PA_TEMA_QUADRO, entre "linhas" (uma linha em
# cima e outra embaixo) e "caixa" (moldura fechada).
#
# Nada é cortado. Na caixa, se uma linha não cabe, o quadro alarga;
# se o quadro alargado não cabe no terminal, as bordas dos lados
# somem e ficam só a de cima e a de baixo: uma senha partida no meio
# pela moldura seria pior que moldura nenhuma.
ui_quadro() {
	local titulo="${1//[[:cntrl:]]/}"
	shift

	# O que chega aqui pode ter vindo de fora: um e-mail lido do banco
	# numa retomada, um nome detectado no Traefik de outra pessoa.
	# Nenhum caractere de controle vai para a tela. A tabulação que
	# separa o rótulo do valor é guardada antes.
	local linhas=() linha rotulo valor largura
	for linha in "$@"; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			linhas+=("${rotulo//[[:cntrl:]]/}"$'\t'"${valor//[[:cntrl:]]/}")
		else
			linhas+=("${linha//[[:cntrl:]]/}")
		fi
	done

	local coluna=0
	local maior
	maior="$(ui_largura "$titulo")"

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		[[ "$linha" == *$'\t'* ]] || continue
		largura="$(ui_largura "${linha%%$'\t'*}")"
		[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
	done

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			largura=$((coluna + 3 + $(ui_largura "${linha#*$'\t'}")))
		else
			largura="$(ui_largura "$linha")"
		fi
		[[ "$largura" -gt "$maior" ]] && maior="$largura"
	done

	local interna="$PA_TEMA_LARGURA"
	[[ $((maior + 6)) -gt "$interna" ]] && interna=$((maior + 6))

	local fechado=1
	[[ "$PA_TEMA_QUADRO" == "caixa" ]] || fechado=0
	[[ $((interna + PA_TEMA_MARGEM_MOLDURA + 2)) -gt "$(ui_colunas)" ]] && fechado=0

	local traco
	if [[ "$fechado" -eq 1 ]]; then
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$interna")"
	else
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")"
	fi

	ui_vazio
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi

	ui_moldura_linha "$interna" "$fechado" "" ""
	ui_moldura_linha "$interna" "$fechado" "$titulo" "${PA_COR_DESTAQUE}${titulo}${PA_COR_RESET}"
	ui_moldura_linha "$interna" "$fechado" "" ""

	local simples pintado
	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			largura=$((coluna - $(ui_largura "$rotulo") + 3))
			printf -v simples '%s%*s%s' "$rotulo" "$largura" '' "$valor"
			printf -v pintado '%s%*s%s%s%s' \
				"$rotulo" "$largura" '' "$PA_COR_DESTAQUE" "$valor" "$PA_COR_RESET"
			ui_moldura_linha "$interna" "$fechado" "$simples" "$pintado"
		else
			ui_moldura_linha "$interna" "$fechado" "$linha" "$linha"
		fi
	done

	ui_moldura_linha "$interna" "$fechado" "" ""
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi
	ui_vazio
}

# ------------------------------------------------------------
# Segredos
# ------------------------------------------------------------

# ui_mascarar <segredo>
#
# Ecoa o valor com o miolo trocado por asteriscos. Serve para
# confirmar na tela que a senha certa foi usada sem imprimir a
# senha, e para o dia em que o log de execução existir.
ui_mascarar() {
	local segredo="$1"
	local tamanho="${#segredo}"

	if [[ "$tamanho" -le 8 ]]; then
		printf '%s\n' "********"
		return 0
	fi

	printf '%s********%s\n' "${segredo:0:3}" "${segredo: -2}"
}

# ============================================================
# lib/checks.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/checks.sh
# Pré-checagens e validadores.
#
# Depende de lib/ui.sh.
#
# Regra do módulo: falhar cedo, com mensagem clara em português
# e dizendo como resolver. Cada falha silenciosa aqui vira
# comentário de "não funcionou" no vídeo.
#
# Este arquivo só lê e decide. Nada aqui altera a máquina.
#
# É compartilhado pelos dois instaladores, então guarda apenas o
# que os dois usam: interpretador, privilégio, arquitetura,
# sistema operacional, memória, disco, DNS e os validadores. A
# descoberta de portas em escuta mora em lib/portas.sh, porque só
# o instalador de base precisa dela.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Ubuntu suportado no lançamento. Debian 12 entra depois de
# testado: cada SO a mais é uma matriz de teste a mais.
PA_SO_SUPORTADOS=("22.04" "24.04")

# Piso de RAM em MB.
#
# Não são 2048. Uma VPS vendida como "2 GB" reporta entre 1950 e
# 2000 MB depois do que o kernel reserva, e comparar com 2048
# reprovaria justamente as máquinas que o README promete
# suportar.
PA_RAM_MINIMA_MB=1900

# Limiar do swap em MB.
#
# Abaixo disto, e sem swap ativo, o instalador cria um swapfile de
# 2 GB.
#
# Não são 4096, pelo mesmo motivo de PA_RAM_MINIMA_MB não ser 2048:
# uma VPS vendida como "4 GB" reporta 3915 MB depois do que o kernel
# reserva, medido na máquina de teste. Comparar com 4096 daria swap
# a toda máquina de 4 GB, que não precisa.
PA_RAM_SWAP_MB=3800

# Piso de disco livre em MB. Provisório: as imagens do Mautic e
# do MariaDB somam perto de 2 GB, e o resto é folga para o banco
# crescer. O CLAUDE.md marca este número como "a medir no
# primeiro teste real".
PA_DISCO_MINIMO_MB=10240

# Faixas de CDN que fazem o domínio resolver para um IP que não
# é o da VPS sem que o DNS esteja errado.
#
# A lista fica embutida de propósito. Baixar a lista oficial a
# cada execução seria mais uma dependência de rede e mais um
# terceiro consultado, contra a promessa de que o script não
# envia nada. Fonte: https://www.cloudflare.com/ips-v4
#
# Só Cloudflare por enquanto: é o que este público usa. Fastly e
# Akamai entram se aparecerem no suporte.
PA_FAIXAS_CDN=(
	"173.245.48.0/20"
	"103.21.244.0/22"
	"103.22.200.0/22"
	"103.31.4.0/22"
	"141.101.64.0/18"
	"108.162.192.0/18"
	"190.93.240.0/20"
	"188.114.96.0/20"
	"197.234.240.0/22"
	"198.41.128.0/17"
	"162.158.0.0/15"
	"104.16.0.0/13"
	"104.24.0.0/14"
	"172.64.0.0/13"
	"131.0.72.0/22"
)

# As mesmas faixas em IPv6, para o registro AAAA de quem está atrás
# do Cloudflare com proxy. Fonte: https://www.cloudflare.com/ips-v6,
# conferida em 2026-10-27 (a de IPv4 continuava igual à de cima).
PA_FAIXAS_CDN_V6=(
	"2400:cb00::/32"
	"2606:4700::/32"
	"2803:f800::/32"
	"2405:b500::/32"
	"2405:8100::/32"
	"2a06:98c0::/29"
	"2c0f:f248::/32"
)

# Preenchidas pelas checagens, lidas pelo resto do instalador.
PA_SO_ID=""
PA_SO_VERSAO=""
PA_IP_PUBLICO=""

# Conclusão da checagem de DNS, em texto, para a tela de resumo.
# Quem lê é o orquestrador; dizer "verificado" sem dizer o que foi
# concluído não ajudaria ninguém a conferir.
PA_DNS_RESULTADO="não verificado"

# Existe para poder apontar o parser para um arquivo de exemplo
# durante os testes. Em produção nunca muda.
PA_ARQ_OS_RELEASE="/etc/os-release"

# ------------------------------------------------------------
# Interpretador
# ------------------------------------------------------------

# checks_bash
#
# O instalador usa nameref (`local -n`), que exige bash 4.3.
# Ubuntu 22.04 traz o 5.1, então isto só dispara se alguém rodar
# com `sh mautic7.sh` num sistema onde /bin/sh não é bash.
checks_bash() {
	if [[ -z "${BASH_VERSION:-}" ]]; then
		ui_fatal \
			"Este script precisa do bash." \
			"Rode com: sudo bash ${0}"
	fi

	if [[ "${BASH_VERSINFO[0]}" -lt 4 ]] ||
		{ [[ "${BASH_VERSINFO[0]}" -eq 4 ]] && [[ "${BASH_VERSINFO[1]}" -lt 3 ]]; }; then
		ui_fatal \
			"Bash ${BASH_VERSION} é antigo demais (mínimo 4.3)." \
			"Ubuntu 22.04 e 24.04 trazem o bash 5."
	fi

	ui_ok "Bash ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}"
}

# ------------------------------------------------------------
# Privilégio
# ------------------------------------------------------------

# checks_root
#
# O script exige root e **não se re-executa sozinho com sudo**.
# Num script que acabou de pedir para a pessoa ler antes de
# rodar, escalar privilégio por conta própria passa a impressão
# errada. Detecta, explica e manda rodar de novo.
checks_root() {
	if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
		ui_fatal \
			"Este script precisa de privilégio de administrador." \
			"Rode de novo assim:" \
			"" \
			"    sudo bash ${0}" \
			"" \
			"Ele não chama sudo sozinho de propósito: um script que" \
			"pede para ser lido antes de rodar não deveria escalar" \
			"privilégio por conta própria."
	fi

	ui_ok "Executando como root"
}

# ------------------------------------------------------------
# Arquitetura
# ------------------------------------------------------------

# ARM de 64 bits entrou na 0.1.1, para a VPS Ampere grátis da Oracle
# Cloud. Conferido no Docker Hub em 2026-12-10: as quatro imagens
# fixadas (Traefik, Portainer, MariaDB e Mautic) publicam arm64, e o
# repositório do Docker para Ubuntu também. Nada mais no instalador
# depende da arquitetura: o repositório do apt sai do
# `dpkg --print-architecture`, e o Docker escolhe a imagem certa.
#
# O aviso fica até uma instalação ARM passar de ponta a ponta. ARM de
# 32 bits continua de fora: o MariaDB e o Mautic não publicam imagem
# para ele.
checks_arquitetura() {
	local arq
	arq="$(uname -m)"

	case "$arq" in
		x86_64)
			ui_ok "Arquitetura x86_64"
			;;
		aarch64 | arm64)
			ui_ok "Arquitetura ${arq} (ARM de 64 bits)"
			ui_aviso "O suporte a ARM é novo e ainda não passou pelo teste completo."
			ui_detalhe "Se algo travar, anote a etapa e a mensagem da tela e avise"
			ui_detalhe "a Play Ahead: é assim que ele fica testado."
			;;
		*)
			ui_fatal \
				"Arquitetura ${arq} não é suportada." \
				"O instalador roda em x86_64 (amd64) e em ARM de 64 bits" \
				"(aarch64). As imagens do Mautic e do MariaDB não existem" \
				"para outras arquiteturas."
			;;
	esac
}

# ------------------------------------------------------------
# Oracle Cloud
# ------------------------------------------------------------

# checks_oracle
#
# Verdadeiro numa VPS da Oracle Cloud. É o mesmo sinal que o
# cloud-init usa para reconhecer a Oracle: a etiqueta do chassi,
# lida em /sys sem precisar de pacote nenhum. Como segunda prova,
# a cadeia InstanceServices, que só o firewall que vem nas imagens
# Ubuntu da Oracle tem.
#
# A Oracle importa por dois motivos, os dois sobre as portas 80 e
# 443: a lista de segurança da rede, no painel, vem fechada, e a
# imagem Ubuntu dela traz um firewall que recusa tudo que não é SSH.
checks_oracle() {
	local etiqueta=""
	etiqueta="$(cat /sys/class/dmi/id/chassis_asset_tag 2>/dev/null)" || true
	[[ "$etiqueta" == "OracleCloud.com" ]] && return 0

	grep -qs -- 'InstanceServices' /etc/iptables/rules.v4
}

# ------------------------------------------------------------
# Sistema operacional
# ------------------------------------------------------------

# checks_versao_para_numero <versao>
#
# "24.04" vira 2404, para comparar com aritmética. O 10# evita
# que "08" seja lido como octal e derrube o script.
checks_versao_para_numero() {
	local versao="$1"
	local ano="${versao%%.*}"
	local mes="${versao##*.}"

	printf '%d\n' "$((10#${ano} * 100 + 10#${mes}))"
}

# checks_e_lts <versao>
#
# LTS do Ubuntu sai em ano par, sempre em abril.
checks_e_lts() {
	local versao="$1"
	local ano="${versao%%.*}"
	local mes="${versao##*.}"

	[[ "$mes" == "04" ]] && [[ $((10#${ano} % 2)) -eq 0 ]]
}

# checks_os_release <chave>
#
# Lê uma chave do /etc/os-release sem dar source no arquivo.
#
# O arquivo foi feito para ser carregado com `.`, mas aqui não
# vale a pena: depois do build.sh todas as libs dividem o mesmo
# escopo global, e ID, VERSION_ID e PRETTY_NAME são nomes
# genéricos demais para soltar nele.
checks_os_release() {
	local chave="$1"
	local valor

	valor="$(awk -F= -v k="$chave" \
		'$1 == k {sub(/^[^=]*=/, ""); gsub(/^"|"$/, ""); print; exit}' \
		"$PA_ARQ_OS_RELEASE" 2>/dev/null)"

	printf '%s\n' "$valor"
}

# checks_sistema_operacional
#
# Ubuntu 22.04 e 24.04 passam direto. LTS mais nova que a lista
# avisa e pergunta, em vez de barrar: bloquear por padrão
# significa que o script morre sozinho no dia em que o 26.04
# sair. Qualquer outra coisa para.
checks_sistema_operacional() {
	if [[ ! -r "$PA_ARQ_OS_RELEASE" ]]; then
		ui_fatal \
			"Não consegui identificar o sistema operacional." \
			"O arquivo ${PA_ARQ_OS_RELEASE} não existe ou não pode ser lido." \
			"O instalador suporta Ubuntu 22.04 e 24.04."
	fi

	PA_SO_ID="$(checks_os_release ID)"
	PA_SO_VERSAO="$(checks_os_release VERSION_ID)"

	local nome
	nome="$(checks_os_release PRETTY_NAME)"
	[[ -z "$nome" ]] && nome="desconhecido"

	if [[ "$PA_SO_ID" != "ubuntu" ]]; then
		ui_fatal \
			"Sistema não suportado: ${nome}" \
			"O instalador suporta Ubuntu 22.04 e 24.04." \
			"Debian 12 entra numa versão futura, depois de testado."
	fi

	local suportada
	for suportada in "${PA_SO_SUPORTADOS[@]}"; do
		if [[ "$PA_SO_VERSAO" == "$suportada" ]]; then
			ui_ok "${nome}"
			return 0
		fi
	done

	local atual maior_suportada
	atual="$(checks_versao_para_numero "$PA_SO_VERSAO")"
	maior_suportada="$(checks_versao_para_numero "${PA_SO_SUPORTADOS[-1]}")"

	if [[ "$atual" -gt "$maior_suportada" ]] && checks_e_lts "$PA_SO_VERSAO"; then
		ui_aviso "${nome} é mais nova que as versões testadas."
		ui_detalhe "Testadas: Ubuntu ${PA_SO_SUPORTADOS[*]}."
		ui_detalhe "Deve funcionar, mas ninguém verificou ainda."

		if ! ui_confirmar "Continuar mesmo assim?" 1; then
			ui_fatal "Instalação cancelada."
		fi

		ui_ok "${nome} (não testada, seguindo a pedido)"
		return 0
	fi

	if [[ "$atual" -gt "$maior_suportada" ]]; then
		ui_fatal \
			"Sistema não suportado: ${nome}" \
			"Esta é uma versão intermediária do Ubuntu, com suporte curto." \
			"Use uma LTS: 22.04 ou 24.04."
	fi

	ui_fatal \
		"Sistema não suportado: ${nome}" \
		"Versão antiga demais. O instalador exige Ubuntu 22.04 ou 24.04."
}

# ------------------------------------------------------------
# Memória e disco
# ------------------------------------------------------------

checks_memoria() {
	local kb mb
	kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
	mb=$((kb / 1024))

	if [[ "$mb" -lt "$PA_RAM_MINIMA_MB" ]]; then
		ui_fatal \
			"RAM insuficiente: ${mb} MB." \
			"O mínimo é 2 GB, e 4 GB é o recomendado." \
			"Com menos que isso o Mautic é encerrado pelo sistema no" \
			"meio da instalação, sem mensagem de erro clara."
	fi

	ui_ok "RAM: ${mb} MB"

	if [[ "$mb" -lt "$PA_RAM_SWAP_MB" ]]; then
		ui_detalhe "Abaixo dos 4 GB recomendados; o swap será conferido adiante."
	fi
}

# checks_disco [caminho]
#
# Mede o sistema de arquivos que vai receber /var/lib/docker.
# Como o diretório pode não existir ainda, a medição é feita em
# /var, que existe sempre.
checks_disco() {
	local caminho="${1:-/var}"

	local mb
	mb="$(df -Pm "$caminho" | awk 'NR==2 {print $4}')"

	if [[ "$mb" -lt "$PA_DISCO_MINIMO_MB" ]]; then
		ui_fatal \
			"Espaço em disco insuficiente: ${mb} MB livres em ${caminho}." \
			"O mínimo é $((PA_DISCO_MINIMO_MB / 1024)) GB." \
			"As imagens do Mautic e do MariaDB somam perto de 2 GB, e o" \
			"resto é folga para o banco crescer."
	fi

	ui_ok "Disco livre em ${caminho}: $((mb / 1024)) GB"
}

# ------------------------------------------------------------
# Rede
# ------------------------------------------------------------

# checks_conectividade <host>
#
# Confere que dá para sair para a internet antes de gastar três
# minutos num apt que ia falhar no fim.
checks_conectividade() {
	local host="$1"

	if ! curl -fsS --max-time 15 -o /dev/null "https://${host}"; then
		ui_fatal \
			"Sem acesso a https://${host}" \
			"O instalador precisa baixar pacotes e imagens." \
			"Confira a conexão da VPS, o DNS e as regras de firewall."
	fi

	ui_ok "Conectividade com ${host}"
}

# ------------------------------------------------------------
# IP público
# ------------------------------------------------------------

# checks_ip_publico
#
# Descobre o IP local primeiro. O serviço externo é fallback
# para máquina atrás de NAT, e quando ele é usado o script diz
# na tela qual terceiro está sendo consultado: a documentação
# promete que nada é enviado, e consultar alguém carregando o IP
# da VPS merece ser anunciado.
checks_ip_publico() {
	local ip

	ip="$(ip -4 route get 1.1.1.1 2>/dev/null |
		awk '{for (i=1; i<=NF; i++) if ($i == "src") {print $(i+1); exit}}')"

	if [[ -n "$ip" ]] && ! checks_ip_privado "$ip"; then
		PA_IP_PUBLICO="$ip"
		ui_detalhe "IP público desta máquina: ${PA_IP_PUBLICO}"
		return 0
	fi

	ui_detalhe "IP local é privado; esta máquina parece estar atrás de NAT."
	ui_detalhe "Consultando https://api.ipify.org para descobrir o IP público."

	ip="$(curl -fsS --max-time 10 https://api.ipify.org 2>/dev/null || true)"

	# A resposta vem de um serviço de terceiro e vai para a tela e
	# para comparações: só serve se for um IPv4, e nada além dele.
	if [[ ! "$ip" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
		ui_aviso "Não consegui descobrir o IP público desta máquina."
		return 1
	fi

	PA_IP_PUBLICO="$ip"
	ui_detalhe "IP público desta máquina: ${PA_IP_PUBLICO}"
}

checks_ip_privado() {
	local ip="$1"

	case "$ip" in
		10.* | 127.* | 192.168.*) return 0 ;;
		172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) return 0 ;;
		169.254.*) return 0 ;;
		*) return 1 ;;
	esac
}

# checks_atras_de_nat
#
# Verdadeiro quando o IP com que esta máquina sai para a internet é
# privado, ou seja, o IP público não está em nenhuma placa de rede
# dela. É o caso da Oracle Cloud, e também o da máquina do GitHub
# que roda o teste fixo.
checks_atras_de_nat() {
	local ip
	ip="$(ip -4 route get 1.1.1.1 2>/dev/null |
		awk '{for (i=1; i<=NF; i++) if ($i == "src") {print $(i+1); exit}}')" || true

	[[ -z "$ip" ]] || checks_ip_privado "$ip"
}

# checks_alvo_local <dominio>
#
# Para onde as conferências do fim mandam o pedido ao próprio
# domínio: o próprio domínio, ou 127.0.0.1 quando a máquina está
# atrás de NAT.
#
# Numa VPS com o IP público na placa de rede, como as da
# DigitalOcean, o pedido ao próprio domínio já não sai da máquina
# (`ip route get` dá `local`). Atrás de NAT ele sairia pela internet
# e teria de voltar pela mesma VPS, e não foi confirmado que a Oracle
# faz essa volta. Sem ela, toda instalação na Oracle terminaria com
# um falso "o domínio não abre". Mandar para 127.0.0.1 mantém a
# conferência igual à da DigitalOcean: o Traefik roteia pelo nome do
# domínio, e o certificado é conferido contra ele.
checks_alvo_local() {
	if checks_atras_de_nat; then
		printf '127.0.0.1\n'
	else
		printf '%s\n' "$1"
	fi
}

# checks_curl_daqui <dominio> [argumentos do curl...]
#
# curl ao próprio domínio, com o pedido indo para checks_alvo_local.
# O --resolve troca só o endereço: o nome que vai no pedido e no
# certificado continua sendo o domínio.
checks_curl_daqui() {
	local dominio="$1"
	shift

	local alvo
	alvo="$(checks_alvo_local "$dominio")"

	local -a resolver=()
	if [[ "$alvo" != "$dominio" ]]; then
		resolver=(--resolve "${dominio}:443:${alvo}" --resolve "${dominio}:80:${alvo}")
	fi

	curl "${resolver[@]}" "$@"
}

# ------------------------------------------------------------
# CIDR
# ------------------------------------------------------------

# checks_ip_para_inteiro <ipv4>
#
# O 10# em cada octeto evita que "08" vire octal inválido.
checks_ip_para_inteiro() {
	local ip="$1"
	local a b c d

	IFS=. read -r a b c d <<<"$ip"

	printf '%u\n' "$(((10#${a} << 24) + (10#${b} << 16) + (10#${c} << 8) + 10#${d}))"
}

# checks_ip_em_faixa <ipv4> <cidr>
checks_ip_em_faixa() {
	local ip="$1"
	local cidr="$2"

	local rede="${cidr%/*}"
	local bits="${cidr#*/}"

	local ip_int rede_int mascara
	ip_int="$(checks_ip_para_inteiro "$ip")"
	rede_int="$(checks_ip_para_inteiro "$rede")"
	mascara=$((0xFFFFFFFF << (32 - bits) & 0xFFFFFFFF))

	[[ $((ip_int & mascara)) -eq $((rede_int & mascara)) ]]
}

# checks_ip_em_cdn <ipv4>
checks_ip_em_cdn() {
	local ip="$1"
	local faixa

	for faixa in "${PA_FAIXAS_CDN[@]}"; do
		if checks_ip_em_faixa "$ip" "$faixa"; then
			return 0
		fi
	done

	return 1
}

# ------------------------------------------------------------
# IPv6
# ------------------------------------------------------------

# checks_ipv6_expandir <ip>
#
# Ecoa o endereço na forma completa, 8 grupos de 4 dígitos em
# minúsculas: 2606:4700::1 vira 2606:4700:0000:...:0001. É o que
# permite comparar dois endereços escritos de jeitos diferentes e
# testar faixa sem depender de python ou de ipcalc, que não vêm no
# Ubuntu limpo. Devolve 1 para o que não for IPv6 puro.
checks_ipv6_expandir() {
	local ip="${1,,}"
	ip="${ip%%/*}"
	ip="${ip%%\%*}"

	local -a esquerda=() direita=()
	if [[ "$ip" == *"::"* ]]; then
		[[ -n "${ip%%::*}" ]] && IFS=: read -r -a esquerda <<<"${ip%%::*}"
		[[ -n "${ip#*::}" ]] && IFS=: read -r -a direita <<<"${ip#*::}"
	else
		IFS=: read -r -a esquerda <<<"$ip"
	fi

	local -a grupos=("${esquerda[@]}")
	local faltam=$((8 - ${#esquerda[@]} - ${#direita[@]}))
	local i
	for ((i = 0; i < faltam; i++)); do
		grupos+=(0)
	done
	grupos+=("${direita[@]}")

	[[ "${#grupos[@]}" -eq 8 ]] || return 1

	local saida="" grupo
	for grupo in "${grupos[@]}"; do
		[[ "$grupo" =~ ^[0-9a-f]{1,4}$ ]] || return 1
		saida+="$(printf '%04x' "0x${grupo}"):"
	done
	printf '%s\n' "${saida%:}"
}

# checks_ipv6_em_faixa <ip> <rede/bits>
checks_ipv6_em_faixa() {
	local ip rede
	ip="$(checks_ipv6_expandir "$1")" || return 1
	rede="$(checks_ipv6_expandir "${2%/*}")" || return 1
	local bits="${2#*/}"

	local -a a=() b=()
	IFS=: read -r -a a <<<"$ip"
	IFS=: read -r -a b <<<"$rede"

	local i mascara
	for ((i = 0; i < 8 && bits > 0; i++)); do
		if ((bits >= 16)); then
			[[ "${a[i]}" == "${b[i]}" ]] || return 1
			bits=$((bits - 16))
		else
			mascara=$(((0xffff << (16 - bits)) & 0xffff))
			(((0x${a[i]} & mascara) == (0x${b[i]} & mascara))) || return 1
			bits=0
		fi
	done
	return 0
}

checks_ipv6_em_cdn() {
	local faixa
	for faixa in "${PA_FAIXAS_CDN_V6[@]}"; do
		checks_ipv6_em_faixa "$1" "$faixa" && return 0
	done
	return 1
}

# checks_aaaa_do_dominio <dominio>
#
# Os IPv6 de verdade do domínio. O getent ahostsv6 devolve o IPv4
# disfarçado (::ffff:201.79.41.0) quando não existe AAAA, conferido
# na VPS em 2026-10-27, e isso não é registro AAAA nenhum.
checks_aaaa_do_dominio() {
	getent ahostsv6 "$1" 2>/dev/null |
		awk '{print tolower($1)}' | grep -v '^::ffff:' | sort -u || true
}

# checks_ipv6_desta_vps
checks_ipv6_desta_vps() {
	ip -6 addr show scope global 2>/dev/null |
		awk '/inet6/ {split($2, a, "/"); print a[1]}' || true
}

# checks_dns_aaaa <dominio> <fatal|aviso>
#
# Um AAAA que não aponta para esta VPS recebe o mesmo tratamento de
# um registro A errado, por decisão do Fabio (2026-10-22): o Let's
# Encrypt tenta o IPv6 primeiro quando ele existe, e se outro
# servidor responder ali o certificado não sai; e os visitantes com
# IPv6 chegam no servidor errado. Sem AAAA, nada a dizer. AAAA de CDN
# segue a regra do IPv4: avisa e passa.
#
# No modo fatal (domínio do Mautic) para a instalação; no modo aviso
# (Portainer) avisa e segue, como já acontece com o IPv4 dele.
checks_dns_aaaa() {
	local dominio="$1"
	local modo="$2"

	local -a aaaa=() locais=()
	mapfile -t aaaa < <(checks_aaaa_do_dominio "$dominio")
	[[ "${#aaaa[@]}" -gt 0 ]] || return 0

	mapfile -t locais < <(checks_ipv6_desta_vps)

	local -a errados=()
	local ip local_ achou cdn=0
	for ip in "${aaaa[@]}"; do
		if checks_ipv6_em_cdn "$ip"; then
			cdn=1
			continue
		fi
		achou=0
		for local_ in "${locais[@]}"; do
			[[ "$(checks_ipv6_expandir "$ip")" == "$(checks_ipv6_expandir "$local_")" ]] &&
				achou=1
		done
		[[ "$achou" -eq 1 ]] || errados+=("$ip")
	done

	if [[ "${#errados[@]}" -eq 0 ]]; then
		if [[ "$cdn" -eq 1 ]]; then
			ui_aviso "O IPv6 (AAAA) de ${dominio} também é do Cloudflare; seguindo."
		else
			ui_ok "O IPv6 (AAAA) de ${dominio} também aponta para esta VPS"
		fi
		return 0
	fi

	local desta="${locais[*]}"
	[[ -n "$desta" ]] || desta="nenhum (esta VPS não tem IPv6)"

	if [[ "$modo" == "fatal" ]]; then
		ui_fatal \
			"O domínio ${dominio} tem um registro AAAA (IPv6) que não é desta VPS." \
			"" \
			"    AAAA resolve para:  ${errados[*]}" \
			"    IPv6 desta VPS:     ${desta}" \
			"" \
			"O Let's Encrypt tenta o IPv6 primeiro quando ele existe: se outro" \
			"servidor responder ali, o certificado não é emitido, mesmo com o" \
			"registro A certo. E quem visita pelo IPv6 cai no outro servidor." \
			"" \
			"Apague o registro AAAA no seu provedor de DNS (ou aponte para o" \
			"IPv6 desta VPS) e espere a propagação. Se tiver certeza de que" \
			"está certo, rode de novo com --skip-dns-check."
	fi

	ui_aviso "${dominio} tem um registro AAAA (IPv6) que não é desta VPS."
	ui_detalhe "AAAA resolve para: ${errados[*]}"
	ui_detalhe "IPv6 desta VPS:    ${desta}"
	ui_detalhe "O Portainer vai subir, mas o certificado pode não ser emitido."
	ui_detalhe "Apague o AAAA no seu provedor de DNS, ou aponte para esta VPS."
	return 0
}

# ------------------------------------------------------------
# DNS
# ------------------------------------------------------------

# PA_DNS_RESULTADO é lida pela tela de resumo, que vive em outro
# arquivo, e uso entre arquivos não é enxergado pela análise.
# shellcheck disable=SC2034
# checks_dns <dominio>
#
# A checagem que mais economiza suporte: se o DNS aponta para
# outro lugar, o Let's Encrypt falha e a pessoa culpa o script.
#
# Usa getent, não dig: dnsutils não vem instalado no Ubuntu.
#
# O caso do Cloudflare com proxy ligado avisa em vez de barrar. O
# domínio resolve para um IP da Cloudflare, o DNS está certo, e
# abortar aqui reprovaria uma configuração correta que é comum
# neste público.
checks_dns() {
	local dominio="$1"

	local resolvidos=()
	mapfile -t resolvidos < <(getent ahostsv4 "$dominio" 2>/dev/null |
		awk '{print $1}' | sort -u)

	if [[ "${#resolvidos[@]}" -eq 0 ]]; then
		ui_fatal \
			"O domínio ${dominio} não resolve para nenhum IP." \
			"Crie um registro A apontando para ${PA_IP_PUBLICO:-o IP desta VPS}" \
			"e espere a propagação antes de rodar de novo." \
			"" \
			"Se o domínio é novo, isso costuma levar alguns minutos."
	fi

	if [[ -z "$PA_IP_PUBLICO" ]]; then
		PA_DNS_RESULTADO="não validado: IP desta VPS desconhecido"
		ui_aviso "IP público desconhecido; não dá para validar o DNS."
		ui_detalhe "Resolvido: ${resolvidos[*]}"
		checks_dns_aaaa "$dominio" fatal
		return 0
	fi

	local ip
	for ip in "${resolvidos[@]}"; do
		if [[ "$ip" == "$PA_IP_PUBLICO" ]]; then
			PA_DNS_RESULTADO="aponta para esta VPS"
			ui_ok "DNS de ${dominio} aponta para esta VPS"
			checks_dns_aaaa "$dominio" fatal
			return 0
		fi
	done

	for ip in "${resolvidos[@]}"; do
		if checks_ip_em_cdn "$ip"; then
			PA_DNS_RESULTADO="atrás de CDN, resolve para ${ip}"
			ui_aviso "${dominio} está atrás de CDN (Cloudflare)."
			ui_detalhe "Resolve para ${ip}, não para ${PA_IP_PUBLICO}."
			ui_detalhe "Isso está certo, e a instalação segue."
			ui_vazio
			ui_detalhe "Confira uma coisa no painel do Cloudflare: o modo de SSL"
			ui_detalhe "precisa estar em Full (strict). Em modo Flexible o Mautic"
			ui_detalhe "entra em laço de redirecionamento e não abre."
			ui_vazio
			checks_dns_aaaa "$dominio" fatal
			return 0
		fi
	done

	ui_fatal \
		"O domínio ${dominio} aponta para outro servidor." \
		"" \
		"    resolve para:  ${resolvidos[*]}" \
		"    esta VPS é:    ${PA_IP_PUBLICO}" \
		"" \
		"Corrija o registro A no seu provedor de DNS e espere a" \
		"propagação. Sem isso o certificado SSL não é emitido." \
		"" \
		"Se você tem certeza de que está certo, rode de novo com" \
		"--skip-dns-check."
}

# ------------------------------------------------------------
# Validadores para ui_perguntar
#
# Explicam o problema na tela e devolvem 1; ui_perguntar repete
# a pergunta.
# ------------------------------------------------------------

checks_validar_dominio() {
	local dominio="$1"

	if [[ "$dominio" =~ ^https?:// ]]; then
		ui_aviso "Informe só o domínio, sem http:// nem https://."
		return 1
	fi

	if [[ "$dominio" == *"/"* ]]; then
		ui_aviso "Informe só o domínio, sem barra nem caminho."
		return 1
	fi

	if [[ ! "$dominio" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+$ ]]; then
		ui_aviso "\"${dominio}\" não parece um domínio válido."
		ui_detalhe "Exemplo: mautic.suaempresa.com.br"
		return 1
	fi

	# Não há checagem de "isto é domínio raiz". Distinguir
	# exemplo.com.br de exemplo.com exige uma Public Suffix List,
	# e qualquer atalho fica arbitrário: contar pontos rejeitaria
	# exemplo.com.br e aceitaria exemplo.com, que é o mesmo caso.
	# Instalar na raiz é decisão de quem instala.
	return 0
}

checks_validar_email() {
	local email="$1"

	if [[ ! "$email" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[a-zA-Z]{2,}$ ]]; then
		ui_aviso "\"${email}\" não parece um e-mail válido."
		ui_detalhe "Exemplo: voce@suaempresa.com.br"
		return 1
	fi

	local parte_local="${email%@*}"
	local dominio="${email##*@}"

	# Limites do RFC 5321. Não são decoração: um valor mais longo
	# que isso quase sempre é duas coisas grudadas, que é o modo
	# como esta função falha na prática.
	if [[ "${#email}" -gt 254 ]] || [[ "${#parte_local}" -gt 64 ]]; then
		ui_aviso "Este e-mail é longo demais para ser válido."
		ui_detalhe "${#parte_local} caracteres antes do arroba, ${#email} no total."
		ui_detalhe "O limite é 64 e 254. Confira se não colou duas coisas."
		return 1
	fi

	# Ponto no começo, no fim ou dobrado. Nenhum é válido, e os
	# três aparecem quando dois valores se juntam sem separador.
	if [[ "$parte_local" == .* ]] || [[ "$parte_local" == *. ]] ||
		[[ "$email" == *..* ]] || [[ "$dominio" == .* ]]; then
		ui_aviso "\"${email}\" tem ponto fora de lugar."
		ui_detalhe "Ponto solto no começo, no fim ou dobrado não vale."
		return 1
	fi

	return 0
}

# checks_validar_nome <valor>
#
# Nome de rede, de entrypoint ou de certresolver do Traefik. Esses
# três vão parar no .env, em label de container e em YAML, e por
# isso só aceitam letra, número, ponto, hífen e sublinhado. Não
# imprime nada: quem chama sabe de onde o valor veio e diz o que
# fazer.
checks_validar_nome() {
	[[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]{0,62}$ ]]
}

# checks_validar_idioma <codigo>
#
# Código de idioma no formato do manifesto oficial do Mautic: pt_BR,
# es, fil, zh-Hans.
checks_validar_idioma() {
	[[ "$1" =~ ^[a-z]{2,3}([_-][A-Za-z]{2,8})?$ ]]
}

# checks_validar_fuso <fuso>
#
# Nome de fuso do banco de fusos: America/Sao_Paulo, UTC, Etc/GMT+3,
# America/Argentina/Buenos_Aires.
checks_validar_fuso() {
	[[ "$1" =~ ^[A-Za-z][A-Za-z0-9_+-]{1,31}(/[A-Za-z0-9_+-]{1,31}){0,2}$ ]]
}

# checks_exigir_flag <flag> <valor> <validador> <exemplo>
#
# Valor que veio por flag passa pelo mesmo validador da pergunta, e
# valor inválido para o script antes de qualquer outra coisa. Até
# 2026-11-11 só a resposta digitada era validada: o que vinha por
# flag seguia direto para o .env, para o compose e para a linha de
# comando do mautic:install. Achado da auditoria de segurança.
#
# Valor vazio passa: flag ausente não é erro aqui.
checks_exigir_flag() {
	local flag="$1" valor="$2" validador="$3" exemplo="$4"

	[[ -n "$valor" ]] || return 0
	"$validador" "$valor" && return 0

	ui_fatal \
		"O valor de ${flag} não é aceito." \
		"Exemplo do que se espera: ${flag}=${exemplo}" \
		"Nada foi alterado nesta máquina."
}

# ------------------------------------------------------------
# Orquestração
# ------------------------------------------------------------

# checks_sistema
#
# Etapa 1: o que não depende do cenário, na ordem de custo
# crescente. As checagens de porta e de DNS ficam de fora porque
# dependem do cenário detectado e do domínio informado, e são
# chamadas pelo orquestrador mais adiante.
checks_sistema() {
	ui_etapa "Conferindo o servidor"

	checks_bash
	checks_root
	checks_arquitetura
	checks_sistema_operacional
	checks_memoria
	checks_disco
}

# ============================================================
# lib/portas.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/portas.sh
# Descoberta de portas em escuta.
#
# Depende de lib/ui.sh.
#
# Vive fora de lib/checks.sh porque só o instalador de base
# precisa disto: quem decide se 80 e 443 estão livres é quem vai
# subir o Traefik. Um instalador de ferramenta chega numa máquina
# onde o proxy já ocupa as duas, legitimamente, e carregar esta
# cadeia inteira no artefato dele seria peso morto.
#
# É também o único arquivo que instala pacote fora do módulo de
# base propriamente dito, e a exceção está documentada em
# portas_instalar_iproute2.
# ============================================================

# Arquivos do procfs. Existem como variável para os testes
# poderem apontar o parser para exemplos.
PA_PORTAS_PROC_TCP=("/proc/net/tcp" "/proc/net/tcp6")

# portas_ferramenta
#
# Escolhe como listar portas em escuta, na ordem de preferência.
#
# O `ss` vem no iproute2 e está em toda imagem Ubuntu Server que
# se conhece, mas "que se conhece" não é garantia: imagem enxuta
# de provedor às vezes corta o pacote, e aí a checagem mais
# importante do cenário 1 falharia em silêncio, deixando o
# Traefik subir contra uma porta ocupada.
#
# O último recurso é /proc/net/tcp, que faz parte do procfs e
# existe em qualquer Linux. Por isso a cadeia praticamente nunca
# chega a lugar nenhum.
portas_ferramenta() {
	if command -v ss >/dev/null 2>&1; then
		printf 'ss\n'
	elif command -v netstat >/dev/null 2>&1; then
		printf 'netstat\n'
	elif [[ -r "${PA_PORTAS_PROC_TCP[0]}" ]]; then
		printf 'proc\n'
	else
		printf '\n'
	fi
}

# portas_ocupada <porta> <ferramenta>
#
# Devolve 0 quando alguém está escutando na porta.
portas_ocupada() {
	local porta="$1"
	local ferramenta="$2"

	case "$ferramenta" in
		ss)
			ss -ltn "sport = :${porta}" 2>/dev/null | grep -q LISTEN
			;;
		netstat)
			netstat -ltn 2>/dev/null |
				awk -v p="$porta" '
					NR > 2 {
						n = split($4, a, ":")
						if (a[n] == p) { encontrou = 1; exit }
					}
					END { exit !encontrou }
				'
			;;
		proc)
			portas_ocupada_proc "$porta"
			;;
		*)
			return 1
			;;
	esac
}

# portas_ocupada_proc <porta>
#
# Lê o procfs direto. O endereço local vem como hexadecimal
# ("00000000:0050"), e 0A é o estado LISTEN. Precisa olhar tcp e
# tcp6: um serviço que escuta só em IPv6 ocupa a porta do mesmo
# jeito.
portas_ocupada_proc() {
	local porta="$1"

	local hex
	printf -v hex '%04X' "$porta"

	local arquivo
	for arquivo in "${PA_PORTAS_PROC_TCP[@]}"; do
		[[ -r "$arquivo" ]] || continue

		if awk -v p="$hex" '
			$4 == "0A" {
				split($2, a, ":")
				if (a[2] == p) { encontrou = 1; exit }
			}
			END { exit !encontrou }
		' "$arquivo"; then
			return 0
		fi
	done

	return 1
}

# portas_quem_ocupa <porta> <ferramenta>
#
# Melhor esforço para nomear o processo. Serve só para a
# mensagem de erro: saber que "a porta 80 está ocupada" não
# ajuda ninguém, saber que é o apache2 resolve o problema.
portas_quem_ocupa() {
	local porta="$1"
	local ferramenta="$2"

	local quem=""

	case "$ferramenta" in
		ss)
			quem="$(ss -ltnp "sport = :${porta}" 2>/dev/null |
				awk 'NR > 1 {print $NF; exit}')"
			;;
		netstat)
			quem="$(netstat -ltnp 2>/dev/null |
				awk -v p="$porta" '
					NR > 2 {
						n = split($4, a, ":")
						if (a[n] == p) { print $NF; exit }
					}
				')"
			;;
	esac

	if [[ -z "$quem" ]]; then
		quem="processo não identificado"
		[[ "$ferramenta" == "proc" ]] &&
			quem+=" (instale o iproute2 para ver o nome)"
	fi

	printf '%s\n' "$quem"
}

# portas_instalar_iproute2
#
# Exceção à regra de que este módulo não altera a máquina.
#
# Só é chamada quando não existe ss, nem netstat, nem
# /proc/net/tcp legível, combinação que praticamente não
# acontece num Linux. Fica aqui porque a alternativa seria pular
# a checagem de portas, e subir o Traefik contra uma porta
# ocupada é exatamente o tipo de falha silenciosa que este
# projeto tenta evitar.
portas_instalar_iproute2() {
	ui_aviso "Nenhuma forma de listar portas em escuta nesta máquina."
	ui_detalhe "Instalando o iproute2 para conseguir conferir as portas 80 e 443."

	if ! sistema_apt update -qq; then
		ui_aviso "Falha ao atualizar a lista de pacotes."
		return 1
	fi

	if ! sistema_apt install -y -qq iproute2; then
		ui_aviso "Falha ao instalar o iproute2."
		return 1
	fi

	ui_ok "iproute2 instalado"
}

# portas_livres [pode_instalar]
#
# Só nos cenários 1 e 1.5. No cenário 2 o Traefik ocupa 80 e 443
# legitimamente, e esta checagem é pulada pelo orquestrador.
#
# pode_instalar=1 autoriza a instalação do iproute2 como último
# recurso. O orquestrador só passa 1 no cenário 1, onde a máquina
# vai receber pacote de qualquer jeito.
portas_livres() {
	local pode_instalar="${1:-0}"

	local ferramenta
	ferramenta="$(portas_ferramenta)"

	if [[ -z "$ferramenta" ]]; then
		if [[ "$pode_instalar" == "1" ]] && portas_instalar_iproute2; then
			ferramenta="$(portas_ferramenta)"
		fi
	fi

	if [[ -z "$ferramenta" ]]; then
		ui_fatal \
			"Não consigo conferir se as portas 80 e 443 estão livres." \
			"Não há ss, netstat nem /proc/net/tcp nesta máquina." \
			"Instale o iproute2 e rode de novo:" \
			"" \
			"    sudo apt-get install -y iproute2"
	fi

	[[ "$ferramenta" != "ss" ]] &&
		ui_detalhe "Usando ${ferramenta} para listar portas (ss indisponível)."

	local porta ocupadas=()
	for porta in 80 443; do
		if portas_ocupada "$porta" "$ferramenta"; then
			ocupadas+=("$porta")
		fi
	done

	if [[ "${#ocupadas[@]}" -eq 0 ]]; then
		ui_ok "Portas 80 e 443 livres"
		return 0
	fi

	ui_erro "Portas ocupadas: ${ocupadas[*]}"
	ui_vazio
	ui_info "Quem está ouvindo:"

	for porta in "${ocupadas[@]}"; do
		ui_detalhe "porta ${porta}: $(portas_quem_ocupa "$porta" "$ferramenta")"
	done

	ui_fatal \
		"O Traefik precisa das portas 80 e 443." \
		"Provavelmente há um Apache ou Nginx instalado direto no" \
		"sistema. Pare e desabilite o serviço, ou use uma VPS limpa." \
		"O instalador não desliga serviço de ninguém."
}

# ============================================================
# lib/sistema.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/sistema.sh
# Rotinas que mexem no sistema operacional, fora do Docker.
#
# Depende de lib/ui.sh e das constantes de lib/checks.sh.
#
# Existe para separar duas coisas que estavam se misturando:
# checks.sh lê e decide, docker.sh e traefik.sh cuidam de
# containers, e o swap não é nem um nem outro. Conforme este
# arquivo receber outras rotinas de máquina (fuso, limites de
# arquivo, ajuste de kernel), elas vêm para cá.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

PA_SWAP_ARQUIVO="/swapfile"
PA_SWAP_TAMANHO_MB=2048

# Folga exigida em disco além do próprio swapfile. Criar um swap
# que enche a partição troca um problema por outro pior.
PA_SWAP_FOLGA_MB=2048

PA_FSTAB="/etc/fstab"

# Preenchida por sistema_criar_swap, lida pelo bloco final em
# main.sh: o CLAUDE.md exige registrar no fim que o swap foi
# criado e onde. É interface pública do módulo, como PA_SO_ID e
# PA_IP_PUBLICO em checks.sh.
PA_SWAP_CRIADO=""

# ------------------------------------------------------------
# Leitura
# ------------------------------------------------------------

# sistema_ram_mb
sistema_ram_mb() {
	local kb
	kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"

	printf '%d\n' "$((kb / 1024))"
}

# sistema_tem_swap
#
# Verdadeiro havendo qualquer swap ativo, de qualquer tipo:
# arquivo, partição ou zram. Se já existe, não é problema nosso.
sistema_tem_swap() {
	local total
	total="$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)"

	[[ "${total:-0}" -gt 0 ]]
}

# sistema_disco_livre_mb <caminho>
sistema_disco_livre_mb() {
	local caminho="${1:-/}"

	df -Pm "$caminho" | awk 'NR==2 {print $4}'
}

# ------------------------------------------------------------
# Swap
# ------------------------------------------------------------

# sistema_precisa_swap
#
# Verdadeiro quando a máquina tem pouca RAM e nenhum swap.
#
# O limiar é PA_RAM_SWAP_MB, que vale 3800 e não 4096: uma VPS
# vendida como "4 GB" reporta 3915 MB depois do que o kernel
# reserva, e comparar com 4096 daria swap a toda máquina de 4 GB.
sistema_precisa_swap() {
	local ram
	ram="$(sistema_ram_mb)"

	[[ "$ram" -lt "$PA_RAM_SWAP_MB" ]] && ! sistema_tem_swap
}

# sistema_criar_swap [no_swap]
#
# Cria um swapfile de 2 GB quando a máquina precisa, anunciando
# na tela. `--no-swap` desliga, passando 1.
#
# Motivo: 2 GB é o piso do README, e MariaDB mais três containers
# PHP nesse espaço colocam o cache warmup do Symfony em risco de
# OOM. OOM não deixa mensagem clara: o container simplesmente
# morre, e essa é uma das falhas mais confusas que existem.
#
# Criar swap é aditivo, não viola a regra de nada destrutivo.
# Nunca mexe em swap que já existe e nunca reescreve o fstab
# inteiro: só acrescenta uma linha, se ela ainda não estiver lá.
sistema_criar_swap() {
	local desligado="${1:-0}"

	local ram
	ram="$(sistema_ram_mb)"

	if [[ "$desligado" == "1" ]]; then
		if sistema_precisa_swap; then
			ui_aviso "Esta máquina tem ${ram} MB de RAM e nenhum swap."
			ui_detalhe "Criação de swap desligada por --no-swap."
			ui_detalhe "Se o Mautic morrer durante a instalação, é provável"
			ui_detalhe "que seja falta de memória, e o log não vai dizer isso."
		fi
		return 0
	fi

	if sistema_tem_swap; then
		ui_ok "Swap já ativo nesta máquina"
		return 0
	fi

	if [[ "$ram" -ge "$PA_RAM_SWAP_MB" ]]; then
		ui_ok "RAM suficiente (${ram} MB); swap dispensado"
		return 0
	fi

	# Idempotência: arquivo já lá, de uma execução anterior que
	# não chegou a ativar. Reaproveita em vez de criar um segundo.
	if [[ -e "$PA_SWAP_ARQUIVO" ]]; then
		ui_aviso "${PA_SWAP_ARQUIVO} já existe, mas não está ativo."
		ui_detalhe "Tentando ativar o que já está lá, sem criar outro."
		sistema_ativar_swap
		return $?
	fi

	local livre
	livre="$(sistema_disco_livre_mb /)"

	if [[ "$livre" -lt $((PA_SWAP_TAMANHO_MB + PA_SWAP_FOLGA_MB)) ]]; then
		ui_aviso "Espaço insuficiente para criar swap: ${livre} MB livres."
		ui_detalhe "Seriam necessários $((PA_SWAP_TAMANHO_MB + PA_SWAP_FOLGA_MB)) MB."
		ui_detalhe "Seguindo sem swap. Fique atento a travamentos."
		return 0
	fi

	ui_passo "Criando swap de $((PA_SWAP_TAMANHO_MB / 1024)) GB"
	ui_detalhe "Esta máquina tem ${ram} MB de RAM e nenhum swap."
	ui_detalhe "Sem swap, o Mautic corre risco de ser encerrado pelo"
	ui_detalhe "sistema no meio da instalação, sem mensagem de erro."

	if ! sistema_alocar_swapfile; then
		ui_aviso "Não consegui criar o arquivo de swap."
		ui_detalhe "Seguindo sem ele."
		rm -f "$PA_SWAP_ARQUIVO"
		return 0
	fi

	chmod 600 "$PA_SWAP_ARQUIVO"

	if ! mkswap "$PA_SWAP_ARQUIVO" >/dev/null 2>&1; then
		ui_aviso "Falha ao formatar o arquivo de swap. Seguindo sem ele."
		rm -f "$PA_SWAP_ARQUIVO"
		return 0
	fi

	sistema_ativar_swap
}

# sistema_alocar_swapfile
#
# fallocate é instantâneo, mas não funciona em todo sistema de
# arquivos: em alguns tipos ele cria um arquivo esparso que o
# mkswap recusa. O dd é lento e sempre funciona, então fica de
# reserva.
sistema_alocar_swapfile() {
	if fallocate -l "${PA_SWAP_TAMANHO_MB}M" "$PA_SWAP_ARQUIVO" 2>/dev/null; then
		return 0
	fi

	ui_detalhe "fallocate indisponível aqui; usando dd, que é mais lento."

	dd if=/dev/zero of="$PA_SWAP_ARQUIVO" \
		bs=1M count="$PA_SWAP_TAMANHO_MB" \
		status=none 2>/dev/null
}

# sistema_ativar_swap
#
# Ativa e persiste no fstab. Sem a linha no fstab o swap some no
# primeiro reboot, e o problema volta meses depois sem ninguém
# ligar uma coisa à outra.
sistema_ativar_swap() {
	if ! swapon "$PA_SWAP_ARQUIVO" 2>/dev/null; then
		ui_aviso "Não consegui ativar o swap. Seguindo sem ele."
		return 0
	fi

	sistema_persistir_swap_fstab

	# Lida pelo bloco final em main.sh; o shellcheck não enxerga
	# esse uso analisando este arquivo sozinho.
	# shellcheck disable=SC2034
	PA_SWAP_CRIADO="$PA_SWAP_ARQUIVO"
	ui_ok "Swap de $((PA_SWAP_TAMANHO_MB / 1024)) GB ativo em ${PA_SWAP_ARQUIVO}"
}

# sistema_persistir_swap_fstab
#
# Acrescenta a linha só se ela ainda não existir. Nunca reescreve
# nem reordena o arquivo: o fstab é dos poucos arquivos em que um
# erro deixa a máquina sem subir.
sistema_persistir_swap_fstab() {
	if grep -qE "^[^#]*${PA_SWAP_ARQUIVO}[[:space:]]" "$PA_FSTAB" 2>/dev/null; then
		ui_detalhe "Já havia linha para ${PA_SWAP_ARQUIVO} no fstab."
		return 0
	fi

	if printf '%s none swap sw 0 0\n' "$PA_SWAP_ARQUIVO" >>"$PA_FSTAB"; then
		ui_detalhe "Registrado no ${PA_FSTAB}, para sobreviver a reboot."
	else
		ui_aviso "Swap ativo, mas não consegui registrar no ${PA_FSTAB}."
		ui_detalhe "Ele vai sumir no próximo reboot desta máquina."
	fi
}

# ------------------------------------------------------------
# apt, esperando a trava
# ------------------------------------------------------------

# Quanto tempo esperar a trava do apt. O primeiro boot de uma VPS
# nova roda a atualização automática do Ubuntu, e ela pode passar
# de 5 minutos.
PA_APT_ESPERA_SEG=600
PA_APT_INTERVALO_SEG=10

# sistema_apt_trava_ocupada <arquivo_de_saida>
#
# Verdadeiro quando a falha do apt foi trava presa por outro
# processo, e não erro de rede ou de pacote. As três mensagens são
# as do apt 2.8.3, medidas em 2026-10-22: a da lista de pacotes
# (update) e as duas do dpkg (install).
sistema_apt_trava_ocupada() {
	grep -q -E 'Could not get lock|Unable to lock directory|Unable to acquire the dpkg frontend lock' "$1"
}

# sistema_apt <argumentos do apt-get...>
#
# Roda o apt-get e, se a trava estiver presa, espera e tenta de
# novo, por até PA_APT_ESPERA_SEG. Devolve 0 quando o comando
# passou e 1 quando não, já tendo mostrado na tela o motivo.
#
# Por que repetir em vez de usar DPkg::Lock::Timeout: medido no apt
# 2.8.3, a opção faz o install esperar, mas o update falha em 2 s
# mesmo com ela, porque a trava dele é a de /var/lib/apt/lists, e a
# opção não cobre essa.
#
# Um erro que não é de trava falha na hora, mostrando as últimas
# linhas do apt: a mensagem antiga mandava conferir a conexão em
# qualquer caso, e a trava não tem nada a ver com a conexão.
sistema_apt() {
	# Sem plano B com nome fixo em /tmp: um nome previsível, gravado
	# por root, é convite para link simbólico.
	local saida
	if ! saida="$(mktemp)"; then
		ui_aviso "Não consegui criar um arquivo temporário. Costuma ser disco cheio."
		return 1
	fi

	local decorrido=0
	local avisou=0

	while true; do
		if DEBIAN_FRONTEND=noninteractive apt-get "$@" >"$saida" 2>&1; then
			[[ "$avisou" -eq 1 ]] && ui_ok "O apt foi liberado depois de ${decorrido}s"
			rm -f "$saida"
			return 0
		fi

		if ! sistema_apt_trava_ocupada "$saida"; then
			ui_erro "O apt-get $1 falhou. Últimas linhas:"
			local linha
			while IFS= read -r linha; do
				ui_detalhe "$linha"
			done < <(grep -v '^\s*$' "$saida" | tail -n 4)
			rm -f "$saida"
			return 1
		fi

		if [[ "$decorrido" -ge "$PA_APT_ESPERA_SEG" ]]; then
			ui_erro "O apt continuou ocupado por $((PA_APT_ESPERA_SEG / 60)) minutos."
			ui_detalhe "$(grep -m 1 -o 'held by process.*' "$saida" || true)"
			rm -f "$saida"
			return 1
		fi

		# Uma linha só na primeira vez, e de minuto em minuto depois,
		# para quem está olhando saber que não travou.
		if [[ "$avisou" -eq 0 ]]; then
			ui_aviso "O apt está ocupado por outro processo."
			ui_detalhe "$(grep -m 1 -o 'held by process.*' "$saida" || true)"
			ui_detalhe "Numa VPS nova, costuma ser a atualização automática do"
			ui_detalhe "Ubuntu. Aguardando ela liberar, por até $((PA_APT_ESPERA_SEG / 60)) minutos."
			avisou=1
		elif ((decorrido % 60 == 0)); then
			ui_detalhe "ainda aguardando o apt: ${decorrido}s"
		fi

		sleep "$PA_APT_INTERVALO_SEG"
		decorrido=$((decorrido + PA_APT_INTERVALO_SEG))
	done
}

# ============================================================
# lib/docker.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/docker.sh
# Detecção e instalação do Docker.
#
# Depende de lib/ui.sh e de checks_os_release, de lib/checks.sh.
#
# Os comandos aqui são os que rodaram na VPS de teste em
# 2026-09-01 e estão registrados em "Comandos validados em VPS"
# no CLAUDE.md. Resultado daquela execução: Docker 29.7.2,
# Compose v5.5.0, serviço enabled e active, Swarm inactive.
#
# Vale para este arquivo a mesma regra de lib/ui.sh: depois do
# build.sh tudo divide o mesmo escopo global, então todo nome
# público leva prefixo docker_ ou PA_, e não há `return` fora de
# função.
# ============================================================

# ------------------------------------------------------------
# Detecção
# ------------------------------------------------------------

docker_binario_presente() {
	command -v docker >/dev/null 2>&1
}

# docker_daemon_ok
#
# Binário presente não significa daemon de pé. Um `docker` que
# existe mas cujo serviço está parado produz erro de socket que
# não diz nada para quem está começando.
docker_daemon_ok() {
	docker info >/dev/null 2>&1
}

# docker_presente
#
# O que a detecção de cenário considera "Docker presente":
# binário instalado e daemon respondendo.
docker_presente() {
	docker_binario_presente && docker_daemon_ok
}

docker_compose_presente() {
	docker compose version >/dev/null 2>&1
}

# docker_swarm_ativo
#
# Verdadeiro quando a máquina está em Swarm, como manager ou
# worker. O estado "pending" também conta: a máquina já saiu do
# Compose puro.
docker_swarm_ativo() {
	local estado
	estado="$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)"

	[[ "$estado" == "active" || "$estado" == "pending" ]]
}

# docker_checar_swarm
#
# O instalador assume Compose puro. Suportar os dois modos dobra
# a superfície de bug: `depends_on` com `condition:
# service_healthy` é ignorado no Swarm, e rede overlay só aceita
# container externo se tiver sido criada como `attachable`.
docker_checar_swarm() {
	docker_binario_presente || return 0

	if docker_swarm_ativo; then
		ui_fatal \
			"Esta máquina está em modo Swarm." \
			"O instalador trabalha com Docker Compose puro e não se" \
			"adapta ao Swarm, onde depends_on com condition é ignorado" \
			"e rede overlay exige ser attachable." \
			"" \
			"Use uma VPS sem Swarm, ou instale o Mautic manualmente" \
			"como serviço do seu stack."
	fi
}

docker_versao() {
	docker version --format '{{.Server.Version}}' 2>/dev/null ||
		printf 'desconhecida\n'
}

docker_compose_versao() {
	docker compose version --short 2>/dev/null ||
		printf 'desconhecida\n'
}

# ------------------------------------------------------------
# Apoio ao modo de atualização
#
# Usado pelos dois instaladores, cada um para as suas stacks.
# ------------------------------------------------------------

# docker_versao_maior <a> <b>
#
# Verdadeiro quando a é mais nova que b. Compara como versão, e não
# como texto: 3.7.9 é menor que 3.7.16. Um "v" na frente é ignorado.
docker_versao_maior() {
	local uma="${1#v}" outra="${2#v}"
	[[ "$uma" != "$outra" ]] &&
		[[ "$(printf '%s\n%s\n' "$uma" "$outra" | sort -V | tail -n 1)" == "$uma" ]]
}

# docker_compose_desligado <pasta> <argumentos...>
#
# Roda `docker compose` da pasta numa sessão própria (setsid), sem
# saída na tela.
#
# Medido em 2026-10-27: a conexão SSH caiu no meio de um `up -d`, o
# comando morreu junto e a stack ficou pela metade, com container
# antigo em remoção e novo só criado. Numa sessão própria o comando
# termina mesmo que o terminal caia, e a execução seguinte encontra
# a troca feita.
docker_compose_desligado() {
	local pasta="$1"
	shift

	if command -v setsid >/dev/null 2>&1; then
		(cd "$pasta" && setsid --wait docker compose "$@" </dev/null >/dev/null 2>&1)
	else
		(cd "$pasta" && docker compose "$@" >/dev/null 2>&1)
	fi
}

# docker_imagem_do_servico <pasta> <servico>
#
# A imagem do container do serviço, parado ou não. Nada quando o
# container não existe.
docker_imagem_do_servico() {
	local id
	id="$(cd "$1" && docker compose ps -aq "$2" 2>/dev/null | head -n 1)" || true
	[[ -n "$id" ]] || return 0
	docker inspect --format '{{.Config.Image}}' "$id" 2>/dev/null || true
}

# docker_compose_registrar_hash <pasta>
#
# Guarda o sha256 do compose como o instalador o gravou. É o que
# permite ao modo de atualização dizer, antes de regravar o arquivo,
# se a pessoa mexeu nele: a alteração dela não vai junto, e ela
# precisa saber disso antes.
docker_compose_registrar_hash() {
	(cd "$1" && sha256sum docker-compose.yml >.compose.sha256) || true
}

# docker_compose_situacao <pasta>
#
# Ecoa um de: intacto, alterado, sem-registro. O último é o de
# instalação feita antes de este registro existir.
docker_compose_situacao() {
	if [[ ! -f "${1}/.compose.sha256" ]]; then
		printf 'sem-registro\n'
	elif (cd "$1" && sha256sum --status -c .compose.sha256) 2>/dev/null; then
		printf 'intacto\n'
	else
		printf 'alterado\n'
	fi
}

# ============================================================
# lib/docker_instalar.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/docker_instalar.sh
# Instalação do Docker e criação de rede.
#
# Depende de lib/ui.sh, lib/docker.sh e de checks_os_release.
#
# Só entra no instalador de base. Um instalador de ferramenta
# detecta o Docker, mas nunca o instala: se estiver faltando, ele
# manda rodar a base e encerra. Assim a instalação do Docker
# existe em um lugar só, e os próximos instaladores a herdam em
# vez de recriá-la.
# ============================================================
# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Pacotes do repositório oficial. O docker-compose-plugin é o que
# entrega `docker compose` como subcomando; o pacote antigo
# docker-compose, com hífen, é outro projeto e não serve.
PA_DOCKER_PACOTES=(
	docker-ce
	docker-ce-cli
	containerd.io
	docker-buildx-plugin
	docker-compose-plugin
)

PA_DOCKER_KEYRING="/etc/apt/keyrings/docker.asc"
PA_DOCKER_LISTA="/etc/apt/sources.list.d/docker.list"
PA_DOCKER_GPG_URL="https://download.docker.com/linux/ubuntu/gpg"

# Impressão digital da chave de assinatura do repositório do Docker,
# como está na documentação oficial de instalação
# (https://docs.docker.com/engine/install/ubuntu/):
# 9DC8 5822 9FC7 DD38 854A E2D8 8D81 803C 0EBF CD88. A mesma desde
# 2017. A chave baixada é conferida contra ela antes de o apt passar
# a confiar no repositório.
PA_DOCKER_GPG_IMPRESSAO="9DC858229FC7DD38854AE2D88D81803C0EBFCD88"
PA_DOCKER_REPO_URL="https://download.docker.com/linux/ubuntu"

# ------------------------------------------------------------
# Chave do repositório
# ------------------------------------------------------------

# docker_conferir_chave
#
# Confere a impressão digital da chave que acabou de ser baixada.
#
# É essa chave que diz ao apt em quais pacotes confiar, e ela chega
# pelo mesmo canal dos pacotes. Sem conferir, quem conseguisse
# entregar outra chave nesse endereço entregaria também os pacotes.
# Achado da auditoria de segurança de 2026-11-11.
#
# Chave diferente apaga o arquivo e para: é melhor não instalar do
# que confiar numa chave desconhecida. Sem o gpg na máquina, que é o
# caso de imagem muito enxuta, a conferência é pulada e dita na
# tela, em vez de instalar mais um pacote só para isso.
docker_conferir_chave() {
	if ! command -v gpg >/dev/null 2>&1; then
		ui_detalhe "Chave do Docker não conferida: esta máquina não tem o gpg."
		return 0
	fi

	local impressao
	impressao="$(gpg --show-keys --with-colons "$PA_DOCKER_KEYRING" 2>/dev/null |
		awk -F: '$1 == "fpr" { print $10; exit }')" || true

	if [[ "$impressao" == "$PA_DOCKER_GPG_IMPRESSAO" ]]; then
		ui_ok "Chave do repositório do Docker conferida"
		return 0
	fi

	rm -f "$PA_DOCKER_KEYRING"
	ui_fatal \
		"A chave baixada do repositório do Docker não é a esperada." \
		"" \
		"    esperada: ${PA_DOCKER_GPG_IMPRESSAO}" \
		"    baixada:  ${impressao:-ilegível}" \
		"" \
		"Nenhum pacote foi instalado. Pode ser uma interferência na" \
		"conexão, ou o Docker trocou de chave depois que este instalador" \
		"foi publicado. Confira a impressão digital em" \
		"https://docs.docker.com/engine/install/ubuntu/ e baixe a versão" \
		"mais recente do instalador."
}

# ------------------------------------------------------------
# Instalação
# ------------------------------------------------------------

# docker_instalar
#
# Método oficial de repositório, e não o script de conveniência
# do get.docker.com.
#
# Motivo, registrado no CLAUDE.md: o repositório é auditável,
# recebe atualização por `apt upgrade` junto com o resto do
# sistema, e não pede que a pessoa execute mais um script remoto
# logo depois de este instalador ter pedido para ela ler scripts
# antes de rodar.
docker_instalar() {
	ui_passo "Instalando o Docker"

	local codinome
	codinome="$(checks_os_release VERSION_CODENAME)"

	if [[ -z "$codinome" ]]; then
		ui_fatal \
			"Não consegui descobrir o codinome desta versão do Ubuntu." \
			"Sem ele não dá para montar a linha do repositório do Docker."
	fi

	export DEBIAN_FRONTEND=noninteractive

	ui_info "Atualizando a lista de pacotes"
	sistema_apt update -qq ||
		ui_fatal \
			"Falha ao atualizar a lista de pacotes." \
			"O motivo está nas linhas acima. Para ver de novo:" \
			"" \
			"    sudo apt-get update"

	ui_info "Instalando pré-requisitos"
	sistema_apt install -y -qq ca-certificates curl ||
		ui_fatal "Falha ao instalar ca-certificates e curl."

	ui_info "Adicionando a chave e o repositório oficiais do Docker"
	install -m 0755 -d /etc/apt/keyrings

	curl -fsSL "$PA_DOCKER_GPG_URL" -o "$PA_DOCKER_KEYRING" ||
		ui_fatal \
			"Falha ao baixar a chave do repositório do Docker." \
			"Origem: ${PA_DOCKER_GPG_URL}"

	docker_conferir_chave

	chmod a+r "$PA_DOCKER_KEYRING"

	printf 'deb [arch=%s signed-by=%s] %s %s stable\n' \
		"$(dpkg --print-architecture)" \
		"$PA_DOCKER_KEYRING" \
		"$PA_DOCKER_REPO_URL" \
		"$codinome" \
		>"$PA_DOCKER_LISTA"

	ui_info "Atualizando a lista com o repositório do Docker"
	sistema_apt update -qq ||
		ui_fatal \
			"Falha ao ler o repositório do Docker." \
			"Verifique ${PA_DOCKER_LISTA}"

	ui_info "Instalando Docker e o plugin do Compose"
	sistema_apt install -y -qq "${PA_DOCKER_PACOTES[@]}" ||
		ui_fatal \
			"Falha ao instalar os pacotes do Docker." \
			"Rode à mão para ver o erro:" \
			"" \
			"    apt-get install ${PA_DOCKER_PACOTES[*]}"

	# O pacote docker-ce já cria e habilita o serviço; não é
	# preciso systemctl enable --now. Confirmado no teste.
	ui_aguardar_ate "Aguardando o daemon do Docker" 60 docker_daemon_ok ||
		ui_fatal \
			"O Docker foi instalado mas o daemon não respondeu." \
			"Diagnostique com:" \
			"" \
			"    systemctl status docker" \
			"    journalctl -u docker -n 50"

	ui_ok "Docker $(docker_versao), Compose $(docker_compose_versao)"
}

# docker_garantir
#
# Ponto de entrada da etapa 7 para o Docker. Idempotente: se já
# estiver tudo lá, não mexe em nada e diz o que encontrou.
#
# Cobre também o cenário 1.5, em que o Docker existe mas o plugin
# do Compose não: caso de quem instalou pelo pacote da
# distribuição em vez do repositório oficial.
docker_garantir() {
	if docker_presente && docker_compose_presente; then
		ui_ok "Docker $(docker_versao) e Compose $(docker_compose_versao) já instalados"
		return 0
	fi

	if docker_binario_presente && ! docker_daemon_ok; then
		ui_fatal \
			"O Docker está instalado mas o daemon não responde." \
			"O instalador não mexe em serviço que já existe nesta máquina." \
			"Suba o daemon e rode de novo:" \
			"" \
			"    systemctl start docker"
	fi

	if docker_presente && ! docker_compose_presente; then
		ui_aviso "Docker presente, mas sem o plugin do Compose."
		ui_detalhe "Instalando o repositório oficial para obter o plugin."
	fi

	docker_instalar
}

# ------------------------------------------------------------
# Rede
# ------------------------------------------------------------

docker_rede_existe() {
	local nome="$1"

	docker network inspect "$nome" >/dev/null 2>&1
}

# docker_criar_rede <nome>
#
# Operação aditiva e idempotente, das permitidas pela regra de
# nada destrutivo. Rede que já existe é reaproveitada como está:
# recriar derrubaria os containers de outra pessoa que já estão
# nela.
docker_criar_rede() {
	local nome="$1"

	if docker_rede_existe "$nome"; then
		ui_ok "Rede ${nome} já existe"
		return 0
	fi

	if ! docker network create "$nome" >/dev/null 2>&1; then
		ui_fatal \
			"Falha ao criar a rede ${nome}." \
			"Rode à mão para ver o erro:" \
			"" \
			"    docker network create ${nome}"
	fi

	ui_ok "Rede ${nome} criada"
}

# ============================================================
# lib/traefik.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/traefik.sh
# Detecção do Traefik em execução.
#
# Depende de lib/ui.sh e lib/docker.sh.
#
# É compartilhado pelos dois instaladores. A base usa para não
# instalar um proxy sobre outro; o instalador de ferramenta usa
# para descobrir os nomes de rede, entrypoint e certresolver que
# precisa citar nos labels. A instalação do Traefik mora em
# lib/traefik_instalar.sh e só entra no artefato da base.
#
# É esta detecção que evita o modo de falha mais caro do projeto:
# cravar os nomes padrão faz o container subir, o Mautic
# funcionar e o domínio devolver 404 sem nenhuma mensagem.
#
# Validada em VPS contra três Traefiks: o nosso por flags de CLI,
# um de terceiro configurado por arquivo estatico com nomes
# arbitrarios, e um sem certresolver nenhum.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Redes que nunca são a rede do proxy.
PA_TRAEFIK_REDES_IGNORADAS=("bridge" "host" "none")

# Preenchidas pela detecção. Cada valor anda junto com a origem,
# porque a tela de confirmação precisa dizer de onde tirou cada
# coisa: "detectado" sem procedência não ajuda a decidir.
PA_TRAEFIK_CONTAINER=""
PA_TRAEFIK_ENTRYPOINT=""
PA_TRAEFIK_ENTRYPOINT_ORIGEM=""
PA_TRAEFIK_CERTRESOLVER=""
PA_TRAEFIK_CERTRESOLVER_ORIGEM=""
PA_TRAEFIK_NETWORK=""
PA_TRAEFIK_NETWORK_ORIGEM=""
PA_TRAEFIK_HOST_MODE=0

# ------------------------------------------------------------
# Identificação do container
# ------------------------------------------------------------

# traefik_listar_containers
#
# Identificação por imagem, como decidido: container em execução
# cuja imagem é a do Traefik.
#
# "É a do Traefik" quer dizer que o último trecho do nome, sem tag
# e sem digest, é exatamente traefik: casa com traefik:v3.7.12,
# docker.io/library/traefik e registro/qualquer/traefik:tag. Até
# 2026-10-22 bastava conter "traefik", e o traefik/whoami, imagem de
# teste da própria Traefik Labs, entrava como candidato: medido na
# VPS, o log do ACME foi procurado no container errado.
traefik_listar_containers() {
	docker ps --format '{{.Names}}\t{{.Image}}' 2>/dev/null |
		awk -F'\t' '{
			img = tolower($2)
			sub(/@.*/, "", img)
			sub(/:[^\/]*$/, "", img)
			n = split(img, parte, "/")
			if (parte[n] == "traefik") print $1
		}'
}

# traefik_detectar_container
#
# Havendo mais de um, pergunta. Havendo zero mas alguém segurando
# o 443, mostra quem é e para, sem inventar.
traefik_detectar_container() {
	local encontrados=()
	mapfile -t encontrados < <(traefik_listar_containers)

	if [[ "${#encontrados[@]}" -eq 0 ]]; then
		return 1
	fi

	ui_escolher PA_TRAEFIK_CONTAINER \
		"Mais de um Traefik em execução. Qual é o proxy desta máquina?" \
		"${encontrados[@]}"

	return 0
}

# traefik_inspect <container> <template_go>
traefik_inspect() {
	local container="$1"
	local template="$2"

	docker inspect --format "$template" "$container" 2>/dev/null || true
}

# traefik_argumentos <container>
#
# Junta Entrypoint, Cmd e Args numa linha só. Instaladores
# diferentes espalham as flags entre os três campos, e procurar
# em apenas um deles perde configuração.
traefik_argumentos() {
	local container="$1"

	traefik_inspect "$container" \
		'{{range .Config.Entrypoint}}{{.}} {{end}}{{range .Config.Cmd}}{{.}} {{end}}{{range .Args}}{{.}} {{end}}'
}

# traefik_ambiente <container>
traefik_ambiente() {
	local container="$1"

	traefik_inspect "$container" '{{range .Config.Env}}{{.}}
{{end}}'
}

# traefik_labels <container>
#
# Os $k e $v abaixo são do template do Go, não do shell: aspas
# simples são o que se quer aqui.
# shellcheck disable=SC2016
traefik_labels() {
	local container="$1"

	traefik_inspect "$container" '{{range $k, $v := .Config.Labels}}{{$k}}={{$v}}
{{end}}'
}

# traefik_config_estatica <container>
#
# Lê o arquivo de configuração de dentro do container.
#
# É a fonte que uma detecção ingênua ignora, e é justamente a que
# os instaladores populares mais usam. Quem só olha flags de CLI
# passa direto por ela e conclui que não há certresolver nenhum.
traefik_config_estatica() {
	local container="$1"
	local caminho

	for caminho in \
		/etc/traefik/traefik.yml \
		/etc/traefik/traefik.yaml \
		/traefik.yml \
		/traefik.yaml \
		/config/traefik.yml \
		/config/traefik.yaml; do
		local conteudo
		conteudo="$(docker exec "$container" cat "$caminho" 2>/dev/null || true)"

		if [[ -n "$conteudo" ]]; then
			printf '%s\n' "$conteudo"
			return 0
		fi
	done

	return 1
}

# ------------------------------------------------------------
# Entrypoint
# ------------------------------------------------------------

# traefik_detectar_entrypoint <container>
#
# Procura o entrypoint ligado à porta 443, que é o que o label do
# Mautic precisa citar. O nome fica entre "entrypoints." e
# ".address".
traefik_detectar_entrypoint() {
	local container="$1"
	local nome=""

	nome="$(traefik_argumentos "$container" |
		grep -oE -- '--entry[pP]oints\.[A-Za-z0-9_-]+\.address=:443' |
		head -1 |
		sed -E 's/.*entry[pP]oints\.([A-Za-z0-9_-]+)\.address.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="$nome"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="flags de linha de comando"
		return 0
	fi

	# O Traefik aceita configuração por variável de ambiente:
	# TRAEFIK_ENTRYPOINTS_<NOME>_ADDRESS=:443
	nome="$(traefik_ambiente "$container" |
		grep -oE '^TRAEFIK_ENTRYPOINTS_[A-Z0-9_]+_ADDRESS=:443' |
		head -1 |
		sed -E 's/^TRAEFIK_ENTRYPOINTS_(.+)_ADDRESS=.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="${nome,,}"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="variável de ambiente do container"
		return 0
	fi

	# Labels do próprio container. Muita instalação expõe o
	# dashboard do Traefik por um roteador no próprio container, e
	# esse roteador cita o entrypoint HTTPS.
	#
	# Heurística: o label pode listar vários separados por vírgula,
	# como "web,websecure", e daí não dá para saber qual é o 443.
	# Fica o último, que pela convenção é o seguro. As fontes
	# acima, que casam com address=:443, são exatas e vêm antes.
	nome="$(traefik_labels "$container" |
		grep -oE '^traefik\.http\.routers\.[A-Za-z0-9_-]+\.entry[pP]oints=.+' |
		head -1 |
		sed -E 's/.*entry[pP]oints=//' |
		tr ',' '\n' |
		tail -1 |
		tr -d '[:space:]')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="$nome"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="label do container do Traefik"
		return 0
	fi

	# Arquivo estático: bloco entryPoints com address ":443".
	local config
	if config="$(traefik_config_estatica "$container")"; then
		nome="$(printf '%s\n' "$config" |
			awk '
				/^[[:space:]]*entry[pP]oints:/ { dentro = 1; next }
				dentro && /^[^[:space:]]/      { dentro = 0 }
				dentro && /^[[:space:]]{2}[A-Za-z0-9_-]+:/ {
					gsub(/[[:space:]:]/, "", $0); atual = $0
				}
				dentro && /address:/ && /:443/ { print atual; exit }
			')"

		if [[ -n "$nome" ]]; then
			PA_TRAEFIK_ENTRYPOINT="$nome"
			PA_TRAEFIK_ENTRYPOINT_ORIGEM="arquivo estático dentro do container"
			return 0
		fi
	fi

	return 1
}

# ------------------------------------------------------------
# Certresolver
# ------------------------------------------------------------

# traefik_detectar_certresolver <container>
#
# Ausência é resposta legítima, não falha.
#
# Quem termina TLS no Cloudflare não tem certresolver nenhum, e
# preencher "letsencrypt" no chute produz um roteador que não
# sobe. É o outro lado do falso positivo de DNS tratado em
# checks.sh, e os dois precisam ser coerentes.
traefik_detectar_certresolver() {
	local container="$1"
	local nome=""

	nome="$(traefik_argumentos "$container" |
		grep -oE -- '--certificates[rR]esolvers\.[A-Za-z0-9_-]+\.acme' |
		head -1 |
		sed -E 's/.*certificates[rR]esolvers\.([A-Za-z0-9_-]+)\.acme.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="$nome"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="flags de linha de comando"
		return 0
	fi

	nome="$(traefik_ambiente "$container" |
		grep -oE '^TRAEFIK_CERTIFICATESRESOLVERS_[A-Z0-9_]+_ACME' |
		head -1 |
		sed -E 's/^TRAEFIK_CERTIFICATESRESOLVERS_(.+)_ACME.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="${nome,,}"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="variável de ambiente do container"
		return 0
	fi

	# Labels do próprio container, pelo mesmo motivo do entrypoint:
	# o roteador do dashboard costuma citar o certresolver real.
	nome="$(traefik_labels "$container" |
		grep -oE '^traefik\.http\.routers\.[A-Za-z0-9_-]+\.tls\.certresolver=[A-Za-z0-9_-]+' |
		head -1 |
		sed -E 's/.*certresolver=//')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="$nome"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="label do container do Traefik"
		return 0
	fi

	local config
	if config="$(traefik_config_estatica "$container")"; then
		nome="$(printf '%s\n' "$config" |
			awk '
				/^[[:space:]]*certificates[rR]esolvers:/ { dentro = 1; next }
				dentro && /^[^[:space:]]/                { dentro = 0 }
				dentro && /^[[:space:]]{2}[A-Za-z0-9_-]+:/ {
					gsub(/[[:space:]:]/, "", $0); print $0; exit
				}
			')"

		if [[ -n "$nome" ]]; then
			PA_TRAEFIK_CERTRESOLVER="$nome"
			PA_TRAEFIK_CERTRESOLVER_ORIGEM="arquivo estático dentro do container"
			return 0
		fi
	fi

	PA_TRAEFIK_CERTRESOLVER=""
	PA_TRAEFIK_CERTRESOLVER_ORIGEM="não encontrado"
	return 1
}

# ------------------------------------------------------------
# Rede
# ------------------------------------------------------------

# traefik_detectar_rede <container>
#
# Precedência: --providers.docker.network ganha de tudo, porque é
# a rede que o Traefik de fato usa para falar com os containers,
# mesmo estando ligado a várias.
traefik_detectar_rede() {
	local container="$1"

	local forcada
	forcada="$(traefik_argumentos "$container" |
		grep -oE -- '--providers\.docker\.network=[A-Za-z0-9_.-]+' |
		head -1 |
		sed -E 's/.*network=//')"

	if [[ -n "$forcada" ]]; then
		PA_TRAEFIK_NETWORK="$forcada"
		PA_TRAEFIK_NETWORK_ORIGEM="--providers.docker.network"
		return 0
	fi

	local modo
	modo="$(traefik_inspect "$container" '{{.HostConfig.NetworkMode}}')"

	if [[ "$modo" == "host" ]]; then
		PA_TRAEFIK_HOST_MODE=1
		PA_TRAEFIK_NETWORK=""
		PA_TRAEFIK_NETWORK_ORIGEM="container em network_mode: host"
		return 1
	fi

	local candidatas=()
	local rede
	# shellcheck disable=SC2016
	# $k é do template do Go, não do shell.
	while IFS= read -r rede; do
		[[ -z "$rede" ]] && continue

		local ignorar=0
		local reservada
		for reservada in "${PA_TRAEFIK_REDES_IGNORADAS[@]}"; do
			[[ "$rede" == "$reservada" ]] && ignorar=1
		done

		[[ "$ignorar" -eq 0 ]] && candidatas+=("$rede")
	done < <(traefik_inspect "$container" '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}
{{end}}')

	if [[ "${#candidatas[@]}" -eq 0 ]]; then
		return 1
	fi

	ui_escolher PA_TRAEFIK_NETWORK \
		"O Traefik está em mais de uma rede. Qual liga ao Mautic?" \
		"${candidatas[@]}"

	PA_TRAEFIK_NETWORK_ORIGEM="redes do container"
	return 0
}

# ------------------------------------------------------------
# Orquestração da detecção
# ------------------------------------------------------------

# traefik_detectar
#
# Preenche o que conseguir e devolve 1 quando não há Traefik.
# O que não for encontrado fica vazio, para o orquestrador
# perguntar com o padrão apenas como sugestão.
traefik_detectar() {
	if ! traefik_detectar_container; then
		return 1
	fi

	ui_ok "Traefik encontrado: ${PA_TRAEFIK_CONTAINER}"

	traefik_detectar_entrypoint "$PA_TRAEFIK_CONTAINER" || {
		PA_TRAEFIK_ENTRYPOINT=""
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="não encontrado"
	}

	traefik_detectar_certresolver "$PA_TRAEFIK_CONTAINER" || true

	traefik_detectar_rede "$PA_TRAEFIK_CONTAINER" || true

	return 0
}

# traefik_mostrar_deteccao
#
# Tabela com valor e origem de cada item. A origem existe porque
# "detectado" sozinho não permite julgar: um valor vindo das
# flags de CLI merece mais confiança que um chute em cima do
# padrão.
traefik_mostrar_deteccao() {
	ui_secao "O que encontrei no Traefik desta máquina"

	# Pelo ui_info, e não por printf direto, para a tabela começar na
	# mesma coluna do resto da tela, seja qual for o tema.
	local linha
	printf -v linha '%-16s %-24s %s' "ITEM" "VALOR" "ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"rede" \
		"${PA_TRAEFIK_NETWORK:-<não encontrada>}" \
		"$PA_TRAEFIK_NETWORK_ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"entrypoint" \
		"${PA_TRAEFIK_ENTRYPOINT:-<não encontrado>}" \
		"$PA_TRAEFIK_ENTRYPOINT_ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"certresolver" \
		"${PA_TRAEFIK_CERTRESOLVER:-<nenhum>}" \
		"$PA_TRAEFIK_CERTRESOLVER_ORIGEM"
	ui_info "$linha"

	ui_vazio

	if [[ "$PA_TRAEFIK_HOST_MODE" -eq 1 ]]; then
		ui_aviso "O Traefik está em network_mode: host."
		ui_detalhe "O label traefik.docker.network deixa de fazer sentido,"
		ui_detalhe "e o Mautic precisa ser alcançado por outro caminho."
		ui_detalhe "Informe a rede à mão com --traefik-network= se souber."
		ui_vazio
	fi

	if [[ -z "$PA_TRAEFIK_CERTRESOLVER" ]]; then
		ui_aviso "Nenhum certresolver encontrado."
		ui_detalhe "É o normal em quem termina o SSL fora da VPS, no"
		ui_detalhe "Cloudflare por exemplo. O label de certresolver será"
		ui_detalhe "omitido, e não preenchido com um palpite."
		ui_detalhe "Se estiver errado, use --traefik-certresolver=."
		ui_vazio
	fi
}

# ------------------------------------------------------------
# Conferência do certificado
# ------------------------------------------------------------

# traefik_container_em_uso
#
# Ecoa o nome do container do Traefik: o detectado, ou o primeiro
# que traefik_listar_containers encontrar. A base que acabou de
# instalar o próprio Traefik não passa pela detecção.
traefik_container_em_uso() {
	if [[ -n "$PA_TRAEFIK_CONTAINER" ]]; then
		printf '%s\n' "$PA_TRAEFIK_CONTAINER"
		return 0
	fi

	traefik_listar_containers | head -n 1
}

# traefik_certificado_valido <dominio> <url>
#
# Verdadeiro quando o certificado servido para a URL é aceito sem
# -k. Medido em 2026-10-22: com o Let's Encrypt falhando, o Traefik
# serve o "TRAEFIK DEFAULT CERT", e o curl -k devolve 200 como se
# nada tivesse acontecido. Sem -k o curl sai com 60.
#
# O %{ssl_verify_result} não serve no lugar disto: no curl 8.5.0
# do Ubuntu 24.04, junto com -k, ele devolve 20 até para um
# certificado válido.
#
# O pedido vai por checks_curl_daqui, que numa VPS atrás de NAT (a
# Oracle) o manda para esta própria máquina.
traefik_certificado_valido() {
	checks_curl_daqui "$1" -sS -o /dev/null --max-time 15 "$2" >/dev/null 2>&1
}

# traefik_conferir_certificado <dominio> <url>
#
# Segunda chamada das verificações de roteamento, feita só depois
# de a primeira (com -k) chegar na aplicação. A primeira tem de
# continuar com -k: com roteador errado ou outro site no domínio o
# Traefik também serve o certificado padrão, e sem -k o 404, que é
# o diagnóstico mais útil, viraria "certificado não emitido".
#
# Espera até 2 minutos, porque a emissão pode terminar segundos
# depois de a aplicação responder. Sem certresolver não confere:
# quem termina o TLS fora da VPS é dono do certificado, e daqui de
# dentro a resposta seria sempre o certificado padrão.
traefik_conferir_certificado() {
	local dominio="$1"
	local url="$2"

	if [[ -z "${PA_TRAEFIK_CERTRESOLVER:-}" ]]; then
		ui_detalhe "Certificado não conferido: sem certresolver, ele é de"
		ui_detalhe "quem termina o SSL fora desta VPS."
		return 0
	fi

	if ui_aguardar_ate "Conferindo o certificado de ${dominio}" 120 \
		traefik_certificado_valido "$dominio" "$url"; then
		return 0
	fi

	local emissor
	emissor="$(openssl s_client -connect "$(checks_alvo_local "$dominio"):443" -servername "$dominio" \
		</dev/null 2>/dev/null | openssl x509 -noout -issuer 2>/dev/null)" || true

	ui_aviso "O site abre, mas o certificado não é válido."
	[[ -n "$emissor" ]] && ui_detalhe "emitido por: ${emissor#issuer=}"
	ui_detalhe "O navegador vai mostrar um alerta de segurança. Costuma"
	ui_detalhe "ser o Let's Encrypt que não conseguiu emitir: DNS recém"
	ui_detalhe "apontado, porta 80 fechada no firewall do provedor, ou"
	ui_detalhe "limite de emissões do Let's Encrypt."
	if checks_oracle; then
		# Na Oracle a lista de segurança da rede vem fechada, e
		# nada aqui de dentro consegue abri-la nem enxergá-la.
		ui_vazio
		ui_info "Esta VPS é da Oracle Cloud. Confira no painel da Oracle se"
		ui_info "as portas 80 e 443 estão abertas na lista de segurança"
		ui_info "(Security List) da rede da VPS. O base.sh mostra o passo a"
		ui_info "passo no fim da instalação."
	fi
	traefik_mostrar_log_acme "$dominio"
	return 1
}

# traefik_mostrar_log_acme <dominio>
#
# Mostra na tela as linhas do log do Traefik sobre a emissão do
# certificado deste domínio, em vez de só mandar a pessoa rodar o
# comando: é ali que o Let's Encrypt diz por que recusou.
traefik_mostrar_log_acme() {
	local dominio="$1"
	local container
	container="$(traefik_container_em_uso)" || true

	ui_vazio
	if [[ -z "$container" ]]; then
		ui_detalhe "Não achei o container do Traefik para ler o log."
		return 0
	fi

	# O Traefik colore o log mesmo sem terminal, e o motivo da recusa
	# fica no fim da linha, depois da URL do Let's Encrypt: o último
	# trecho entre " :: " e a aspa que fecha o error=. Linha nesse
	# formato vira "hora  motivo"; as outras saem só sem as cores.
	local linhas
	linhas="$(docker logs --since 30m "$container" 2>&1 |
		grep -i acme | grep -F "$dominio" | tail -n 4 |
		sed -E 's/\x1b\[[0-9;]*m//g' |
		sed -E 's/^([0-9-]+T[0-9:]+)Z? .*acme: error: [0-9]+ :: .* :: ((\\"|[^"])*)".*$/\1  \2/' |
		sed -E 's/\\"/"/g' | cut -c1-220)" || true

	if [[ -z "$linhas" ]]; then
		ui_detalhe "O log do Traefik não tem linhas do ACME sobre este"
		ui_detalhe "domínio nos últimos 30 minutos."
	else
		ui_info "Log do Traefik sobre o certificado (últimos 30 min):"
		local linha
		while IFS= read -r linha; do
			ui_detalhe "$linha"
		done <<<"$linhas"
	fi

	ui_vazio
	ui_info "Para ver o log completo:"
	ui_detalhe "docker logs --since 30m ${container} 2>&1 | grep -i acme"
}

# ============================================================
# lib/traefik_instalar.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/traefik_instalar.sh
# Instalação do Traefik.
#
# Depende de lib/ui.sh, lib/portas.sh e lib/docker_instalar.sh.
#
# Só entra no instalador de base, pelo mesmo motivo do
# docker_instalar.sh: o proxy é infraestrutura compartilhada, e
# quem instala infraestrutura é a base. O instalador de ferramenta
# só detecta, para descobrir os nomes de rede, entrypoint e
# certresolver que precisa citar nos labels.
# ============================================================
# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Versão fixa da linha v3, nunca `latest`. Política de versões do
# CLAUDE.md: o proxy recebe as correções da própria linha.
#
# v3.7.19 é a última da 3.7 em 2026-11-16, conferida no Docker Hub
# e no GitHub. Atualiza dependências (quic-go, klauspost/compress,
# x/crypto), sem problema aberto citando a versão. A v3.7.17 trouxe
# correção de segurança (GHSA-xv5x-242w-7hf7).
PA_TRAEFIK_VERSAO="v3.7.19"

PA_TRAEFIK_DIR="/opt/playahead/traefik"
PA_TRAEFIK_REDE="traefik_public"

# ------------------------------------------------------------
# Instalação
# ------------------------------------------------------------

# traefik_gerar_compose <caminho> <email_acme>
#
# Decisões que este compose carrega, e o motivo de cada uma:
#
#   exposedByDefault=false  sem isso todo container da máquina
#                           vira roteador por acidente
#   redirect no entrypoint  um middleware precisaria ser citado
#                           por cada roteador; no entrypoint vale
#                           para tudo e o .env do Mautic não
#                           precisa saber que existe
#   httpchallenge           é o desafio que funciona quando o DNS
#                           acabou de ser apontado e ainda não há
#                           certificado nenhum
#   socket :ro              impede trocar o arquivo do socket, e só
#                           isso: NÃO limita a API do Docker. Medido
#                           em 2026-10-22, um container com o socket
#                           em :ro criou uma rede. Quem controla o
#                           Traefik controla o Docker; a proteção
#                           de verdade seria um proxy de socket
#                           (ver Pendências no CLAUDE.md)
traefik_gerar_compose() {
	local caminho="$1"

	cat >"$caminho" <<COMPOSE
services:
  traefik:
    image: traefik:${PA_TRAEFIK_VERSAO}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"
    command:
      - --providers.docker=true
      - --providers.docker.exposedByDefault=false
      - --entrypoints.web.address=:80
      - --entrypoints.web.http.redirections.entrypoint.to=websecure
      - --entrypoints.web.http.redirections.entrypoint.scheme=https
      - --entrypoints.websecure.address=:443
      - --certificatesresolvers.letsencrypt.acme.email=\${ACME_EMAIL}
      - --certificatesresolvers.letsencrypt.acme.storage=/letsencrypt/acme.json
      - --certificatesresolvers.letsencrypt.acme.httpchallenge=true
      - --certificatesresolvers.letsencrypt.acme.httpchallenge.entrypoint=web
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - traefik_letsencrypt:/letsencrypt
    networks:
      - ${PA_TRAEFIK_REDE}

volumes:
  traefik_letsencrypt:
    name: playahead_traefik_letsencrypt

networks:
  ${PA_TRAEFIK_REDE}:
    external: true
    name: ${PA_TRAEFIK_REDE}
COMPOSE
}

# shellcheck disable=SC2034
# traefik_instalar <email_acme>
#
# Idempotente pela regra de nada destrutivo: encontrando um
# compose nosso já no lugar, não sobrescreve. O e-mail do ACME
# vive no .env, com umask 077.
traefik_instalar() {
	local email_acme="$1"

	ui_passo "Instalando o Traefik ${PA_TRAEFIK_VERSAO}"

	docker_criar_rede "$PA_TRAEFIK_REDE"

	mkdir -p "$PA_TRAEFIK_DIR"

	local compose="${PA_TRAEFIK_DIR}/docker-compose.yml"
	local env_file="${PA_TRAEFIK_DIR}/.env"

	if [[ -f "$compose" ]]; then
		ui_ok "Compose do Traefik já existe em ${PA_TRAEFIK_DIR}"
		ui_detalhe "Não sobrescrito, conforme a regra de nada destrutivo."
	else
		traefik_gerar_compose "$compose"
		docker_compose_registrar_hash "$PA_TRAEFIK_DIR"
		ui_ok "Compose gravado em ${compose}"
	fi

	if [[ -f "$env_file" ]]; then
		ui_ok ".env do Traefik já existe"
	else
		local mascara_antiga
		mascara_antiga="$(umask)"
		umask 077
		printf 'ACME_EMAIL=%s\n' "$email_acme" >"$env_file"
		umask "$mascara_antiga"
		ui_ok ".env gravado, com o e-mail do Let's Encrypt"
	fi

	ui_info "Subindo o Traefik"
	if ! (cd "$PA_TRAEFIK_DIR" && docker compose up -d >/dev/null 2>&1); then
		ui_fatal \
			"Falha ao subir o Traefik." \
			"Rode à mão para ver o erro:" \
			"" \
			"    cd ${PA_TRAEFIK_DIR} && docker compose up -d"
	fi

	ui_aguardar_ate "Aguardando o Traefik ocupar as portas 80 e 443" 90 \
		traefik_portas_ocupadas ||
		ui_fatal \
			"O Traefik subiu mas não está ouvindo em 80 e 443." \
			"Veja o log:" \
			"" \
			"    cd ${PA_TRAEFIK_DIR} && docker compose logs traefik"

	ui_ok "Traefik ${PA_TRAEFIK_VERSAO} no ar"

	# As seis abaixo são declaradas em lib/traefik.sh e lidas por
	# traefik_mostrar_deteccao. A diretiva está no topo da função,
	# porque o shellcheck não enxerga uso entre arquivos.
	PA_TRAEFIK_NETWORK="$PA_TRAEFIK_REDE"
	PA_TRAEFIK_NETWORK_ORIGEM="instalado por este script"
	PA_TRAEFIK_ENTRYPOINT="websecure"
	PA_TRAEFIK_ENTRYPOINT_ORIGEM="instalado por este script"
	PA_TRAEFIK_CERTRESOLVER="letsencrypt"
	PA_TRAEFIK_CERTRESOLVER_ORIGEM="instalado por este script"
}

# traefik_portas_ocupadas
#
# Usa a cadeia de lib/portas.sh, para não reintroduzir a
# dependência de `ss` que aquele módulo já resolveu.
traefik_portas_ocupadas() {
	local ferramenta
	ferramenta="$(portas_ferramenta)"

	[[ -n "$ferramenta" ]] || return 1

	portas_ocupada 80 "$ferramenta" &&
		portas_ocupada 443 "$ferramenta"
}

# ============================================================

# ============================================================
# lib/cenario.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/cenario.sh
# Classificação do estado da máquina.
#
# Depende de lib/ui.sh, lib/docker.sh e lib/traefik.sh.
#
# Compartilhado pelos dois instaladores, e é a razão de existir
# como arquivo próprio: a tabela de cinco estados é o trecho que
# mais sofreria se fosse duplicada nos dois orquestradores.
#
# Este arquivo **classifica, não decide**. Ele diz em que estado a
# máquina está; o que fazer com isso é política de cada
# orquestrador. Por isso a checagem de portas 80 e 443 não está
# aqui: ela só importa para quem vai subir um proxy, e isso é
# assunto da base.
# ============================================================

# ------------------------------------------------------------
# Estado
# ------------------------------------------------------------

# Preenchidas por cenario_classificar. Não há variável com o
# "número do cenário": ninguém a lia, e estes três sinalizadores
# carregam a mesma informação sem precisar de tradução.
PA_TEM_DOCKER=0
PA_TEM_COMPOSE=0
PA_TEM_TRAEFIK=0

# ------------------------------------------------------------
# Classificação
# ------------------------------------------------------------

# cenario_classificar
#
# A tabela de estados do CLAUDE.md, reduzida ao que dá para
# afirmar só olhando Docker e Traefik:
#
#   nada instalado                    -> cenário 1
#   Docker presente, sem proxy        -> cenário 1.5
#   Docker e Traefik presentes        -> cenário 2
#
# O nome do cenário fica na mensagem de tela de cada orquestrador,
# em palavras, e não numa variável: era só rótulo.
#
# As duas linhas que abortam na tabela (portas ocupadas sem
# proxy) dependem do estado das portas, e quem as trata é o
# instalador de base, porque só ele tem motivo para querer as
# portas livres.
#
# Swarm ativo para aqui, em qualquer estado.
cenario_classificar() {
	docker_checar_swarm

	docker_presente && PA_TEM_DOCKER=1
	[[ "$PA_TEM_DOCKER" -eq 1 ]] && docker_compose_presente && PA_TEM_COMPOSE=1

	if [[ "$PA_TEM_DOCKER" -eq 1 ]] && traefik_detectar; then
		PA_TEM_TRAEFIK=1
	fi

}

# cenario_base_completa
#
# Verdadeiro quando a base já está inteira: Docker, plugin do
# Compose e um Traefik em execução.
#
# É o que um instalador de ferramenta precisa saber. Para ele não
# existem cinco estados, existem dois: a base está pronta, ou
# falta rodar a base.
cenario_base_completa() {
	[[ "$PA_TEM_DOCKER" -eq 1 ]] &&
		[[ "$PA_TEM_COMPOSE" -eq 1 ]] &&
		[[ "$PA_TEM_TRAEFIK" -eq 1 ]]
}

# cenario_faltando
#
# Ecoa, em texto, o que falta da base. Serve para a mensagem que
# manda a pessoa rodar o instalador de base: dizer "falta a base"
# é menos útil que dizer o que exatamente não está lá.
cenario_faltando() {
	local faltando=()

	[[ "$PA_TEM_DOCKER" -eq 1 ]] || faltando+=("Docker")
	[[ "$PA_TEM_COMPOSE" -eq 1 ]] || faltando+=("plugin do Docker Compose")
	[[ "$PA_TEM_TRAEFIK" -eq 1 ]] || faltando+=("Traefik")

	if [[ "${#faltando[@]}" -eq 0 ]]; then
		return 1
	fi

	local texto
	texto="$(printf '%s, ' "${faltando[@]}")"
	printf '%s\n' "${texto%, }"
}

# ============================================================
# lib/oracle.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/oracle.sh
# As portas 80 e 443 numa VPS da Oracle Cloud.
#
# Depende de lib/ui.sh e de lib/checks.sh (checks_oracle).
#
# Entrou na 0.1.1, para a VPS ARM grátis da Oracle. Lá as portas
# 80 e 443 ficam fechadas em dois lugares, e o certificado SSL só
# sai com as duas abertas nos dois:
#
# 1. A lista de segurança da rede (Security List), no painel da
#    Oracle. Ela fica fora da VPS: nada aqui de dentro consegue
#    abri-la, nem saber se está aberta. O script mostra o passo a
#    passo, antes de perguntar se pode começar e de novo no fim.
#
# 2. O firewall que vem na imagem Ubuntu da Oracle: regras de
#    iptables em /etc/iptables/rules.v4, carregadas no boot pelo
#    netfilter-persistent, que recusam tudo que não é SSH. A base
#    acrescenta duas regras, uma para a 80 e outra para a 443, antes
#    da que recusa, no arquivo e na tabela em uso. Nada mais é
#    aberto, e nada que já estava lá é tirado.
#
# Uma observação, para ninguém procurar no lugar errado: as portas
# que o Docker publica (as do Traefik) passam pela cadeia FORWARD, e
# não pela INPUT, e o Docker põe as regras dele na frente do REJECT
# da Oracle. Então o item 2 sozinho não costuma ser o que bloqueia.
# Ele é feito mesmo assim porque é o que a Oracle documenta, porque
# não depende da ordem em que o Docker e o firewall sobem, e porque
# deixa o firewall dizendo a verdade sobre o que está aberto (o
# vigia de segurança do agente de vídeo lê a cadeia INPUT).
#
# Por que não `netfilter-persistent save`: ele grava a tabela
# inteira, inclusive as regras que o Docker cria, com o IP de cada
# container. No boot seguinte elas voltariam antes do Docker, velhas.
# Por isso o arquivo é editado direto, só com as duas linhas.
# ============================================================

# 1 quando esta VPS é da Oracle. Preenchida por oracle_detectar.
PA_ORACLE=0

# Arquivos do netfilter-persistent e o comando de cada um.
PA_ORACLE_REGRAS_V4="/etc/iptables/rules.v4"
PA_ORACLE_REGRAS_V6="/etc/iptables/rules.v6"

# Sufixo da cópia do arquivo de regras de antes da mudança.
PA_ORACLE_SUFIXO_COPIA=".antes-playahead"

# oracle_detectar
#
# Etapa 2 da base. Só lê, e diz na tela o que vai ser feito.
oracle_detectar() {
	checks_oracle || return 0
	PA_ORACLE=1

	ui_ok "VPS da Oracle Cloud"

	if oracle_firewall_precisa; then
		ui_detalhe "O firewall do Ubuntu da Oracle fecha as portas 80 e 443."
		ui_detalhe "A base vai liberar só essas duas, de forma permanente."
	else
		ui_detalhe "O firewall do Ubuntu já deixa passar as portas 80 e 443."
	fi
	ui_detalhe "A lista de segurança do painel da Oracle é com você: o"
	ui_detalhe "passo a passo aparece antes da pergunta para começar."
}

# oracle_porta_aceita <arquivo> <porta>
#
# Verdadeiro quando o arquivo de regras já tem uma regra da cadeia
# INPUT aceitando a porta, sozinha (--dport 80) ou numa lista
# (--dports 22,80,443).
oracle_porta_aceita() {
	local arquivo="$1" porta="$2"

	grep -qE -- "^-A INPUT .*--dports? ([0-9:,]+,)?${porta}(,[0-9:,]+)?( .*)? -j ACCEPT" "$arquivo"
}

# oracle_arquivo_recusa <arquivo>
#
# Verdadeiro quando o arquivo tem uma regra na cadeia INPUT que
# recusa ou descarta o que sobrou. Sem ela não há o que liberar.
oracle_arquivo_recusa() {
	grep -qE -- '^-A INPUT .*-j (REJECT|DROP)' "$1"
}

# oracle_arquivo_precisa <arquivo>
oracle_arquivo_precisa() {
	local arquivo="$1"

	[[ -f "$arquivo" ]] || return 1
	oracle_arquivo_recusa "$arquivo" || return 1

	! oracle_porta_aceita "$arquivo" 80 || ! oracle_porta_aceita "$arquivo" 443
}

# oracle_firewall_precisa
oracle_firewall_precisa() {
	oracle_arquivo_precisa "$PA_ORACLE_REGRAS_V4" ||
		oracle_arquivo_precisa "$PA_ORACLE_REGRAS_V6"
}

# oracle_regra <porta>
#
# A regra no mesmo formato das que a imagem da Oracle traz para o
# SSH. Sem o "-A INPUT" da frente, para servir ao arquivo e ao
# comando.
oracle_regra() {
	printf '%s\n' "-p tcp -m state --state NEW -m tcp --dport $1 -j ACCEPT"
}

# oracle_liberar_portas
#
# Etapa 5 da base, antes do Docker. Avisa em vez de parar: a base
# segue útil sem isso, e a causa mais comum de certificado que não
# sai é a lista de segurança, que fica fora daqui de qualquer jeito.
oracle_liberar_portas() {
	[[ "$PA_ORACLE" -eq 1 ]] || return 0

	if ! oracle_firewall_precisa; then
		ui_ok "Firewall do Ubuntu já deixa passar as portas 80 e 443"
		return 0
	fi

	ui_passo "Liberando as portas 80 e 443 no firewall do Ubuntu"

	local falhou=0
	oracle_liberar_arquivo "$PA_ORACLE_REGRAS_V4" iptables || falhou=1
	oracle_liberar_arquivo "$PA_ORACLE_REGRAS_V6" ip6tables || falhou=1

	if [[ "$falhou" -eq 1 ]]; then
		ui_aviso "Não consegui liberar as portas 80 e 443 no firewall do Ubuntu."
		ui_detalhe "Para fazer à mão: abra ${PA_ORACLE_REGRAS_V4} e acrescente"
		ui_detalhe "estas duas linhas logo antes da primeira que tem REJECT:"
		ui_comando "-A INPUT $(oracle_regra 80)"
		ui_comando "-A INPUT $(oracle_regra 443)"
		ui_detalhe "Depois: sudo iptables-restore < ${PA_ORACLE_REGRAS_V4}"
		ui_detalhe "e: sudo systemctl restart docker"
		return 0
	fi

	ui_ok "Portas 80 e 443 liberadas no firewall do Ubuntu"
	ui_detalhe "Só essas duas. A regra fica em ${PA_ORACLE_REGRAS_V4} e vale"
	ui_detalhe "depois de reiniciar. A cópia de antes ficou ao lado, com o"
	ui_detalhe "final ${PA_ORACLE_SUFIXO_COPIA}."
}

# oracle_liberar_arquivo <arquivo> <iptables|ip6tables>
#
# Acrescenta as regras que faltam antes da primeira que recusa, no
# arquivo e na tabela em uso. Idempotente: porta já aceita não ganha
# outra regra, nem no arquivo, nem na tabela.
oracle_liberar_arquivo() {
	local arquivo="$1" comando="$2"

	oracle_arquivo_precisa "$arquivo" || return 0

	if ! command -v "$comando" >/dev/null 2>&1 ||
		! command -v "${comando}-restore" >/dev/null 2>&1; then
		ui_detalhe "${comando} não encontrado; ${arquivo} ficou como estava."
		return 1
	fi

	local -a portas=()
	local porta
	for porta in 80 443; do
		oracle_porta_aceita "$arquivo" "$porta" || portas+=("$porta")
	done

	# A cópia de antes é feita uma vez só: rodar de novo não pode
	# trocar a cópia original por uma já alterada.
	local copia="${arquivo}${PA_ORACLE_SUFIXO_COPIA}"
	if [[ ! -e "$copia" ]]; then
		cp -p -- "$arquivo" "$copia" || return 1
	fi

	# O arquivo novo nasce na mesma pasta, para a troca ser um
	# rename, e só substitui o antigo depois de o próprio iptables
	# dizer que ele é válido.
	local novo
	novo="$(mktemp "${arquivo}.XXXXXX")" || return 1

	local linhas=""
	for porta in "${portas[@]}"; do
		linhas+="-A INPUT $(oracle_regra "$porta")"$'\n'
	done

	# Por ENVIRON, e não por -v: o -v interpreta barra invertida e
	# não garante quebra de linha no valor em todo awk.
	PA_ORACLE_LINHAS="$linhas" awk '
		!feito && /^-A INPUT .*-j (REJECT|DROP)/ { printf "%s", ENVIRON["PA_ORACLE_LINHAS"]; feito = 1 }
		{ print }
	' "$arquivo" >"$novo"

	if ! "${comando}-restore" --test <"$novo" >/dev/null 2>&1; then
		rm -f -- "$novo"
		ui_detalhe "O ${comando} recusou o arquivo novo; ${arquivo} ficou como estava."
		return 1
	fi

	chmod --reference="$arquivo" -- "$novo" 2>/dev/null || chmod 644 -- "$novo"
	chown --reference="$arquivo" -- "$novo" 2>/dev/null || true
	mv -f -- "$novo" "$arquivo" || {
		rm -f -- "$novo"
		return 1
	}

	# Agora a tabela em uso, para valer já, sem reiniciar.
	for porta in "${portas[@]}"; do
		oracle_aplicar_agora "$comando" "$porta" || return 1
	done
}

# oracle_aplicar_agora <iptables|ip6tables> <porta>
#
# Insere a regra logo antes da primeira que recusa, na tabela em uso.
# Sem regra que recusa na tabela em uso, não há o que fazer agora:
# o arquivo já foi corrigido para o próximo boot.
oracle_aplicar_agora() {
	local comando="$1" porta="$2"
	local -a regra
	read -ra regra <<<"$(oracle_regra "$porta")"

	"$comando" -C INPUT "${regra[@]}" >/dev/null 2>&1 && return 0

	# A primeira linha do -S é a política (-P INPUT ACCEPT); as
	# outras são as regras, na ordem, e a de número N vai na linha
	# N+1.
	local posicao
	posicao="$("$comando" -S INPUT 2>/dev/null |
		awk 'NR > 1 && /-j (REJECT|DROP)/ { print NR - 1; exit }')" || true

	[[ -n "$posicao" ]] || return 0

	"$comando" -I INPUT "$posicao" "${regra[@]}"
}

# oracle_passo_a_passo
#
# O que a pessoa precisa fazer no painel da Oracle. Os nomes dos
# menus estão em inglês, como o painel mostra por padrão.
oracle_passo_a_passo() {
	[[ "$PA_ORACLE" -eq 1 ]] || return 0

	ui_vazio
	ui_aviso "No painel da Oracle, as portas 80 e 443 precisam estar abertas."
	ui_detalhe "Sem isso o certificado SSL não sai. Daqui de dentro da VPS"
	ui_detalhe "não dá para abrir, nem para saber se já estão abertas."
	ui_vazio
	ui_info "1. Entre em cloud.oracle.com e abra Compute > Instances."
	ui_info "2. Clique nesta VPS. Na aba Networking (ou na parte Primary"
	ui_info "   VNIC), clique no nome da Subnet."
	ui_info "3. Na Subnet, abra Security (ou Security Lists) e clique na"
	ui_info "   Default Security List."
	ui_info "4. Clique em Add Ingress Rules e preencha:"
	ui_detalhe "Source CIDR:             0.0.0.0/0"
	ui_detalhe "IP Protocol:             TCP"
	ui_detalhe "Destination Port Range:  80,443"
	ui_info "5. Clique em Add Ingress Rules para salvar."
	ui_vazio
	ui_detalhe "Abra só a 80 e a 443. Se a VPS usa um Network Security"
	ui_detalhe "Group, a mesma regra vai nele. Se já estão abertas, siga."
}

# ============================================================
# lib/portainer.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/portainer.sh
# Instalação do Portainer, a última etapa da base.
#
# Depende de lib/ui.sh, lib/checks.sh, lib/docker.sh e das
# variáveis de rede preenchidas por lib/traefik.sh.
#
# REGRA QUE VALE PARA O ARQUIVO TODO: nenhuma função aqui chama
# ui_fatal. O Portainer roda por último dentro da base, e a
# decisão de projeto é que uma falha aqui seja aviso, não
# desastre: a pessoa termina com Docker, Traefik e a rede do
# proxy funcionando de qualquer jeito. Toda função devolve
# status; quem decide o que fazer é o base_main.sh.
#
# A SENHA DO ADMIN NASCE AQUI, e não na primeira visita.
#
# Desde a 2.43, um Portainer novo exige um setup token, impresso
# só no log do container, para criar o administrador, e fecha a
# criação depois de 5 minutos. Para o público do vídeo isso é uma
# parede: abrir o domínio e ver um campo pedindo um token que não
# está em lugar nenhum da tela. Medido em 2026-10-06: na VPS de
# teste o log tinha o setup_token e, minutos depois, "the
# Portainer instance timed out for security purposes".
#
# A documentação oficial (docs.portainer.io/faqs/installing/
# setup-token) oferece --admin-password-file para pré-definir a
# senha, sem token, e o indica para instalação gerenciada. A
# referência de CLI (docs.portainer.io/advanced/cli) diz o
# formato: o arquivo contém a senha em TEXTO PURO. Quem espera
# hash bcrypt é a outra flag, --admin-password. O usuário criado
# é "admin".
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Versão fixa, nunca `latest` nem `lts`. Política de versões do
# CLAUDE.md: o painel com LTS segue a linha LTS.
#
# 2.45.3 é a LTS em 2026-10-27. Conferido comparando o digest da
# tag `lts` com o da tag numerada, e não assumido pelo número:
# a linha 2.39.x recebe patches e parece LTS, mas o digest da
# `lts` bate com a 2.45.3.
PA_PORTAINER_VERSAO="2.45.3"

PA_PORTAINER_DIR="/opt/playahead/portainer"
PA_PORTAINER_CREDENCIAIS="${PA_PORTAINER_DIR}/credenciais.txt"

# Arquivo que o Portainer lê na primeira subida. Texto puro, sem
# quebra de linha no fim (a documentação usa `echo -n`), chmod
# 600. Fica no disco depois da instalação porque o compose aponta
# para ele: sem o arquivo, recriar o container falharia.
PA_PORTAINER_SENHA_ARQ="${PA_PORTAINER_DIR}/admin_password"

# Onde o arquivo aparece dentro do container. Montado como
# somente leitura: o Portainer só precisa ler.
PA_PORTAINER_SENHA_CONTAINER="/run/playahead/admin_password"

PA_PORTAINER_USUARIO="admin"

# Preenchidas na instalação, lidas pelo bloco final.
PA_PORTAINER_INSTALADO=0
PA_PORTAINER_SENHA=""

# ------------------------------------------------------------
# Detecção
# ------------------------------------------------------------

# portainer_ja_existe
#
# Container em execução cuja imagem casa com "portainer".
# Encontrando um, não mexe: pode ser o Portainer de outra pessoa,
# gerenciando containers que não são nossos.
portainer_ja_existe() {
	docker ps --format '{{.Image}}' 2>/dev/null |
		grep -qi 'portainer'
}

# portainer_dominio_instalado
#
# O domínio do Portainer que esta base instalou, lido do compose dele.
# Não devolve nada quando não há compose nosso, ou quando a linha da
# regra não está como o instalador a escreve. O que sai daqui vai para
# a tela, então só passa o que tem cara de domínio.
portainer_dominio_instalado() {
	local compose="${PA_PORTAINER_DIR}/docker-compose.yml"
	local dominio

	[[ -f "$compose" ]] || return 0

	# - "traefik.http.routers.playahead-portainer.rule=Host(`painel.exemplo.com.br`)"
	#
	# As crases dentro das aspas simples são do texto procurado, e não
	# um comando.
	# shellcheck disable=SC2016
	dominio="$(sed -n 's/^.*playahead-portainer\.rule=Host(`\([^`]*\)`).*$/\1/p' "$compose" | head -n 1)" || true

	if [[ "$dominio" =~ ^[A-Za-z0-9.-]+$ ]]; then
		printf '%s\n' "$dominio"
	fi
}

# ------------------------------------------------------------
# Senha
# ------------------------------------------------------------

# portainer_gerar_senha
#
# `openssl rand`, nunca senha fixa, com o mesmo alfabeto da senha
# do Mautic: sem barra, mais e igual, que sobrevivem mal em
# arquivo e em linha de comando. 28 caracteres passam folgado do
# mínimo de 12 que o Portainer exige.
portainer_gerar_senha() {
	openssl rand -base64 32 | tr -d '/+=\n' | head -c 28
}

# portainer_preparar_senha
#
# Gera e grava a senha, ou reaproveita a que já existe.
#
# Reaproveitar não é detalhe. O Portainer só lê o arquivo quando
# cria o administrador pela primeira vez; depois disso o arquivo
# é ignorado. Gerar uma senha nova numa reexecução deixaria o
# credenciais.txt mostrando uma senha que o Portainer nunca
# conheceu.
portainer_preparar_senha() {
	if [[ -s "$PA_PORTAINER_SENHA_ARQ" ]]; then
		PA_PORTAINER_SENHA="$(cat "$PA_PORTAINER_SENHA_ARQ")"
		ui_ok "Senha do admin do Portainer já existe; mantida"
		return 0
	fi

	PA_PORTAINER_SENHA="$(portainer_gerar_senha)"

	if [[ -z "$PA_PORTAINER_SENHA" ]]; then
		ui_aviso "Não consegui gerar a senha do Portainer."
		return 1
	fi

	local mascara_antiga
	mascara_antiga="$(umask)"
	umask 077

	# printf '%s', e não echo: sem quebra de linha no fim. Uma
	# quebra de linha entraria na senha, e a pessoa nunca a
	# digitaria.
	printf '%s' "$PA_PORTAINER_SENHA" >"$PA_PORTAINER_SENHA_ARQ"

	umask "$mascara_antiga"
	chmod 600 "$PA_PORTAINER_SENHA_ARQ"

	ui_ok "Senha do admin do Portainer gerada"
}

# ------------------------------------------------------------
# Compose
# ------------------------------------------------------------

# portainer_gerar_compose <caminho>
#
# O socket do Docker vai montado sem `:ro`. Não há como contornar:
# o Portainer existe para criar, parar e remover containers. Isso
# não o separa do Traefik tanto quanto parece: o `:ro` no socket
# não limita a API do Docker (medido em 2026-10-22, um container
# com o socket em `:ro` criou uma rede).
#
# A consequência precisa ficar dita em voz alta, porque não é
# óbvia para quem está começando: quem entra no Portainer tem,
# na prática, root nesta máquina. É por isso que a senha é
# gerada pelo script, longa e aleatória, e guardada com chmod
# 600.
portainer_gerar_compose() {
	local caminho="$1"

	local rede="${PA_TRAEFIK_NETWORK:-traefik_public}"
	local entrypoint="${PA_TRAEFIK_ENTRYPOINT:-websecure}"

	{
		cat <<COMPOSE
# ============================================================
# PLAY AHEAD - Portainer
# Gerado pelo instalador. Versão fixa: ${PA_PORTAINER_VERSAO}
#
# ATENÇÃO: este container monta o socket do Docker com permissão
# de escrita. Quem tem acesso ao Portainer tem controle total
# desta máquina. Use senha forte e não exponha sem necessidade.
#
# A senha do usuário admin vem do arquivo admin_password, nesta
# pasta, pelo --admin-password-file. O Portainer só o lê na
# primeira subida, para criar o administrador; trocar o arquivo
# depois NÃO troca a senha. Para trocar, use o próprio painel.
# ============================================================

services:

  portainer:
    image: portainer/portainer-ce:${PA_PORTAINER_VERSAO}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"

    command:
      - -H
      - unix:///var/run/docker.sock
      - --admin-password-file
      - ${PA_PORTAINER_SENHA_CONTAINER}

    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - playahead_portainer_data:/data
      - ${PA_PORTAINER_SENHA_ARQ}:${PA_PORTAINER_SENHA_CONTAINER}:ro

    networks:
      - proxy

    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.playahead-portainer.rule=Host(\`${PA_PORTAINER_DOMINIO}\`)"
      - "traefik.http.routers.playahead-portainer.entrypoints=${entrypoint}"
      - "traefik.http.routers.playahead-portainer.tls=true"
COMPOSE

		# O certresolver é omitido quando não existe, e não
		# preenchido com palpite. Mesma regra do Mautic: quem
		# termina TLS no Cloudflare não tem resolver, e um nome
		# inventado produz roteador que não sobe.
		if [[ -n "${PA_TRAEFIK_CERTRESOLVER:-}" ]]; then
			printf '      - "traefik.http.routers.playahead-portainer.tls.certresolver=%s"\n' \
				"$PA_TRAEFIK_CERTRESOLVER"
		fi

		cat <<COMPOSE
      - "traefik.http.services.playahead-portainer.loadbalancer.server.port=9000"
      # HSTS: quem já abriu o painel por HTTPS não volta a tentar HTTP.
      - "traefik.http.middlewares.playahead-portainer-hsts.headers.stsSeconds=31536000"
      - "traefik.http.routers.playahead-portainer.middlewares=playahead-portainer-hsts"
      - "traefik.docker.network=${rede}"

volumes:
  playahead_portainer_data:
    name: playahead_portainer_data

networks:
  proxy:
    external: true
    name: ${rede}
COMPOSE
	} >"$caminho"
}

# ------------------------------------------------------------
# Instalação
# ------------------------------------------------------------

# portainer_instalar <dominio>
#
# Devolve 0 em sucesso. Qualquer falha devolve não-zero, com
# aviso na tela, e deixa o base_main.sh seguir para o bloco final.
portainer_instalar() {
	PA_PORTAINER_DOMINIO="$1"

	ui_etapa "Portainer"

	if portainer_ja_existe; then
		ui_aviso "Já existe um Portainer em execução nesta máquina."
		ui_detalhe "Não vou mexer nele: pode estar gerenciando containers"
		ui_detalhe "que não são desta instalação."
		return 0
	fi

	# DNS do subdomínio do Portainer. Aqui a checagem AVISA em vez
	# de abortar: o Portainer é a última peça da base, e derrubar
	# a execução por causa do DNS dele seria trocar o certo pelo
	# duvidoso.
	if [[ "$PA_SKIP_DNS" -ne 1 ]] && [[ -n "$PA_IP_PUBLICO" ]]; then
		local resolvidos=()
		mapfile -t resolvidos < <(
			getent ahostsv4 "$PA_PORTAINER_DOMINIO" 2>/dev/null |
				awk '{print $1}' | sort -u
		)

		if [[ "${#resolvidos[@]}" -eq 0 ]]; then
			ui_aviso "${PA_PORTAINER_DOMINIO} ainda não resolve para nenhum IP."
			ui_detalhe "O certificado não será emitido enquanto o DNS não"
			ui_detalhe "apontar para ${PA_IP_PUBLICO}."
			ui_detalhe "O Portainer vai subir, mas o domínio só abre depois."
		elif [[ " ${resolvidos[*]} " != *" ${PA_IP_PUBLICO} "* ]] &&
			! checks_ip_em_cdn "${resolvidos[0]}"; then
			ui_aviso "${PA_PORTAINER_DOMINIO} aponta para outro servidor."
			ui_detalhe "resolve para: ${resolvidos[*]}"
			ui_detalhe "esta VPS é:   ${PA_IP_PUBLICO}"
			ui_detalhe "O Portainer vai subir, mas o domínio não vai abrir."
		fi
	fi

	mkdir -p "$PA_PORTAINER_DIR"

	portainer_preparar_senha || return 1

	local compose="${PA_PORTAINER_DIR}/docker-compose.yml"

	if [[ -f "$compose" ]]; then
		ui_ok "Compose do Portainer já existe; mantido como está"
	else
		portainer_gerar_compose "$compose"
		docker_compose_registrar_hash "$PA_PORTAINER_DIR"
		ui_ok "Compose gravado em ${compose}"
	fi

	ui_info "Subindo o Portainer ${PA_PORTAINER_VERSAO}"

	if ! (cd "$PA_PORTAINER_DIR" && docker compose up -d >/dev/null 2>&1); then
		ui_aviso "Falha ao subir o Portainer."
		ui_detalhe "Docker e Traefik não foram afetados e seguem no ar."
		ui_detalhe "Para ver o erro:"
		ui_detalhe "cd ${PA_PORTAINER_DIR} && docker compose up -d"
		return 1
	fi

	if ! ui_aguardar_ate "Aguardando o Portainer responder" 90 \
		portainer_respondendo; then
		ui_aviso "O Portainer subiu mas não respondeu no tempo esperado."
		ui_detalhe "Veja: cd ${PA_PORTAINER_DIR} && docker compose logs"
		return 1
	fi

	PA_PORTAINER_INSTALADO=1
	ui_ok "Portainer ${PA_PORTAINER_VERSAO} no ar"

	portainer_gravar_credenciais
	portainer_verificar_roteamento "$PA_PORTAINER_DOMINIO" || true

	return 0
}

# portainer_respondendo
#
# Pergunta ao próprio container, sem depender do Traefik nem do
# DNS. A imagem do Portainer não traz curl nem wget, então o
# teste é feito de fora: se o container está em execução e não
# reiniciando, o serviço subiu.
portainer_respondendo() {
	local id
	id="$(cd "$PA_PORTAINER_DIR" && docker compose ps -q portainer 2>/dev/null)"
	[[ -n "$id" ]] || return 1

	local estado
	estado="$(docker inspect --format '{{.State.Status}}' "$id" 2>/dev/null)"

	[[ "$estado" == "running" ]]
}

# portainer_verificar_roteamento <dominio>
#
# Mesma regra da verificação do Mautic: segue os redirecionamentos
# e só aceita 200. Sempre como aviso.
#
# A versão anterior aceitava 307 como sucesso, e o 307 era
# justamente o sintoma do problema: o Portainer redirecionando
# para /timeout.html depois de fechar a criação do admin.
# Medido no teste do cenário 1, em 2026-09-12.
portainer_verificar_roteamento() {
	local dominio="$1"

	ui_passo "Conferindo se o domínio abre o Portainer"

	local medida="" codigo="" url_final=""
	local _tentativa

	for _tentativa in $(seq 1 12); do
		medida="$(
			checks_curl_daqui "$dominio" -skL --max-redirs 10 --max-time 15 -o /dev/null \
				-w '%{http_code}|%{url_effective}' \
				"https://${dominio}/" 2>/dev/null
		)" || true

		codigo="${medida%%|*}"
		url_final="${medida#*|}"

		if [[ "$codigo" == "200" ]] && [[ "$url_final" != *timeout* ]]; then
			ui_ok "O domínio abre o Portainer"

			# A medida acima usa -k para classificar; o certificado
			# é conferido à parte, só agora que o Portainer respondeu.
			traefik_conferir_certificado "$dominio" "https://${dominio}/"
			return
		fi

		sleep 5
	done

	if [[ "$url_final" == *timeout* ]]; then
		ui_aviso "O Portainer fechou a criação do administrador."
		ui_detalhe "Não devia acontecer com a senha pré-definida."
		ui_detalhe "Veja o log: cd ${PA_PORTAINER_DIR} && docker compose logs"
	elif [[ "$codigo" == "404" ]]; then
		ui_aviso "O Traefik respondeu, mas não roteou para o Portainer."
		ui_detalhe "Confira os nomes em ${PA_PORTAINER_DIR}/docker-compose.yml"
	else
		ui_aviso "O domínio do Portainer respondeu ${codigo:-nada}."
		ui_detalhe "Pode ser propagação de DNS ou emissão de certificado."
		ui_detalhe "Tente abrir daqui a pouco: https://${dominio}"
	fi

	return 1
}

# ------------------------------------------------------------
# Credenciais e bloco final
# ------------------------------------------------------------

# portainer_gravar_credenciais
#
# Arquivo próprio, em /opt/playahead/portainer, com chmod 600,
# como o do Mautic. Arquivo próprio e não anexado ao do Mautic
# porque a base roda antes e sozinha: quando o Portainer sobe,
# não existe Mautic nenhum, e cada pasta em /opt/playahead guarda
# o que é dela.
#
# Não é apagado automaticamente, pela mesma razão do Mautic: o
# público fecha o terminal, e ficar sem acesso ao painel que
# controla a máquina inteira é pior que o arquivo local.
portainer_gravar_credenciais() {
	local mascara_antiga
	mascara_antiga="$(umask)"
	umask 077

	{
		printf '============================================================\n'
		printf ' PLAY AHEAD - credenciais do Portainer\n'
		printf ' Gerado em %s\n' "$(date -Is)"
		printf '============================================================\n\n'
		printf 'URL:      https://%s\n' "$PA_PORTAINER_DOMINIO"
		printf 'usuário:  %s\n' "$PA_PORTAINER_USUARIO"
		printf 'senha:    %s\n' "$PA_PORTAINER_SENHA"
		printf '\nGuarde estes dados num gerenciador de senhas.\n'
		printf 'Este arquivo não é apagado automaticamente.\n'
		printf '\nQuem entra no Portainer controla todos os containers\n'
		printf 'desta máquina. Se preferir trocar a senha, use outra\n'
		printf 'igualmente forte, em Minha conta (My account, no menu do\n'
		printf 'usuário). Troque pelo painel: editar o arquivo\n'
		printf 'admin_password depois da primeira subida não tem efeito\n'
		printf 'nenhum.\n'
	} >"$PA_PORTAINER_CREDENCIAIS"

	umask "$mascara_antiga"
	chmod 600 "$PA_PORTAINER_CREDENCIAIS"

	ui_ok "Credenciais gravadas em ${PA_PORTAINER_CREDENCIAIS}"
}

# portainer_bloco_final
#
# Entra no bloco final da base. Sem prazo, sem token e sem
# comando de restart: com a senha pré-definida não existe janela
# de criação do administrador para expirar.
portainer_bloco_final() {
	[[ "$PA_PORTAINER_INSTALADO" -eq 1 ]] || return 0

	ui_quadro "Portainer" \
		"Endereço"$'\t'"https://${PA_PORTAINER_DOMINIO}" \
		"Usuário"$'\t'"${PA_PORTAINER_USUARIO}" \
		"Senha"$'\t'"${PA_PORTAINER_SENHA}" \
		"" \
		"Guardado em ${PA_PORTAINER_CREDENCIAIS}"

	ui_info "Quem entra no Portainer controla todos os containers"
	ui_info "desta máquina. Guarde a senha num gerenciador de senhas."
	ui_info "Se preferir trocar a senha do Portainer, use outra igualmente"
	ui_info "forte, em Minha conta (My account, no menu do usuário)."
	ui_vazio
	ui_info "A conferência do endereço rodou de dentro desta VPS e não"
	ui_info "passa pelo firewall do provedor. Abra no navegador para ter"
	ui_info "certeza: https://${PA_PORTAINER_DOMINIO}"
}

# ============================================================
# lib/base_atualizar.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/base_atualizar.sh
# Modo de atualização da base:
#
#     sudo bash base.sh --atualizar
#
# Leva o Traefik e o Portainer que esta base instalou para as
# versões recomendadas deste instalador. Nunca sozinho: é ação
# pedida, com confirmação na tela. O Docker não entra: ele chega
# pelo apt, junto com o resto do sistema.
#
# Só mexe no que é nosso. Traefik ou Portainer que não estão em
# /opt/playahead foram instalados por outra pessoa ou outro script,
# e ficam como estão.
#
# Mesma ordem do modo de atualização do Mautic: confere, baixa a
# imagem nova com tudo ainda no ar, faz o backup, e só então troca.
# Não há volta automática; saindo com erro depois do backup, a tela
# mostra os comandos para voltar.
#
# É, com a atualização do Mautic, a única exceção à regra de não
# sobrescrever compose: a versão mora no compose, e é o único caminho
# para uma instalação antiga receber as correções dele (a rotação de
# log, por exemplo). O compose antigo vai para o backup antes. Os
# arquivos .env e admin_password nunca são tocados.
# ============================================================

# 1 quando o script foi chamado com --atualizar.
PA_ATUALIZAR=0

PA_BASE_BACKUPS="/opt/playahead/backups"

# Preenchidas no planejamento. Em cada peça: "sim" quando há o que
# trocar, "nao" quando está em dia, "fora" quando não é nossa.
PA_BASE_BACKUP=""
PA_BASE_TRAEFIK="fora"
PA_BASE_TRAEFIK_DE=""
PA_BASE_PORTAINER="fora"
PA_BASE_PORTAINER_DE=""

# 1 do fim do backup até o fim da atualização.
PA_BASE_TROCANDO=0

# 1 depois que o Portainer foi parado para o backup. Saindo com erro
# antes de qualquer troca, é o que faz a saída ligá-lo de novo.
PA_BASE_PORTAINER_PARADO=0

PA_BASE_VOLUME_ACME="playahead_traefik_letsencrypt"
PA_BASE_VOLUME_PORTAINER="playahead_portainer_data"

# ------------------------------------------------------------
# Leitura do que está instalado
# ------------------------------------------------------------

# base_atualizar_versao_em_uso <pasta> <servico> <expressao>
#
# A versão do container, lida da tag da imagem. Na base a tag sempre
# foi número exato, então ela basta. Nada quando a imagem não é a
# que este instalador grava.
base_atualizar_versao_em_uso() {
	local imagem
	imagem="$(docker_imagem_do_servico "$1" "$2")"
	if [[ "$imagem" =~ $3 ]]; then
		printf '%s\n' "${BASH_REMATCH[1]}"
	fi
}

# base_atualizar_label_portainer <nome>
#
# Um valor do compose instalado do Portainer. O compose novo é
# montado com o que a instalação decidiu (domínio, entrypoint,
# certresolver e rede), e não com uma detecção nova: atualizar não é
# hora de mudar roteamento.
base_atualizar_label_portainer() {
	sed -n "s/^ *- \"traefik\.${1}=\(.*\)\"\$/\1/p" \
		"${PA_PORTAINER_DIR}/docker-compose.yml" | head -n 1
}

# base_atualizar_ler_portainer
#
# Preenche as variáveis que o portainer_gerar_compose usa. Devolve 1
# quando o compose instalado não tem o que se espera, sinal de que
# foi reescrito à mão.
base_atualizar_ler_portainer() {
	local regra
	regra="$(base_atualizar_label_portainer 'http\.routers\.playahead-portainer\.rule')"

	# Host(`painel.exemplo.com.br`)
	PA_PORTAINER_DOMINIO="${regra#*\`}"
	PA_PORTAINER_DOMINIO="${PA_PORTAINER_DOMINIO%%\`*}"

	PA_TRAEFIK_ENTRYPOINT="$(base_atualizar_label_portainer 'http\.routers\.playahead-portainer\.entrypoints')"
	PA_TRAEFIK_CERTRESOLVER="$(base_atualizar_label_portainer 'http\.routers\.playahead-portainer\.tls\.certresolver')"
	PA_TRAEFIK_NETWORK="$(base_atualizar_label_portainer 'docker\.network')"

	[[ -n "$regra" && "$regra" == *'`'* && -n "$PA_PORTAINER_DOMINIO" &&
		-n "$PA_TRAEFIK_ENTRYPOINT" && -n "$PA_TRAEFIK_NETWORK" ]]
}

# ------------------------------------------------------------
# Planejamento
# ------------------------------------------------------------

# base_atualizar_recusar_volta <nome> <de> <para>
#
# Versão em uso mais nova que a recomendada deste instalador:
# "atualizar" seria voltar versão.
base_atualizar_recusar_volta() {
	docker_versao_maior "$2" "$3" || return 0

	ui_fatal \
		"O ${1} em uso (${2}) é mais novo que o recomendado deste instalador (${3})." \
		"Atualizar seria voltar versão." \
		"" \
		"Baixe o instalador mais recente e rode a atualização com ele:" \
		"" \
		"    https://get.playahead.com.br/base" \
		"" \
		"Nada foi alterado."
}

# base_atualizar_planejar_traefik
base_atualizar_planejar_traefik() {
	local compose="${PA_TRAEFIK_DIR}/docker-compose.yml"

	if [[ ! -f "$compose" ]]; then
		ui_info "Traefik: não foi instalado por esta base; fica como está."
		return 0
	fi

	PA_BASE_TRAEFIK_DE="$(base_atualizar_versao_em_uso "$PA_TRAEFIK_DIR" traefik \
		'^traefik:(v3\.[0-9]+\.[0-9]+)$')"

	if [[ -z "$PA_BASE_TRAEFIK_DE" ]]; then
		ui_aviso "Traefik: não reconheci a versão em uso; fica como está."
		ui_detalhe "imagem: $(docker_imagem_do_servico "$PA_TRAEFIK_DIR" traefik)"
		ui_detalhe "Este instalador só atualiza o Traefik v3 que ele mesmo subiu."
		return 0
	fi

	base_atualizar_recusar_volta "Traefik" "$PA_BASE_TRAEFIK_DE" "$PA_TRAEFIK_VERSAO"

	traefik_gerar_compose "${compose}.novo"

	if [[ "$PA_BASE_TRAEFIK_DE" == "$PA_TRAEFIK_VERSAO" ]] &&
		cmp -s "${compose}.novo" "$compose"; then
		rm -f "${compose}.novo"
		PA_BASE_TRAEFIK="nao"
		ui_ok "Traefik ${PA_BASE_TRAEFIK_DE}: já é a versão recomendada"
		return 0
	fi

	PA_BASE_TRAEFIK="sim"
	ui_ok "Traefik ${PA_BASE_TRAEFIK_DE} em uso; o recomendado é o ${PA_TRAEFIK_VERSAO}"
}

# base_atualizar_planejar_portainer
base_atualizar_planejar_portainer() {
	local compose="${PA_PORTAINER_DIR}/docker-compose.yml"

	if [[ ! -f "$compose" ]]; then
		ui_info "Portainer: não foi instalado por esta base; fica como está."
		return 0
	fi

	PA_BASE_PORTAINER_DE="$(base_atualizar_versao_em_uso "$PA_PORTAINER_DIR" portainer \
		'^portainer/portainer-ce:(2\.[0-9]+\.[0-9]+)$')"

	if [[ -z "$PA_BASE_PORTAINER_DE" ]]; then
		ui_aviso "Portainer: não reconheci a versão em uso; fica como está."
		ui_detalhe "imagem: $(docker_imagem_do_servico "$PA_PORTAINER_DIR" portainer)"
		return 0
	fi

	if ! base_atualizar_ler_portainer; then
		ui_aviso "Portainer: não reconheci o compose instalado; fica como está."
		ui_detalhe "Faltou o domínio, o entrypoint ou a rede em ${compose}."
		return 0
	fi

	base_atualizar_recusar_volta "Portainer" "$PA_BASE_PORTAINER_DE" "$PA_PORTAINER_VERSAO"

	portainer_gerar_compose "${compose}.novo"

	if [[ "$PA_BASE_PORTAINER_DE" == "$PA_PORTAINER_VERSAO" ]] &&
		cmp -s "${compose}.novo" "$compose"; then
		rm -f "${compose}.novo"
		PA_BASE_PORTAINER="nao"
		ui_ok "Portainer ${PA_BASE_PORTAINER_DE}: já é a versão recomendada"
		return 0
	fi

	PA_BASE_PORTAINER="sim"
	ui_ok "Portainer ${PA_BASE_PORTAINER_DE} em uso; o recomendado é o ${PA_PORTAINER_VERSAO}"
}

# base_atualizar_planejar
#
# Não altera nada além de gravar o compose novo num arquivo ao lado
# do instalado.
base_atualizar_planejar() {
	ui_etapa "Conferindo a base"

	if ! docker_presente || ! docker_compose_presente; then
		ui_fatal \
			"Não encontrei o Docker nesta máquina." \
			"Não há base para atualizar. Para instalar, rode sem --atualizar:" \
			"" \
			"    sudo bash ${0}"
	fi
	docker_checar_swarm

	base_atualizar_planejar_traefik
	base_atualizar_planejar_portainer

	if [[ "$PA_BASE_TRAEFIK" != "sim" && "$PA_BASE_PORTAINER" != "sim" ]]; then
		ui_vazio
		if [[ "$PA_BASE_TRAEFIK" == "fora" && "$PA_BASE_PORTAINER" == "fora" ]]; then
			ui_info "Não há nada desta base para atualizar nesta VPS."
		else
			ui_info "Nada a atualizar: a base já está nas versões recomendadas."
		fi
		ui_info "Nada foi alterado nesta máquina."
		ui_vazio
		exit 0
	fi

	PA_BASE_BACKUP="${PA_BASE_BACKUPS}/base-$(date +%Y-%m-%d-%H%M%S)"
}

# ------------------------------------------------------------
# Confirmação
# ------------------------------------------------------------

# base_atualizar_descrever <situacao> <de> <para>
base_atualizar_descrever() {
	case "$1" in
		fora) printf 'não é desta base, fica como está\n' ;;
		nao) printf '%s (sem mudança)\n' "$2" ;;
		*)
			if [[ "$2" == "$3" ]]; then
				printf '%s, só o compose muda\n' "$2"
			else
				printf '%s para %s\n' "$2" "$3"
			fi
			;;
	esac
}

# base_atualizar_avisar_compose <nome> <pasta>
#
# Se a pessoa mexeu no compose, ela precisa saber antes que a
# alteração não vai junto.
base_atualizar_avisar_compose() {
	case "$(docker_compose_situacao "$2")" in
		intacto) return 0 ;;
		alterado)
			ui_vazio
			ui_aviso "O compose do ${1} foi alterado depois da instalação."
			ui_detalhe "A alteração NÃO vai junto: o arquivo é regravado a partir"
			ui_detalhe "deste instalador. O antigo fica guardado no backup."
			ui_detalhe "Se ela ainda for necessária, refaça no arquivo novo depois."
			;;
		*)
			ui_vazio
			ui_aviso "Não sei dizer se o compose do ${1} foi alterado à mão."
			ui_detalhe "Esta instalação é anterior ao registro que permite conferir."
			ui_detalhe "Se você mexeu nele, a alteração NÃO vai junto: o arquivo é"
			ui_detalhe "regravado. O antigo fica guardado no backup."
			;;
	esac
}

# base_atualizar_confirmar
#
# O resumo sai sempre, inclusive com --yes. A pergunta tem "não"
# como resposta do Enter: trocar o Traefik tira todos os sites desta
# VPS do ar por alguns segundos.
base_atualizar_confirmar() {
	ui_resumo "Confira antes de atualizar" \
		"Traefik" "$(base_atualizar_descrever "$PA_BASE_TRAEFIK" "$PA_BASE_TRAEFIK_DE" "$PA_TRAEFIK_VERSAO")" detectado \
		"Portainer" "$(base_atualizar_descrever "$PA_BASE_PORTAINER" "$PA_BASE_PORTAINER_DE" "$PA_PORTAINER_VERSAO")" detectado \
		"Backup" "$PA_BASE_BACKUP" padrao

	if [[ "$PA_BASE_TRAEFIK" == "sim" ]]; then
		ui_info "Trocar o Traefik tira TODOS os sites desta VPS do ar por"
		ui_info "alguns segundos. Os certificados continuam os mesmos."
		base_atualizar_avisar_compose "Traefik" "$PA_TRAEFIK_DIR"
	fi
	if [[ "$PA_BASE_PORTAINER" == "sim" ]]; then
		ui_vazio
		ui_info "O Portainer fica fora do ar durante a troca dele. O usuário"
		ui_info "e a senha continuam os mesmos."
		base_atualizar_avisar_compose "Portainer" "$PA_PORTAINER_DIR"
	fi
	ui_vazio

	ui_interativo || return 0

	if ui_confirmar "Posso atualizar?" 0; then
		return 0
	fi

	rm -f "${PA_TRAEFIK_DIR}/docker-compose.yml.novo" \
		"${PA_PORTAINER_DIR}/docker-compose.yml.novo"
	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio
	exit 0
}

# ------------------------------------------------------------
# Imagens e backup
# ------------------------------------------------------------

# base_atualizar_baixar
#
# Antes de parar qualquer coisa. Falhando aqui, nada mudou.
base_atualizar_baixar() {
	ui_passo "Baixando as imagens novas"

	local imagens=() imagem
	[[ "$PA_BASE_TRAEFIK" == "sim" ]] && imagens+=("traefik:${PA_TRAEFIK_VERSAO}")
	[[ "$PA_BASE_PORTAINER" == "sim" ]] &&
		imagens+=("portainer/portainer-ce:${PA_PORTAINER_VERSAO}")

	for imagem in "${imagens[@]}"; do
		if docker image inspect "$imagem" >/dev/null 2>&1; then
			ui_ok "${imagem} já está nesta máquina"
			continue
		fi
		if ! docker pull "$imagem"; then
			rm -f "${PA_TRAEFIK_DIR}/docker-compose.yml.novo" \
				"${PA_PORTAINER_DIR}/docker-compose.yml.novo"
			ui_fatal \
				"Não consegui baixar ${imagem}." \
				"Nada foi alterado, e a base segue no ar como estava." \
				"Confira a conexão da VPS com o Docker Hub e rode de novo."
		fi
		ui_ok "${imagem} baixada"
	done
}

# base_atualizar_backup
#
# Tudo que a atualização pode estragar, numa pasta legível só por
# root: o acme.json tem as chaves dos certificados, e os dados do
# Portainer têm a senha dele (com hash) e o acesso aos containers.
#
# O Portainer é parado antes da cópia dos dados, para o arquivo do
# banco dele não ser copiado no meio de uma escrita.
base_atualizar_backup() {
	ui_passo "Fazendo o backup"

	local mascara_antiga origem
	mascara_antiga="$(umask)"
	umask 077

	mkdir -p "$PA_BASE_BACKUP"
	chmod 700 "$PA_BASE_BACKUPS" "$PA_BASE_BACKUP"

	if [[ "$PA_BASE_TRAEFIK" == "sim" ]]; then
		mkdir -p "${PA_BASE_BACKUP}/traefik"
		cp -p "${PA_TRAEFIK_DIR}/docker-compose.yml" "${PA_BASE_BACKUP}/traefik/"
		[[ -f "${PA_TRAEFIK_DIR}/.env" ]] &&
			cp -p "${PA_TRAEFIK_DIR}/.env" "${PA_BASE_BACKUP}/traefik/"

		origem="$(docker volume inspect -f '{{.Mountpoint}}' "$PA_BASE_VOLUME_ACME" 2>/dev/null)" || true
		if [[ -n "$origem" && -f "${origem}/acme.json" ]]; then
			cp -p "${origem}/acme.json" "${PA_BASE_BACKUP}/traefik/"
			ui_ok "Traefik: compose e certificados (acme.json)"
		else
			ui_ok "Traefik: compose"
		fi
	fi

	if [[ "$PA_BASE_PORTAINER" == "sim" ]]; then
		mkdir -p "${PA_BASE_BACKUP}/portainer"
		cp -p "${PA_PORTAINER_DIR}/docker-compose.yml" "${PA_BASE_BACKUP}/portainer/"

		PA_BASE_PORTAINER_PARADO=1
		(cd "$PA_PORTAINER_DIR" && docker compose stop portainer >/dev/null 2>&1) || true

		origem="$(docker volume inspect -f '{{.Mountpoint}}' "$PA_BASE_VOLUME_PORTAINER" 2>/dev/null)" || true
		if [[ -z "$origem" || ! -d "$origem" ]] ||
			! tar -czf "${PA_BASE_BACKUP}/portainer/dados.tar.gz" -C "$origem" . 2>/dev/null; then
			umask "$mascara_antiga"
			ui_fatal \
				"Não consegui copiar os dados do Portainer para o backup." \
				"A atualização parou aqui."
		fi
		ui_ok "Portainer: compose e dados"
	fi

	base_atualizar_como_restaurar arquivo >"${PA_BASE_BACKUP}/COMO-RESTAURAR.txt"

	# Fecha o que foi criado, sem depender do umask: em pasta com ACL
	# padrão ele não vale. Ver o comentário de mautic_fazer_backup.
	chmod -R go-rwx "$PA_BASE_BACKUP"

	umask "$mascara_antiga"

	ui_ok "Backup completo em ${PA_BASE_BACKUP}"
}

# ------------------------------------------------------------
# Como restaurar
# ------------------------------------------------------------

# base_atualizar_como_restaurar
#
# O mesmo texto vai para a tela, quando a atualização sai com erro,
# e para o arquivo COMO-RESTAURAR.txt dentro do backup.
base_atualizar_como_restaurar() {
	# Na tela, o texto vem depois de uma atualização que saiu com
	# erro. No arquivo do backup ele é lido meses depois, por quem
	# não está no meio de atualização nenhuma.
	printf '\n'
	if [[ "${1:-}" == "arquivo" ]]; then
		printf '    Backup feito em %s, antes de atualizar a base.\n' "$(date +%Y-%m-%d)"
		printf '\n'
		printf '    Pasta deste backup:\n'
		printf '        %s\n' "$PA_BASE_BACKUP"
	else
		printf '    A atualização da base não terminou.\n'
		printf '\n'
		printf '    O backup de antes dela está em:\n'
		printf '        %s\n' "$PA_BASE_BACKUP"
		printf '\n'
		printf '    PARA TENTAR DE NOVO:\n'
		printf '\n'
		printf '        sudo bash %s --atualizar\n' "$0"
	fi

	if [[ "$PA_BASE_TRAEFIK" == "sim" ]]; then
		printf '\n'
		printf '    PARA VOLTAR o Traefik ao %s:\n' "$PA_BASE_TRAEFIK_DE"
		printf '\n'
		printf '        cd %s\n' "$PA_TRAEFIK_DIR"
		printf '        cp %s/traefik/docker-compose.yml docker-compose.yml\n' "$PA_BASE_BACKUP"
		printf '        rm -f .compose.sha256\n'
		printf '        docker compose up -d\n'
	fi

	if [[ "$PA_BASE_PORTAINER" == "sim" ]]; then
		printf '\n'
		printf '    PARA VOLTAR o Portainer ao %s, com os dados de antes:\n' "$PA_BASE_PORTAINER_DE"
		printf '\n'
		printf '        cd %s\n' "$PA_PORTAINER_DIR"
		printf '        docker compose down -v\n'
		printf '        cp %s/portainer/docker-compose.yml docker-compose.yml\n' "$PA_BASE_BACKUP"
		printf '        rm -f .compose.sha256\n'
		printf '        docker compose up --no-start\n'
		printf '        tar -xzf %s/portainer/dados.tar.gz \\\n' "$PA_BASE_BACKUP"
		# As aspas e o cifrão são do comando que a pessoa vai colar.
		# shellcheck disable=SC2016
		printf '          -C "$(docker volume inspect -f %s %s)"\n' \
			"'{{.Mountpoint}}'" "$PA_BASE_VOLUME_PORTAINER"
		printf '        docker compose up -d\n'
		printf '\n'
		printf '    O "down -v" apaga os dados atuais do Portainer; o tar devolve\n'
		printf '    os do backup. Os outros containers não são afetados.\n'
	fi
	printf '\n'
}

# base_atualizar_ao_sair
#
# Tratador de saída da atualização, para erro e para Ctrl-C. Depois
# do backup, mostra como voltar. Antes dele, nada foi trocado: liga
# de novo o Portainer, se ele foi parado para a cópia dos dados.
# Escreve na cópia da tela guardada pelo ui_tratar_interrupcao.
base_atualizar_ao_sair() {
	local codigo=$?

	if [[ "$codigo" -ne 0 && "$PA_BASE_TROCANDO" -eq 1 ]]; then
		base_atualizar_como_restaurar >&"$PA_UI_FD_TELA" 2>&1 || true
	elif [[ "$codigo" -ne 0 && "$PA_BASE_PORTAINER_PARADO" -eq 1 ]]; then
		printf '    Nada foi trocado. Ligando o Portainer de novo.\n' \
			>&"$PA_UI_FD_TELA" 2>&1 || true
		# Espera a parada terminar antes de ligar: um "stop"
		# interrompido continua valendo dentro do Docker, e ligar na
		# hora não teria efeito. Ver mautic_atualizar_religar.
		docker_compose_desligado "$PA_PORTAINER_DIR" stop portainer || true
		docker_compose_desligado "$PA_PORTAINER_DIR" start portainer || true
		{
			printf '    Portainer ligado. Para tentar outra vez:\n'
			printf '        sudo bash %s --atualizar\n\n' "$0"
		} >&"$PA_UI_FD_TELA" 2>&1 || true
	fi

	ui_restaurar_terminal
}

# ------------------------------------------------------------
# A troca
# ------------------------------------------------------------

# base_atualizar_trocar_traefik
base_atualizar_trocar_traefik() {
	[[ "$PA_BASE_TRAEFIK" == "sim" ]] || return 0

	ui_passo "Trocando o Traefik para o ${PA_TRAEFIK_VERSAO}"

	mv -f "${PA_TRAEFIK_DIR}/docker-compose.yml.novo" "${PA_TRAEFIK_DIR}/docker-compose.yml"
	docker_compose_registrar_hash "$PA_TRAEFIK_DIR"

	docker_compose_desligado "$PA_TRAEFIK_DIR" up -d ||
		ui_fatal \
			"Falha ao subir o Traefik ${PA_TRAEFIK_VERSAO}." \
			"Rode à mão para ver o erro:" \
			"" \
			"    cd ${PA_TRAEFIK_DIR} && docker compose up -d"

	ui_aguardar_ate "Aguardando o Traefik ocupar as portas 80 e 443" 90 \
		traefik_portas_ocupadas ||
		ui_fatal \
			"O Traefik subiu mas não está ouvindo em 80 e 443." \
			"Veja o log:" \
			"" \
			"    cd ${PA_TRAEFIK_DIR} && docker compose logs traefik"

	local subiu
	subiu="$(base_atualizar_versao_em_uso "$PA_TRAEFIK_DIR" traefik '^traefik:(v3\.[0-9]+\.[0-9]+)$')"
	if [[ "$subiu" == "$PA_TRAEFIK_VERSAO" ]]; then
		ui_ok "Traefik ${subiu} no ar"
	else
		ui_aviso "O Traefik subiu, mas a imagem em uso é a ${subiu:-desconhecida}."
	fi
}

# base_atualizar_trocar_portainer
#
# Avisa em vez de parar quando o Portainer não responde: nessa hora
# o Traefik já foi trocado e está no ar, e os sites não dependem do
# Portainer.
base_atualizar_trocar_portainer() {
	[[ "$PA_BASE_PORTAINER" == "sim" ]] || return 0

	ui_passo "Trocando o Portainer para o ${PA_PORTAINER_VERSAO}"

	mv -f "${PA_PORTAINER_DIR}/docker-compose.yml.novo" "${PA_PORTAINER_DIR}/docker-compose.yml"
	docker_compose_registrar_hash "$PA_PORTAINER_DIR"

	docker_compose_desligado "$PA_PORTAINER_DIR" up -d ||
		ui_fatal \
			"Falha ao subir o Portainer ${PA_PORTAINER_VERSAO}." \
			"Rode à mão para ver o erro:" \
			"" \
			"    cd ${PA_PORTAINER_DIR} && docker compose up -d"

	ui_aguardar_ate "Aguardando o Portainer responder" 120 portainer_respondendo ||
		ui_fatal \
			"O Portainer novo subiu mas não ficou no ar." \
			"Veja o log:" \
			"" \
			"    cd ${PA_PORTAINER_DIR} && docker compose logs"

	ui_ok "Portainer ${PA_PORTAINER_VERSAO} no ar"

	portainer_verificar_roteamento "$PA_PORTAINER_DOMINIO" || true
}

# ------------------------------------------------------------
# Bloco final
# ------------------------------------------------------------

base_atualizar_bloco_final() {
	ui_etapa "Atualização concluída"

	ui_quadro "Base atualizada" \
		"Traefik"$'\t'"$(base_atualizar_descrever "$PA_BASE_TRAEFIK" "$PA_BASE_TRAEFIK_DE" "$PA_TRAEFIK_VERSAO")" \
		"Portainer"$'\t'"$(base_atualizar_descrever "$PA_BASE_PORTAINER" "$PA_BASE_PORTAINER_DE" "$PA_PORTAINER_VERSAO")" \
		"" \
		"Backup de antes da atualização:" \
		"$PA_BASE_BACKUP"

	ui_info "Como voltar, se precisar: COMO-RESTAURAR.txt, dentro do backup."
	ui_info "O instalador não apaga backup. Quando tiver certeza de que"
	ui_info "está tudo certo, apague a pasta para liberar espaço."
	ui_vazio
	ui_info "Abra os seus sites no navegador para conferir."
	if [[ "$PA_BASE_PORTAINER" == "sim" ]]; then
		ui_detalhe "Portainer: https://${PA_PORTAINER_DOMINIO}"
	fi
	ui_vazio
}

# ------------------------------------------------------------
# Orquestração
# ------------------------------------------------------------

# base_atualizar
#
# Chamado pelo main quando há --atualizar.
base_atualizar() {
	base_atualizar_planejar
	base_atualizar_confirmar

	ui_etapa "Atualizando a base"

	# A dica do Ctrl-C da instalação fala em reaproveitar o que foi
	# instalado. Aqui o que vale é a da atualização.
	PA_UI_DICA_INTERRUPCAO=("Para continuar a atualização, rode o mesmo comando de novo.")
	trap base_atualizar_ao_sair EXIT

	base_atualizar_baixar

	ui_marcar_alteracao
	base_atualizar_backup

	# Daqui em diante, sair com erro mostra como voltar.
	PA_BASE_TROCANDO=1

	base_atualizar_trocar_traefik
	base_atualizar_trocar_portainer

	PA_BASE_TROCANDO=0

	base_atualizar_bloco_final
}

# ============================================================
# lib/base_main.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/base_main.sh
# Orquestrador do instalador de base.
#
# Depende de todas as libs de base. No dist/base.sh gerado pelo
# build.sh, este é o último trecho, e a chamada a `main "$@"` fica
# no rodapé do arquivo.
#
# A base entrega a infraestrutura que os instaladores de
# ferramenta compartilham: swap, Docker, Compose, a rede do proxy,
# o Traefik e o Portainer.
#
# O Portainer está no fluxo normal, e não atrás de flag. Ficar
# atrás de flag era resquício do desenho em que um instalador
# chamava o outro: ali o Portainer podia subir no meio de uma
# instalação de Mautic, que leva minutos, e o prazo de criação do
# administrador expirava sozinho. Com os instaladores separados a
# base sempre roda antes das ferramentas e termina com a pessoa na
# frente do terminal, então o prazo deixou de ser problema e a
# flag deixou de ter motivo.
#
# Além disso, o menu anuncia a opção 1 como "Base (Docker, Traefik
# e Portainer)". Prometer na lista e entregar atrás de uma flag
# que a lista não menciona foi exatamente o que confundiu no teste
# de 2026-09-30.
#
# Quem não quer o Portainer usa --sem-portainer, ou aperta Enter
# na pergunta do subdomínio.
#
# Nenhum instalador de ferramenta chama este script. Faltando a
# base, a ferramenta diz o que falta, mostra o comando e encerra.
# Decisão de projeto: um script que a pessoa acabou de ler não vai
# buscar e executar outro por conta própria.
# ============================================================

# ------------------------------------------------------------
# Versão
#
# Independente da versão dos instaladores de ferramenta: cada um
# versiona por conta própria, e a tag leva o prefixo do nome.
# ------------------------------------------------------------

PA_VERSAO="0.1.1"
PA_BUILD="2026-12-10T18:16:25Z"
PA_FONTE="https://github.com/play-ahead/playahead-installer"
PA_FERRAMENTA="Base: Docker, Traefik e Portainer"

# ------------------------------------------------------------
# Respostas e flags
# ------------------------------------------------------------

PA_EMAIL_ACME=""
# Portainer ligado por padrão, porque está no fluxo normal.
# --sem-portainer desliga, e Enter na pergunta também.
PA_PORTAINER=1
PA_PORTAINER_DOMINIO=""

# 1 quando já há um Portainer no ar nesta máquina, o nosso ou o de
# outra pessoa. Preenchida por base_detectar_portainer.
PA_PORTAINER_ENCONTRADO=0
PA_SKIP_DNS=0
PA_NO_SWAP=0
PA_NAO_INTERATIVO=0

# ------------------------------------------------------------
# Ajuda e versão
# ------------------------------------------------------------

main_versao() {
	printf 'Play Ahead Installer - %s\n' "$PA_FERRAMENTA"
	printf 'Versão: %s\n' "$PA_VERSAO"
	printf 'Build:  %s\n' "$PA_BUILD"
	printf 'Fonte:  %s\n' "$PA_FONTE"
}

main_ajuda() {
	cat <<'AJUDA'
Play Ahead Installer - Base

Instala a infraestrutura que os instaladores de ferramenta da Play
Ahead compartilham: swap, Docker, Docker Compose, a rede do proxy e
o Traefik com certificado SSL automático, e o Portainer.

Rode isto uma vez por VPS. Depois, cada ferramenta (Mautic 7,
Chatwoot, Typebot) tem o seu próprio instalador e reaproveita esta
base em vez de recriá-la.

USO
    sudo bash base.sh [opções]

OPÇÕES
    --acme-email=EMAIL           e-mail usado no Let's Encrypt
    --portainer-domain=DOMINIO   subdomínio do Portainer
    --sem-portainer              não instala o Portainer
    --skip-dns-check             pula a validação de DNS
    --no-swap                    não cria arquivo de swap
    --yes                        não interativo, sem nenhuma pergunta
    --help                       mostra esta ajuda
    --version                    mostra a versão e a data do build

ATUALIZAÇÃO
    --atualizar                  leva o Traefik e o Portainer que esta
                                 base instalou para as versões
                                 recomendadas. Faz backup antes, mostra o
                                 que vai mudar e pede confirmação.
                                 Só combina com --yes.

EXEMPLOS
    sudo bash base.sh

    sudo bash base.sh --sem-portainer

    sudo bash base.sh --yes \
        --acme-email=voce@exemplo.com.br \
        --portainer-domain=painel.exemplo.com.br

    sudo bash base.sh --atualizar

DOCUMENTAÇÃO
    https://github.com/play-ahead/playahead-installer
AJUDA
}

# ------------------------------------------------------------
# Parse das flags
# ------------------------------------------------------------

main_parse_flags() {
	local arg

	for arg in "$@"; do
		case "$arg" in
			--atualizar) PA_ATUALIZAR=1 ;;
			--acme-email=*) PA_EMAIL_ACME="${arg#*=}" ;;
			--portainer-domain=*)
				PA_PORTAINER_DOMINIO="${arg#*=}"
				PA_PORTAINER=1
				;;
			--sem-portainer) PA_PORTAINER=0 ;;
			--skip-dns-check) PA_SKIP_DNS=1 ;;
			--no-swap) PA_NO_SWAP=1 ;;
			--yes | -y) PA_NAO_INTERATIVO=1 ;;
			--help | -h)
				main_ajuda
				exit 0
				;;
			--version | -V)
				main_versao
				exit 0
				;;
			*)
				printf 'Opção desconhecida: %s\n\n' "$arg" >&2
				main_ajuda >&2
				exit 1
				;;
		esac
	done

	# Tudo que veio por flag passa por validador antes de ser usado.
	checks_exigir_flag --acme-email "$PA_EMAIL_ACME" checks_validar_email \
		"voce@suaempresa.com.br"
	checks_exigir_flag --portainer-domain "$PA_PORTAINER_DOMINIO" checks_validar_dominio \
		"painel.suaempresa.com.br"

	# A atualização não decide nada de novo: usa o que a instalação já
	# decidiu. Uma flag de instalação junto com --atualizar é sinal de
	# engano, e seguir em silêncio deixaria a pessoa achando que ela
	# teve efeito.
	if [[ "$PA_ATUALIZAR" -eq 1 ]]; then
		for arg in "$@"; do
			case "$arg" in
				--atualizar | --yes | -y) ;;
				*)
					ui_fatal \
						"A opção ${arg%%=*} não combina com --atualizar." \
						"A atualização usa o que a instalação já decidiu e leva o" \
						"Traefik e o Portainer para as versões recomendadas." \
						"Rode só com:" \
						"" \
						"    sudo bash ${0} --atualizar"
					;;
			esac
		done
	fi

	return 0
}

# ------------------------------------------------------------
# Detecção e checagens dependentes do estado
# ------------------------------------------------------------

base_detectar() {
	ui_etapa "Descobrindo a situação desta máquina"

	cenario_classificar

	if [[ "$PA_TEM_TRAEFIK" -eq 1 ]]; then
		ui_ok "Já existe um proxy Traefik nesta máquina"
		ui_detalhe "Ele será reaproveitado; nada da configuração dele será tocado."
		traefik_mostrar_deteccao
		base_detectar_portainer
		return 0
	fi

	# Sem proxy, as portas 80 e 443 precisam estar livres. Quem as
	# ocupa é servidor web instalado direto no sistema, e o
	# instalador não desliga serviço de ninguém.
	#
	# É aqui que moram as duas linhas da tabela de estados que
	# abortam, e é por isso que a checagem de portas não vive em
	# cenario.sh: ela só importa para quem vai subir um proxy.
	portas_livres "$([[ "$PA_TEM_DOCKER" -eq 0 ]] && printf 1 || printf 0)"

	if [[ "$PA_TEM_DOCKER" -eq 1 ]]; then
		ui_ok "Docker presente, sem proxy"
		ui_detalhe "Docker será reaproveitado; Traefik será instalado."
	else
		ui_ok "Máquina limpa"
		ui_detalhe "Docker, Compose e Traefik serão instalados."
	fi

	base_detectar_portainer
}

# base_detectar_portainer
#
# Um Portainer que já está no ar nunca é tocado, seja o que esta base
# instalou, seja o de outra pessoa: ele pode estar cuidando de
# containers que não são desta instalação.
#
# Desde 2026-11-12 ele também não é mais perguntado (decisão do Fabio,
# depois do ensaio do teste final). Rodar a base de novo pedia outra
# vez o subdomínio, e com Enter a tela dizia "Portainer não será
# instalado" ao lado de um Portainer funcionando. Agora a tela diz que
# ele foi encontrado e que fica como está.
#
# Vale para Portainer no ar. Com o compose gravado e o container
# parado, que é como fica uma base interrompida no meio, o caminho é o
# de sempre: a pergunta aparece, e o portainer_instalar mantém o
# compose e sobe o container.
base_detectar_portainer() {
	portainer_ja_existe || return 0

	PA_PORTAINER_ENCONTRADO=1

	local dominio
	dominio="$(portainer_dominio_instalado)"

	ui_ok "Já existe um Portainer nesta máquina"
	if [[ -n "$dominio" ]]; then
		ui_detalhe "Instalado por esta base, em https://${dominio}"
	fi
	ui_detalhe "Ele será mantido como está; nada dele será tocado."

	if [[ -n "$PA_PORTAINER_DOMINIO" ]]; then
		ui_detalhe "O --portainer-domain não tem efeito desta vez."
	fi
}

# ------------------------------------------------------------
# Perguntas
#
# Todas antes de qualquer alteração na máquina, como o resto do
# projeto. A base é dona da própria conversa quando roda sozinha,
# e com --yes não pergunta nada.
# ------------------------------------------------------------

base_perguntar() {
	local pergunta_acme=0
	local pergunta_portainer=0

	# O e-mail do ACME só é necessário quando este script vai
	# instalar o Traefik. Havendo proxy, quem emite certificado é
	# ele, com o e-mail que já tem.
	[[ "$PA_TEM_TRAEFIK" -eq 0 ]] && [[ -z "$PA_EMAIL_ACME" ]] &&
		pergunta_acme=1
	# Portainer já no ar não é perguntado: ver base_detectar_portainer.
	[[ "$PA_PORTAINER" -eq 1 ]] && [[ -z "$PA_PORTAINER_DOMINIO" ]] &&
		[[ "$PA_PORTAINER_ENCONTRADO" -eq 0 ]] &&
		pergunta_portainer=1

	# O Portainer entrou no fluxo normal, então no modo automático
	# o subdomínio passou a ser dado que falta, e não opção que
	# ninguém pediu. A regra do --yes é falhar dizendo o que falta,
	# em vez de escolher em silêncio: instalar sem DNS deixaria um
	# painel inacessível de pé, e pular calado contraria o que o
	# menu anuncia na opção 1.
	ui_etapa "Algumas perguntas antes de começar"

	if [[ "$pergunta_portainer" -eq 1 ]] && ! ui_interativo; then
		ui_fatal \
			"Falta o subdomínio do Portainer." \
			"No modo automático, escolha uma das duas:" \
			"" \
			"    --portainer-domain=painel.exemplo.com.br" \
			"    --sem-portainer"
	fi

	# A etapa aparece mesmo sem pergunta, para o contador não pular
	# número: com tudo vindo por opção, ou sem nada a decidir.
	if [[ "$pergunta_acme" -eq 0 ]] && [[ "$pergunta_portainer" -eq 0 ]]; then
		ui_info "Nada a perguntar desta vez."
		return 0
	fi

	ui_info "Depois daqui a instalação corre sozinha até o fim."

	if [[ "$pergunta_acme" -eq 1 ]]; then
		ui_vazio
		ui_info "O Let's Encrypt pede um e-mail para avisar sobre a"
		ui_info "renovação do certificado. Ele vai para a Let's Encrypt,"
		ui_info "não para a Play Ahead."
		ui_perguntar PA_EMAIL_ACME \
			"E-mail para o certificado SSL" \
			"" checks_validar_email
	fi

	if [[ "$pergunta_portainer" -eq 1 ]]; then
		ui_vazio
		ui_info "O Portainer é um painel para ver e mexer nos containers"
		ui_info "desta VPS pelo navegador. Ele precisa de um subdomínio"
		ui_info "próprio, com DNS apontando para cá."
		ui_detalhe "Aperte Enter para não instalar."

		if ! ui_perguntar_opcional PA_PORTAINER_DOMINIO \
			"Subdomínio do Portainer (ex: painel.suaempresa.com.br)" \
			checks_validar_dominio; then

			PA_PORTAINER=0
			ui_info "Portainer não será instalado."
		fi
	fi
}

# ------------------------------------------------------------
# Validação
# ------------------------------------------------------------

base_validar() {
	[[ "$PA_PORTAINER" -eq 1 ]] || return 0
	[[ "$PA_PORTAINER_ENCONTRADO" -eq 0 ]] || return 0
	[[ "$PA_SKIP_DNS" -eq 0 ]] || return 0

	ui_secao "Conferindo o DNS do Portainer"
	checks_ip_publico || true

	base_validar_ipv4
	checks_dns_aaaa "$PA_PORTAINER_DOMINIO" aviso
}

# base_validar_ipv4
#
# Separada para o AAAA rodar depois dela em qualquer caso, inclusive
# quando o IPv4 sai cedo.
base_validar_ipv4() {
	# Avisa em vez de abortar: o Portainer é opcional, e o resto da
	# base não depende do DNS dele.
	if [[ -z "$PA_IP_PUBLICO" ]]; then
		ui_aviso "Não consegui descobrir o IP desta máquina; seguindo."
		return 0
	fi

	local resolvidos=()
	mapfile -t resolvidos < <(
		getent ahostsv4 "$PA_PORTAINER_DOMINIO" 2>/dev/null |
			awk '{print $1}' | sort -u
	)

	if [[ "${#resolvidos[@]}" -eq 0 ]]; then
		ui_aviso "${PA_PORTAINER_DOMINIO} ainda não resolve para nenhum IP."
		ui_detalhe "O Portainer vai subir, mas o domínio só abre depois de"
		ui_detalhe "o DNS apontar para ${PA_IP_PUBLICO}."
		return 0
	fi

	if [[ " ${resolvidos[*]} " == *" ${PA_IP_PUBLICO} "* ]]; then
		ui_ok "DNS de ${PA_PORTAINER_DOMINIO} aponta para esta VPS"
		return 0
	fi

	if checks_ip_em_cdn "${resolvidos[0]}"; then
		ui_aviso "${PA_PORTAINER_DOMINIO} está atrás de CDN; seguindo."
		return 0
	fi

	ui_aviso "${PA_PORTAINER_DOMINIO} aponta para outro servidor."
	ui_detalhe "resolve para: ${resolvidos[*]}"
	ui_detalhe "esta VPS é:   ${PA_IP_PUBLICO}"
	ui_detalhe "O Portainer vai subir, mas o domínio não vai abrir."
}

# ------------------------------------------------------------
# Confirmação
# ------------------------------------------------------------

# base_confirmar
#
# Último ponto antes de escrever qualquer coisa. Diz em palavras o
# que vai ser feito com cada peça, e não só o que foi respondido:
# "reaproveitar" e "instalar" são decisões que a pessoa precisa
# poder conferir antes de o script mexer na máquina.
base_confirmar() {
	local ram acao_swap
	ram="$(sistema_ram_mb)"

	if [[ "$PA_NO_SWAP" -eq 1 ]]; then
		acao_swap="não mexer, por --no-swap"
	elif sistema_tem_swap; then
		acao_swap="já existe, manter"
	elif [[ "$ram" -lt "$PA_RAM_SWAP_MB" ]]; then
		acao_swap="criar 2 GB (RAM de ${ram} MB)"
	else
		acao_swap="dispensado (RAM de ${ram} MB)"
	fi

	# Usa os sinalizadores que cenario_classificar preencheu, e não
	# uma pergunta nova ao Docker: o resumo tem de dizer o que o
	# resto do fluxo decidiu, não fazer a própria leitura.
	local acao_docker="instalar"
	[[ "$PA_TEM_DOCKER" -eq 1 ]] && [[ "$PA_TEM_COMPOSE" -eq 1 ]] &&
		acao_docker="reaproveitar $(docker_versao)"

	local acao_traefik="instalar ${PA_TRAEFIK_VERSAO}"
	[[ "$PA_TEM_TRAEFIK" -eq 1 ]] &&
		acao_traefik="reaproveitar o que já está no ar"

	# Cada linha leva a origem do valor. Swap, Docker e Traefik
	# saem de leitura da máquina; e-mail do SSL e subdomínio do
	# Portainer saem da pessoa, e são os dois que um erro de
	# digitação estraga em silêncio: e-mail errado no ACME e
	# subdomínio errado no Portainer só aparecem depois, quando o
	# certificado falha.
	local -a itens=(
		"Swap" "$acao_swap" detectado
		"Docker e Compose" "$acao_docker" detectado
		"Traefik" "$acao_traefik" detectado
	)

	[[ "$PA_TEM_TRAEFIK" -eq 0 ]] &&
		itens+=("E-mail do SSL" "$PA_EMAIL_ACME" informado)

	if [[ "$PA_PORTAINER_ENCONTRADO" -eq 1 ]]; then
		itens+=("Portainer" "manter o que já está no ar" detectado)
	elif [[ "$PA_PORTAINER" -eq 1 ]]; then
		itens+=("Portainer" "https://${PA_PORTAINER_DOMINIO}" informado)
	else
		itens+=("Portainer" "não instalar" informado)
	fi

	if [[ "$PA_ORACLE" -eq 1 ]]; then
		if oracle_firewall_precisa; then
			itens+=("Firewall do Ubuntu" "liberar só as portas 80 e 443" detectado)
		else
			itens+=("Firewall do Ubuntu" "80 e 443 já liberadas" detectado)
		fi
		itens+=("Painel da Oracle" "abrir 80 e 443, logo abaixo" detectado)
	fi

	ui_resumo "Confira antes de começar" "${itens[@]}"

	# Fica entre o resumo e a pergunta, para estar na tela na hora de
	# responder: sem a lista de segurança aberta, o SSL não sai.
	oracle_passo_a_passo
	ui_confirmar_resumo
}

# ------------------------------------------------------------
# Instalação
# ------------------------------------------------------------

base_instalar() {
	ui_marcar_alteracao
	ui_etapa "Preparando a máquina"

	sistema_criar_swap "$PA_NO_SWAP"
	oracle_liberar_portas
	docker_garantir

	if [[ "$PA_TEM_TRAEFIK" -eq 1 ]]; then
		ui_ok "Traefik já existente mantido como está"
		return 0
	fi

	traefik_instalar "$PA_EMAIL_ACME"
}

# ------------------------------------------------------------
# Bloco final
# ------------------------------------------------------------

base_bloco_final() {
	ui_etapa "Base pronta"

	ui_quadro "A infraestrutura compartilhada está no ar" \
		"Docker"$'\t'"$(docker_versao)" \
		"Compose"$'\t'"$(docker_compose_versao)" \
		"Rede do proxy"$'\t'"${PA_TRAEFIK_NETWORK:-${PA_TRAEFIK_REDE}}" \
		"Entrypoint"$'\t'"${PA_TRAEFIK_ENTRYPOINT:-websecure}" \
		"Certresolver"$'\t'"${PA_TRAEFIK_CERTRESOLVER:-nenhum}"

	if [[ -n "$PA_SWAP_CRIADO" ]]; then
		ui_info "Um arquivo de swap de 2 GB foi criado em ${PA_SWAP_CRIADO}"
		ui_info "porque esta máquina tem pouca memória."
	fi

	portainer_bloco_final

	# Repetido aqui porque o de antes já rolou para fora da tela, e
	# é a causa mais provável de o SSL não sair na Oracle.
	oracle_passo_a_passo

	ui_vazio
	if [[ "${PA_PELO_MENU:-0}" == "1" ]]; then
		# Rodando pelo menu, a lista volta assim que isto termina:
		# mandar baixar o mautic7.sh por curl seria apontar para
		# fora de algo que a pessoa já tem na tela.
		ui_info "Agora instale as ferramentas que quiser. O menu volta"
		ui_info "em seguida: escolha a próxima por lá."
	else
		ui_info "Agora instale as ferramentas que quiser. Cada uma tem o"
		ui_info "seu próprio instalador e reaproveita esta base:"
		ui_detalhe "Mautic 7:  https://get.playahead.com.br/mautic7"
	fi
	ui_vazio
	ui_info "Quer receber avisos de novas versões, correções e conteúdos"
	ui_info "da Play Ahead sobre automação de marketing?"
	ui_detalhe "https://playahead.com.br/avisos"
	ui_vazio
}

# ------------------------------------------------------------
# main
# ------------------------------------------------------------

main() {
	main_parse_flags "$@"

	ui_init "$PA_NAO_INTERATIVO"
	ui_tratar_interrupcao \
		"Para continuar, rode o mesmo comando de novo: a base" \
		"reaproveita o que já foi instalado e segue do ponto que faltou."
	ui_cabecalho

	# A atualização tem fluxo próprio. Das checagens de máquina ela só
	# precisa do bash e do root: o piso de RAM e de disco da instalação
	# não vale para uma máquina que já está em uso.
	if [[ "$PA_ATUALIZAR" -eq 1 ]]; then
		ui_etapas 5
		ui_etapa "Conferindo o servidor"
		checks_bash
		checks_root
		base_atualizar
		return 0
	fi

	# Sete etapas: servidor, situação, perguntas, resumo, preparo da
	# máquina, Portainer e o fim.
	ui_etapas 7

	checks_sistema
	base_detectar
	oracle_detectar
	base_perguntar
	base_validar
	base_confirmar
	base_instalar

	if [[ "$PA_PORTAINER_ENCONTRADO" -eq 1 ]]; then
		ui_etapa "Portainer"
		ui_ok "Portainer já existente mantido como está"
		if [[ -f "$PA_PORTAINER_CREDENCIAIS" ]]; then
			ui_detalhe "O endereço e a senha dele estão em ${PA_PORTAINER_CREDENCIAIS}"
		fi
	elif [[ "$PA_PORTAINER" -eq 1 ]]; then
		portainer_instalar "$PA_PORTAINER_DOMINIO" || true
	else
		ui_etapa "Portainer"
		ui_info "Não será instalado, por escolha."
	fi

	base_bloco_final
}

# ============================================================
# Ponto de entrada
# ============================================================

main "$@"
PA_FIM_DO_INSTALADOR_BASE
}

menu_registrar "base.sh" "0.1.1" \
	"Base" \
	"Docker, Traefik e Portainer. Uma vez por VPS." \
	"infraestrutura" \
	"/opt/playahead/traefik/docker-compose.yml /opt/playahead/portainer/docker-compose.yml"

# ===== INSTALADOR mautic7.sh =====
menu_conteudo_mautic7() {
	cat <<'PA_FIM_DO_INSTALADOR_MAUTIC7'
#!/usr/bin/env bash
# ============================================================
# VOCÊ ESTÁ LENDO UM ARQUIVO. NADA FOI INSTALADO AINDA.
#
# Se esta tela apareceu depois de um comando `less`, é o
# `less` que está mostrando o arquivo para você conferir.
#
#   seta para baixo, seta para cima    rolam uma linha
#   Espaço                             rola uma tela
#   q                                  sai e volta para o terminal
#
# Para instalar, aperte q e rode o próximo comando do tutorial.
# ============================================================
# PLAY AHEAD INSTALLER
# Mautic 7 em Docker
# https://playahead.com.br
#
# Versão: 0.1.1
# Build:  2026-12-10T18:15:12Z
# Fonte:  https://github.com/play-ahead/playahead-installer
#
# Licença MIT. Consulte o arquivo LICENSE.
#
# AVISO
# Este script altera a configuração do servidor onde é executado:
# instala pacotes, cria containers, volumes e regras de rede.
# Execute apenas em servidor dedicado a esta finalidade e do qual
# você tenha cópia de segurança.
#
# O software é fornecido "como está", sem garantia de qualquer
# espécie. A Play Ahead não se responsabiliza por perda de dados,
# indisponibilidade ou danos decorrentes do uso.
#
# Leia o código antes de executar.
# ============================================================
#
# ARQUIVO GERADO POR build.sh. NÃO EDITE AQUI.
# O código-fonte é modular e vive em lib/*.sh, em https://github.com/play-ahead/playahead-installer
# ============================================================

set -euo pipefail

# ============================================================
# lib/ui.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/ui.sh
# Cores, mensagens, perguntas e esperas.
#
# Esta é uma biblioteca: carregar o arquivo não executa nada,
# só define funções. Quem liga as cores é ui_init, chamada pelo
# orquestrador depois do parse das flags.
#
# Depois do build.sh este arquivo vira um trecho do
# dist/mautic7.sh e passa a dividir o escopo global com as
# outras libs. Daí duas regras que valem para o arquivo todo:
#
#   1. Todo nome público leva prefixo ui_ ou PA_.
#   2. Nada de `return` fora de função e nada de `readonly` no
#      topo. Num arquivo concatenado isso deixa de ser código
#      de biblioteca e vira código de script, onde `return`
#      é erro de sintaxe.
#
# Toda mensagem passa por ui_linha. Quando o log de execução
# for decidido, é o único ponto que precisa mudar.
# ============================================================

# ============================================================
# TEMA
#
# A cara do instalador está toda neste bloco: o logo, as cores, os
# símbolos, a moldura e o formato dos títulos. Trocar o visual é
# mexer só aqui. O resto do arquivo desenha a tela a partir destas
# variáveis, e nenhuma outra lib escolhe cor ou caractere.
#
# Há outros dois temas prontos em docs/visual/, cada um com este
# mesmo bloco preenchido de outro jeito. Para trocar, copie o bloco
# de lá por cima deste, do "TEMA" ao "FIM DO TEMA", e rode
# ./build.sh. Para ver um tema na tela sem instalar nada:
#
#     bash docs/visual/previa.sh docs/visual/tema-1-marca-na-moldura.sh
#
# Tema em uso: 2, letras em bloco entre duas linhas.
# ============================================================

# O logo, como aparece na tela. Está escrito com os mesmos caracteres
# que vão para o terminal, para quem lê este arquivo antes de rodar
# ver o desenho, e não uma lista de códigos.
PA_TEMA_LOGO=(
	'█▀█ █   █▀█ █ █   █▀█ █ █ █▀▀ █▀█ █▀▄'
	'█▀▀ █   █▀█ ▀█▀   █▀█ █▀█ █▀▀ █▀█ █ █'
	'▀   ▀▀▀ ▀ ▀  ▀    ▀ ▀ ▀ ▀ ▀▀▀ ▀ ▀ ▀▀'
)

# O nome por extenso, para o tema em que o logo é um desenho e o nome
# precisa vir escrito ao lado. Aqui o logo já é o nome.
PA_TEMA_NOME=""

# Como o logo é apresentado:
#   linhas   entre uma linha em cima e outra embaixo
#   caixa    dentro de uma moldura fechada, com o nome ao lado
#   barra    com uma barra vertical à esquerda
PA_TEMA_CABECALHO="linhas"

# O quadro final, com o endereço e as senhas: "linhas" ou "caixa".
PA_TEMA_QUADRO="linhas"

# Largura do que é desenhado, sem a margem. Com a margem e as bordas
# cabe nas 80 colunas de um terminal padrão.
PA_TEMA_LARGURA=68

# Margens, em colunas: onde começam as linhas e as molduras, os
# títulos, e o que acontece dentro de cada etapa. O detalhe de cada
# coisa fica duas colunas depois.
PA_TEMA_MARGEM_MOLDURA=2
PA_TEMA_MARGEM_TITULO=3
PA_TEMA_MARGEM_ITEM=3

# Título de etapa. {n} é o número da etapa e {t} o total. O que vem
# antes do título sai na cor da marca; o que vem depois, apagado. O
# teste fixo lê estas duas linhas para conferir o contador.
PA_TEMA_ETAPA_ANTES="[{n}/{t}] "
PA_TEMA_ETAPA_DEPOIS=""

# 1 para passar uma linha embaixo do título de etapa.
PA_TEMA_ETAPA_LINHA=0

# Título sem número: o que vem antes dele, e se leva linha embaixo.
PA_TEMA_SECAO_ANTES=""
PA_TEMA_SECAO_LINHA=1

# Lista do menu: o número de cada item ({n}), e se a lista fecha com
# outra linha.
PA_TEMA_LISTA_NUMERO="{n}"
PA_TEMA_LISTA_FECHA=1

# Símbolos: o passo em andamento, os três resultados, e a marca do
# que veio da pessoa na tela de confirmação.
PA_TEMA_SIMBOLO_PASSO="›"
PA_TEMA_SIMBOLO_OK="✓"
PA_TEMA_SIMBOLO_AVISO="!"
PA_TEMA_SIMBOLO_ERRO="✗"
PA_TEMA_SIMBOLO_INFORMADO=">"

# Peças das linhas e da moldura. Os cantos na ordem: de cima à
# esquerda, de cima à direita, de baixo à esquerda, de baixo à
# direita.
PA_TEMA_TRACO="─"
PA_TEMA_LADO="│"
PA_TEMA_CANTOS=("┌" "┐" "└" "┘")
PA_TEMA_BARRA="▌"

# Cores, em códigos ANSI: o que vai entre "ESC[" e "m". São poucas de
# propósito. A da marca fica só na identidade: o logo, as linhas do
# cabeçalho, o contador de etapas e os números do menu. Verde,
# amarelo e vermelho dizem o resultado de cada passo, e mais nada. O
# resto é texto normal, em negrito ou apagado.
#
# A cor da marca e o cinza do texto apagado só existem na paleta de
# 256 cores. Terminal que não a anuncia recebe as "BASICA", das 8
# cores. Sem terminal, ou com NO_COLOR, não sai cor nenhuma.
PA_TEMA_COR_MARCA="38;5;135"
PA_TEMA_COR_MARCA_BASICA="0;35"
PA_TEMA_COR_FRACA="38;5;245"
PA_TEMA_COR_FRACA_BASICA="0;90"
PA_TEMA_COR_OK="0;32"
PA_TEMA_COR_AVISO="0;33"
PA_TEMA_COR_ERRO="1;31"
PA_TEMA_COR_DESTAQUE="1"

# ============================================================
# FIM DO TEMA
# ============================================================

# ------------------------------------------------------------
# Estado
# ------------------------------------------------------------

# Preenchidas por ui_init, a partir das cores do tema. Vazias por
# padrão para que o arquivo funcione mesmo se alguém esquecer de
# inicializar, e para a saída sem terminal não levar código nenhum.
PA_COR_RESET=""
PA_COR_MARCA=""
PA_COR_OK=""
PA_COR_AVISO=""
PA_COR_ERRO=""
PA_COR_FRACA=""
PA_COR_DESTAQUE=""

# 1 quando dá para perguntar: --yes ausente e stdin é terminal.
PA_INTERATIVO=0

# O que o cabeçalho diz embaixo do logo, no lugar do nome da
# ferramenta. Só o menu preenche. Nasce vazia aqui, e não só no menu,
# para um valor herdado do ambiente de quem roda nunca chegar ao
# cabeçalho de um instalador: é ele que diz ao suporte qual instalador
# rodou.
PA_TITULO=""

# Modo do terminal, guardado pelo ui_init e devolvido no EXIT.
PA_TERMINAL_MODO=""

# Contador de etapas. Cada instalador diz o total com ui_etapas, e
# cada ui_etapa avança um. Com o total em zero, que é o caso do menu,
# ui_etapa vira um título sem número.
PA_UI_ETAPAS_TOTAL=0
PA_UI_ETAPA_N=0

# As margens do tema, já em espaços, e a largura das linhas. Quem
# preenche é ui_tema_aplicar.
PA_UI_M_MOLDURA=""
PA_UI_M_TITULO=""
PA_UI_M_ITEM=""
PA_UI_M_DETALHE=""
PA_UI_LARGURA_LINHA=0

# ui_tema_aplicar
#
# Calcula o que é derivado do tema. Roda quando este arquivo é
# carregado e de novo no ui_init, para valer também quando um tema é
# carregado por cima deste, como faz o docs/visual/previa.sh.
ui_tema_aplicar() {
	printf -v PA_UI_M_MOLDURA '%*s' "$PA_TEMA_MARGEM_MOLDURA" ''
	printf -v PA_UI_M_TITULO '%*s' "$PA_TEMA_MARGEM_TITULO" ''
	printf -v PA_UI_M_ITEM '%*s' "$PA_TEMA_MARGEM_ITEM" ''
	printf -v PA_UI_M_DETALHE '%*s' "$((PA_TEMA_MARGEM_ITEM + 2))" ''

	# As linhas que separam as etapas fecham na mesma coluna do
	# cabeçalho. Na caixa isso inclui as duas bordas.
	PA_UI_LARGURA_LINHA="$PA_TEMA_LARGURA"
	if [[ "$PA_TEMA_CABECALHO" == "caixa" ]]; then
		PA_UI_LARGURA_LINHA=$((PA_TEMA_LARGURA + 2))
	fi
}

ui_tema_aplicar

# Coluna onde os valores do resumo começam, em caracteres.
PA_RESUMO_COLUNA=20

# ------------------------------------------------------------
# Inicialização
# ------------------------------------------------------------

# ui_init [nao_interativo]
#
# Liga cores quando a saída é um terminal, respeitando a
# convenção NO_COLOR (https://no-color.org).
#
# O modo interativo cai sozinho quando stdin não é terminal.
# Sem isso, um `curl | bash` (que o tutorial desaconselha mas
# que alguém vai tentar) leria EOF em cada pergunta e adotaria
# todos os defaults em silêncio.
ui_init() {
	local nao_interativo="${1:-0}"

	ui_tema_aplicar

	if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-dumb}" != "dumb" ]]; then
		local esc=$'\033['
		PA_COR_RESET="${esc}0m"
		PA_COR_OK="${esc}${PA_TEMA_COR_OK}m"
		PA_COR_AVISO="${esc}${PA_TEMA_COR_AVISO}m"
		PA_COR_ERRO="${esc}${PA_TEMA_COR_ERRO}m"
		PA_COR_DESTAQUE="${esc}${PA_TEMA_COR_DESTAQUE}m"

		# A cor da marca só existe na paleta de 256 cores. Terminal
		# que não a anuncia recebe a das 8 cores básicas.
		if [[ "${TERM}" == *256color* ]]; then
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA}m"
		else
			PA_COR_MARCA="${esc}${PA_TEMA_COR_MARCA_BASICA}m"
			PA_COR_FRACA="${esc}${PA_TEMA_COR_FRACA_BASICA}m"
		fi
	fi

	if [[ "$nao_interativo" == "1" ]]; then
		PA_INTERATIVO=0
	elif [[ -t 0 ]]; then
		PA_INTERATIVO=1
	else
		PA_INTERATIVO=0
	fi

	# Guarda o modo do terminal e promete devolvê-lo.
	#
	# O ui_descartar_entrada troca o modo por alguns
	# milissegundos e devolve em seguida. O trap cobre a morte
	# dentro dessa janela: um Ctrl-C ali deixaria o terminal sem
	# edição de linha depois de o script sair, e a pessoa não
	# teria como saber por que o Backspace parou de funcionar.
	if ui_interativo; then
		PA_TERMINAL_MODO="$(stty -g 2>/dev/null || true)"
		[[ -n "$PA_TERMINAL_MODO" ]] &&
			trap ui_restaurar_terminal EXIT
	fi
}

# ------------------------------------------------------------
# Ctrl-C
# ------------------------------------------------------------

# Etapa em andamento, guardada por ui_passo e ui_secao, e o que o
# tratador do Ctrl-C precisa saber para dizer algo útil.
PA_UI_ETAPA=""
PA_UI_ALTEROU=0
PA_UI_DICA_INTERRUPCAO=()
PA_UI_FD_TELA=1

# ui_tratar_interrupcao <linhas da dica...>
#
# Cada instalador chama depois do ui_init, com a dica do que fazer
# para continuar. O menu não chama: o filho que ele roda morre com
# 130, e o menu já mostra "interrompido" e volta para a lista.
#
# Até 2026-10-22 o Ctrl-C matava o instalador sem imprimir nada:
# medido num pty, a tela terminava no "^C". A pessoa não sabia em
# que etapa tinha parado, nem se rodar de novo era seguro.
ui_tratar_interrupcao() {
	PA_UI_DICA_INTERRUPCAO=("$@")

	# Cópia da saída de agora, que é a tela. Ver ui_mensagem_interrupcao.
	exec {PA_UI_FD_TELA}>&1

	trap ui_ao_interromper INT
}

# ui_marcar_alteracao
#
# Chamada pelo instalador quando começa a mexer na máquina. Antes
# disso, o Ctrl-C pode dizer que nada foi alterado.
ui_marcar_alteracao() {
	PA_UI_ALTEROU=1
}

# ui_ao_interromper
#
# Sai com 130, o código de quem morre por SIGINT, para o menu
# continuar reconhecendo a interrupção. O trap de EXIT do ui_init
# roda em seguida e devolve o terminal.
ui_ao_interromper() {
	trap - INT
	ui_mensagem_interrupcao >&"$PA_UI_FD_TELA" 2>&1
	exit 130
}

# ui_mensagem_interrupcao
#
# Escrita sempre na cópia da saída guardada por
# ui_tratar_interrupcao, e não na saída do momento. O trap roda
# com os redirecionamentos do comando interrompido ainda ativos:
# medido em 2026-10-22, o Ctrl-C caiu dentro do ui_aguardar_ate,
# que roda a checagem com >/dev/null, e a mensagem inteira foi
# para o /dev/null. A tela terminava no "^C", com saída 130.
ui_mensagem_interrupcao() {
	ui_vazio
	ui_erro "Interrompido (Ctrl-C)${PA_UI_ETAPA:+ em: ${PA_UI_ETAPA}}"

	if [[ "$PA_UI_ALTEROU" -eq 0 ]]; then
		ui_detalhe "Nada foi alterado nesta máquina ainda."
		ui_detalhe "Rode de novo quando quiser."
	else
		ui_detalhe "Nada foi desfeito: o que já foi feito continua aí."
		local linha
		for linha in "${PA_UI_DICA_INTERRUPCAO[@]}"; do
			ui_detalhe "$linha"
		done
	fi
	ui_vazio
}

# ui_restaurar_terminal
#
# Devolve o modo salvo pelo ui_init. Roda no EXIT, e por isso
# não imprime nada: no caminho de erro a mensagem útil já foi
# impressa pelo ui_fatal, e ruído depois dela atrapalha.
ui_restaurar_terminal() {
	[[ -n "${PA_TERMINAL_MODO:-}" ]] || return 0
	stty "$PA_TERMINAL_MODO" 2>/dev/null || true
	return 0
}

# ui_interativo
#
# Verdadeiro quando ainda dá para perguntar alguma coisa.
ui_interativo() {
	[[ "$PA_INTERATIVO" == "1" ]]
}

# ------------------------------------------------------------
# Primitiva de saída
# ------------------------------------------------------------

# ui_linha <texto...>
#
# Único ponto de escrita do módulo.
#
# Só o ui_fatal vai para stderr. Todo o resto fica no stdout,
# inclusive ui_aviso e ui_erro.
#
# A razão é ordem. Aviso e erro quase sempre vêm seguidos de
# ui_info e ui_detalhe explicando o que aconteceu, e separar os
# dois fluxos faz as linhas trocarem de lugar assim que a saída é
# redirecionada para um arquivo: a linha mais importante aparece
# no meio da explicação dela mesma.
#
# Visto duas vezes. Primeiro na tabela de detecção do Traefik,
# onde o aviso aparecia depois dos próprios detalhes, o que moveu
# ui_aviso para o stdout. Depois na verificação de roteamento, com
# ui_erro, o que fechou a regra.
#
# O ui_fatal é a exceção porque o bloco dele é inteiro no stderr,
# cabeçalho e ajuda juntos, então não se parte.
ui_linha() {
	printf '%s\n' "$*"
}

ui_linha_erro() {
	printf '%s\n' "$*" >&2
}

# ------------------------------------------------------------
# Mensagens
# ------------------------------------------------------------

# As margens vêm do tema. O que acontece dentro de uma etapa começa
# sempre na mesma coluna, e o detalhe de cada coisa duas colunas
# depois. Assim a marca de resultado fica sempre no mesmo lugar, e o
# texto dela alinha com o detalhe de baixo.

ui_info() {
	ui_linha "${PA_UI_M_ITEM}$*"
}

# ui_passo <texto...>
#
# O que o instalador está fazendo agora, dentro de uma etapa.
ui_passo() {
	PA_UI_ETAPA="$*"
	ui_linha "${PA_UI_M_ITEM}${PA_COR_MARCA}${PA_TEMA_SIMBOLO_PASSO}${PA_COR_RESET} ${PA_COR_DESTAQUE}$*${PA_COR_RESET}"
}

ui_ok() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_OK}${PA_TEMA_SIMBOLO_OK}${PA_COR_RESET} $*"
}

ui_aviso() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_AVISO}${PA_TEMA_SIMBOLO_AVISO}${PA_COR_RESET} $*"
}

# ui_erro <texto...>
#
# Diagnóstico que NÃO encerra o script, e por isso vai no stdout,
# junto com as linhas de ui_info e ui_detalhe que o explicam.
#
# Isso corrige um defeito de ordem: com a mensagem no stderr e a
# explicação no stdout, quem redireciona a saída para arquivo
# recebe os dois blocos embaralhados, e a linha mais importante
# aparece no meio da explicação dela mesma. Foi visto ao testar a
# verificacao de roteamento.
#
# A regra passou a ser simples: só o ui_fatal escreve no stderr,
# porque só ele encerra o script.
ui_erro() {
	ui_linha "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} $*"
}

# ui_detalhe <texto...>
#
# Informação secundária: caminho de arquivo, valor detectado,
# comando sugerido. Recuada e apagada de propósito, para não
# competir com a mensagem principal.
ui_detalhe() {
	ui_linha "${PA_UI_M_DETALHE}${PA_COR_FRACA}$*${PA_COR_RESET}"
}

ui_vazio() {
	ui_linha ""
}

# ui_repetir <caractere> <vezes>
ui_repetir() {
	local preenchido
	printf -v preenchido '%*s' "$2" ''
	printf '%s' "${preenchido// /$1}"
}

ui_separador() {
	ui_linha "${PA_UI_M_MOLDURA}${PA_COR_FRACA}$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")${PA_COR_RESET}"
}

# ui_numeros <formato> <n> [total]
#
# Troca {n} e {t} de um formato do tema pelos números.
ui_numeros() {
	local texto="$1"
	texto="${texto//\{n\}/$2}"
	texto="${texto//\{t\}/${3:-}}"
	printf '%s' "$texto"
}

# ui_secao <titulo>
#
# Título sem número, para o que acontece dentro de uma etapa ou fora
# da contagem: o que foi encontrado no Traefik, uma instalação que já
# existia.
ui_secao() {
	PA_UI_ETAPA="$1"
	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${PA_TEMA_SECAO_ANTES}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}"
	if [[ "$PA_TEMA_SECAO_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ui_etapas <total>
#
# Diz quantas etapas este instalador tem e zera a contagem. O total
# é do caminho inteiro: uma etapa que não tem nada a fazer ainda
# aparece, dizendo isso, para o contador nunca pular número.
ui_etapas() {
	PA_UI_ETAPAS_TOTAL="$1"
	PA_UI_ETAPA_N=0
}

# ui_etapa <titulo>
#
# Título de etapa, com o contador no formato do tema.
ui_etapa() {
	if [[ "$PA_UI_ETAPAS_TOTAL" -eq 0 ]]; then
		ui_secao "$1"
		return 0
	fi

	PA_UI_ETAPA_N=$((PA_UI_ETAPA_N + 1))
	PA_UI_ETAPA="$1"

	local antes depois
	antes="$(ui_numeros "$PA_TEMA_ETAPA_ANTES" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"
	depois="$(ui_numeros "$PA_TEMA_ETAPA_DEPOIS" "$PA_UI_ETAPA_N" "$PA_UI_ETAPAS_TOTAL")"

	ui_vazio
	ui_linha "${PA_UI_M_TITULO}${PA_COR_MARCA}${antes}${PA_COR_RESET}${PA_COR_DESTAQUE}$1${PA_COR_RESET}${PA_COR_FRACA}${depois}${PA_COR_RESET}"
	if [[ "$PA_TEMA_ETAPA_LINHA" -eq 1 ]]; then
		ui_separador
	fi
}

# ------------------------------------------------------------
# Resumo
# ------------------------------------------------------------

# ui_largura <texto>
#
# Largura de exibição em caracteres.
#
# Nem `${#texto}` nem o `%-16s` do printf servem: os dois contam
# bytes quando o locale não é UTF-8, e daí todo rótulo acentuado
# desloca a coluna. Em vez de depender do locale da máquina, conta
# removendo os bytes de continuação do UTF-8, os que começam com
# 10xxxxxx, na faixa 0x80 a 0xBF.
ui_largura() {
	LC_ALL=C printf '%s' "$1" | LC_ALL=C tr -d '\200-\277' | LC_ALL=C wc -c
}

# ui_resumo <titulo> [<rotulo> <valor> <origem>]...
#
# A tela de confirmação antes de começar. Existe por dois
# motivos, e os dois são de gente, não de código: pegar domínio
# digitado errado antes de o Let's Encrypt falhar, e dar um
# momento de narrar, no vídeo, o que vai acontecer.
#
# A <origem> de cada linha é uma destas três:
#
#   informado   veio da pessoa, digitado ou por flag
#   detectado   lido desta máquina
#   padrao      valor que o script traz de fábrica
#
# Só o "informado" recebe marca na tela, e a razão vem do teste
# de 2026-09-30: o resumo mostrou um e-mail errado, fruto de
# colagem, e passou batido no meio de dez linhas todas com o
# mesmo peso visual. Detectado e padrão a pessoa não tem como
# conferir; informado é o único grupo em que ela é a fonte, e
# portanto o único em que ela pode achar o erro.
#
# A marca é um caractere, e não só cor, porque cor não existe com
# NO_COLOR nem quando a saída vai para arquivo.
ui_resumo() {
	local titulo="$1"
	shift

	ui_etapa "$titulo"

	local rotulo valor origem preenchimento marca cor reset
	local tem_informado=0

	while [[ "$#" -ge 3 ]]; do
		rotulo="$1"
		valor="${2//[[:cntrl:]]/}"
		origem="$3"
		shift 3

		preenchimento=$((PA_RESUMO_COLUNA - $(ui_largura "$rotulo")))
		[[ "$preenchimento" -lt 1 ]] && preenchimento=1

		if [[ "$origem" == "informado" ]]; then
			marca="${PA_TEMA_SIMBOLO_INFORMADO} "
			cor="$PA_COR_DESTAQUE"
			reset="$PA_COR_RESET"
			tem_informado=1
		else
			marca="  "
			cor=""
			reset=""
		fi

		printf '%s%s%s%*s%s%s%s\n' \
			"$PA_UI_M_ITEM" "$marca" "$rotulo" "$preenchimento" "" \
			"$cor" "$valor" "$reset"
	done

	# Sobra de argumento é erro de programação, não de quem roda:
	# alguém passou um par onde o formato pede trio. Falhar alto
	# aqui é melhor que imprimir um resumo incompleto na tela em
	# que a pessoa vai confiar para decidir.
	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_resumo recebeu $# argumento(s) sobrando (erro interno)."
	fi

	if [[ "$tem_informado" -eq 1 ]]; then
		ui_vazio
		ui_detalhe "${PA_TEMA_SIMBOLO_INFORMADO} veio de você. Confira estes com atenção."
	fi

	ui_vazio
}

# ui_confirmar_resumo
#
# Pergunta se pode começar, depois do resumo.
#
# O resumo é impresso sempre, inclusive com --yes: ele vale como
# registro do que foi decidido naquela execução. A pergunta é que
# não aparece no modo automático.
ui_confirmar_resumo() {
	ui_interativo || return 0

	if ui_confirmar "Posso começar?" 1; then
		return 0
	fi

	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio
	exit 0
}

# ------------------------------------------------------------
# Falha
# ------------------------------------------------------------

# ui_fatal <mensagem> [linha_de_ajuda...]
#
# Encerra com código 1. As linhas seguintes à mensagem são
# impressas como detalhe: é onde entra o "como resolver".
#
# Nunca chamar dentro de $( ). Numa substituição de comando o
# exit encerra apenas o subshell e o script segue como se nada
# tivesse acontecido. É por isso que ui_perguntar devolve o
# valor por nameref em vez de imprimir no stdout.
ui_fatal() {
	local mensagem="$1"
	shift

	# Tudo no stderr, inclusive o cabecalho: aqui o bloco inteiro
	# e o erro final, e parti-lo entre dois fluxos embaralha a
	# mensagem com a ajuda dela.
	ui_linha_erro ""
	ui_linha_erro "${PA_UI_M_ITEM}${PA_COR_ERRO}${PA_TEMA_SIMBOLO_ERRO}${PA_COR_RESET} ${mensagem}"

	local ajuda
	for ajuda in "$@"; do
		ui_linha_erro "${PA_UI_M_DETALHE}${PA_COR_FRACA}${ajuda}${PA_COR_RESET}"
	done

	ui_linha_erro ""
	exit 1
}

# ------------------------------------------------------------
# Cabeçalho
# ------------------------------------------------------------

# ui_aviso_legal <margem>
#
# O aviso que o CLAUDE.md exige em toda execução. Em texto corrido,
# fora de qualquer moldura: é para ser lido, e moldura em volta de
# parágrafo atrapalha.
ui_aviso_legal() {
	local m="$1"

	ui_linha "${m}${PA_COR_AVISO}AVISO${PA_COR_RESET}"
	ui_linha "${m}Este script altera a configuração do servidor onde é executado:"
	ui_linha "${m}instala pacotes, cria containers, volumes e regras de rede."
	ui_linha "${m}Execute apenas em servidor dedicado a esta finalidade e do qual"
	ui_linha "${m}você tenha cópia de segurança."
	ui_vazio
	ui_linha "${m}O software é fornecido \"como está\", sem garantia de qualquer"
	ui_linha "${m}espécie. A Play Ahead não se responsabiliza por perda de dados,"
	ui_linha "${m}indisponibilidade ou danos decorrentes do uso."
	ui_vazio
	ui_linha "${m}Leia o código antes de executar."
}

# ui_cabecalho
#
# O logo, o que este arquivo instala, a versão, o site, a licença e o
# aviso. Imprime e faz uma pausa curta, sem pedir confirmação
# digitada: "digite concordo" travaria a instalação automatizada e
# atrapalharia a gravação do vídeo.
#
# O nome da empresa e o CNPJ não aparecem aqui, por decisão do Fabio
# em 2026-11-12. O titular da licença está no arquivo LICENSE, que é
# onde a licença MIT o exige.
#
# São três jeitos de apresentar o logo, e quem escolhe é o tema, em
# PA_TEMA_CABECALHO.
ui_cabecalho() {
	# PA_TITULO só existe no menu, que não é de ferramenta nenhuma.
	local ferramenta="${PA_TITULO:-${PA_FERRAMENTA:-Instalador}}"
	local versao="versão ${PA_VERSAO:-dev}"
	local site="playahead.com.br"
	local licenca="Licença MIT. Consulte o arquivo LICENSE."

	local margem="$PA_UI_M_TITULO"
	local traco i texto

	ui_vazio

	case "$PA_TEMA_CABECALHO" in
		caixa)
			margem="$PA_UI_M_MOLDURA"

			# Ao lado do desenho: o nome por extenso, o que este
			# arquivo instala e a versão, encostados na última linha
			# do logo.
			local ao_lado=() estilo=()
			if [[ -n "$PA_TEMA_NOME" ]]; then
				ao_lado+=("$PA_TEMA_NOME")
				estilo+=("$PA_COR_DESTAQUE")
			fi
			ao_lado+=("$ferramenta" "$versao")
			estilo+=("" "$PA_COR_FRACA")

			local coluna=0 largura
			for i in "${!PA_TEMA_LOGO[@]}"; do
				largura="$(ui_largura "${PA_TEMA_LOGO[i]}")"
				[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
			done
			coluna=$((coluna + 5))

			local altura="${#PA_TEMA_LOGO[@]}"
			[[ "${#ao_lado[@]}" -gt "$altura" ]] && altura="${#ao_lado[@]}"
			local desce=$((altura - ${#ao_lado[@]}))

			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""

			local desenho lado cor espaco pintado
			for ((i = 0; i < altura; i++)); do
				desenho="${PA_TEMA_LOGO[i]:-}"
				lado=""
				cor=""
				if [[ "$i" -ge "$desce" ]]; then
					lado="${ao_lado[i - desce]}"
					cor="${estilo[i - desce]}"
				fi

				espaco=$((coluna - $(ui_largura "$desenho")))
				printf -v texto '%s%*s%s' "$desenho" "$espaco" '' "$lado"
				printf -v pintado '%s%s%s%*s%s%s%s' \
					"$PA_COR_MARCA" "$desenho" "$PA_COR_RESET" "$espaco" '' \
					"$cor" "$lado" "$PA_COR_RESET"
				ui_moldura_linha "$PA_TEMA_LARGURA" 1 "$texto" "$pintado"
			done

			ui_moldura_linha "$PA_TEMA_LARGURA" 1 "" ""
			ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
			ui_vazio
			ui_linha "${margem}${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		barra)
			margem="${PA_UI_M_MOLDURA}  "
			local barra="${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_BARRA}${PA_COR_RESET}"

			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${barra} ${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_linha "$barra"
			ui_linha "${barra} ${PA_COR_DESTAQUE}${ferramenta}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${versao}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${site}${PA_COR_RESET}"
			ui_linha "${barra} ${PA_COR_FRACA}${licenca}${PA_COR_RESET}"
			;;

		*)
			traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_TEMA_LARGURA")"
			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_vazio
			for i in "${!PA_TEMA_LOGO[@]}"; do
				ui_linha "${margem}${PA_COR_MARCA}${PA_TEMA_LOGO[i]}${PA_COR_RESET}"
			done
			ui_vazio

			# O que este arquivo instala à esquerda, a versão à
			# direita. A versão termina antes do fim da linha o mesmo
			# tanto que o texto começa depois do começo dela.
			local sobra
			sobra=$((PA_TEMA_LARGURA - 2 * (PA_TEMA_MARGEM_TITULO - PA_TEMA_MARGEM_MOLDURA)))
			sobra=$((sobra - $(ui_largura "$ferramenta") - $(ui_largura "$versao")))
			[[ "$sobra" -lt 2 ]] && sobra=2
			printf -v texto '%s%s%s%*s%s%s%s' \
				"$PA_COR_DESTAQUE" "$ferramenta" "$PA_COR_RESET" "$sobra" '' \
				"$PA_COR_FRACA" "$versao" "$PA_COR_RESET"
			ui_linha "${margem}${texto}"

			ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
			ui_linha "${margem}${PA_COR_FRACA}${site}   ${licenca}${PA_COR_RESET}"
			;;
	esac

	ui_vazio
	ui_aviso_legal "$margem"
	ui_vazio

	sleep 3
}

# ------------------------------------------------------------
# Perguntas
#
# Todas devolvem o valor por nameref, não pelo stdout. Assim a
# função roda no mesmo shell e ui_fatal consegue encerrar o
# script de verdade quando falta dado no modo --yes.
# ------------------------------------------------------------

# ui_descartar_entrada
#
# Joga fora o que estiver esperando no stdin.
#
# Existe por causa de colagem. No teste de 2026-09-30 a pessoa
# colou texto numa pergunta, a quebra de linha do começo da
# colagem foi lida como resposta vazia, e a sobra ficou na fila
# do terminal esperando a próxima leitura. Resultado: a resposta
# seguinte nasceu grudada na sobra, e o e-mail do admin foi
# gravado como o domínio mais o e-mail, numa string só.
#
# Descartar antes de cada pergunta é a única defesa que funciona
# aqui, porque quem digita não vê o que ficou na fila. O custo é
# que colar as várias respostas de uma vez deixa de funcionar, e
# esse custo é desejado: era exatamente o que produzia a resposta
# errada em silencio.
#
# Precisa passar o terminal para modo não canônico, e isso não é
# preciosismo: foi medido. Em modo canônico, que é o normal, a
# linha só fica disponível para leitura depois do Enter. Uma
# sobra de colagem sem Enter no fim fica parada no buffer do
# terminal, onde `read -t 0` não a vê, e o descarte não descarta
# nada. Testado num pty: com `read -t 0` sozinho, a sobra
# "testemautic.colado.com" continuou grudando na resposta
# seguinte, exatamente como no teste de 2026-09-30.
#
# Com -icanon cada caractere fica disponível na hora, e a sobra
# parcial aparece para o descarte.
#
# O echo fica ligado de propósito. Se o script morrer entre o
# stty de ida e o de volta, um terminal sem icanon ainda mostra o
# que a pessoa digita; sem echo ela digitaria no escuro. O
# ui_init também registra um trap de EXIT que devolve o modo
# original, para o caso de a morte acontecer aqui dentro.
#
# O contador existe para o laço nunca ser infinito.
ui_descartar_entrada() {
	ui_interativo || return 0

	local modo
	modo="$(stty -g 2>/dev/null)" || return 0

	stty -icanon min 0 time 0 2>/dev/null || {
		stty "$modo" 2>/dev/null
		return 0
	}

	local voltas=0

	# Sem nome de variável: o que for lido cai em REPLY e morre
	# ali. Nomear uma variável só para descartar renderia um
	# aviso de valor não usado, com razão. (E comentario não pode
	# começar com a palavra shellcheck: vira diretiva e quebra o
	# build.)
	while [[ "$voltas" -lt 200 ]] && read -r -t 0 2>/dev/null; do
		read -r -n 4096 -t 0.2 2>/dev/null
		voltas=$((voltas + 1))
	done

	stty "$modo" 2>/dev/null
	return 0
}

# ui_limpar_resposta <var>
#
# Tira da resposta o que não é conteúdo: retorno de carro, que
# vem em toda colagem feita a partir do Windows, tabulação, e
# espaço nas duas pontas.
#
# Um domínio colado com retorno de carro no fim carrega o
# caractere invisível junto. Ele passa pelo validador, porque nem
# todo locale o considera espaço, e chega ao label do Traefik. O
# roteador sobe com um Host que nunca casa, e o domínio devolve
# 404 sem nada no log.
ui_limpar_resposta() {
	local -n _bruta="$1"

	# Retorno de carro, tabulação e quebra de linha, e junto com eles
	# todo caractere de controle. Um ESC colado numa resposta iria
	# para a tela de confirmação e para o quadro final, e ali vira
	# comando para o terminal: limpar a tela, trocar o título da
	# janela.
	_bruta="${_bruta//[[:cntrl:]]/}"

	# Espaço das duas pontas, sem sed e sem subshell.
	_bruta="${_bruta#"${_bruta%%[![:space:]]*}"}"
	_bruta="${_bruta%"${_bruta##*[![:space:]]}"}"
}

# ui_perguntar <var_destino> <texto> [padrao] [funcao_validadora]
#
# A validadora recebe a resposta e devolve 0 quando aceita. Ela
# mesma explica o problema na tela; aqui só repetimos a pergunta.
#
# Sem interação: adota o padrão. Não havendo padrão, é dado que
# falta, e o script para: o comportamento prometido para --yes.
ui_perguntar() {
	local -n _destino="$1"
	local texto="$2"
	local padrao="${3:-}"
	local validadora="${4:-}"

	local rotulo="$texto"
	[[ -n "$padrao" ]] && rotulo+=" ${PA_COR_FRACA}[${padrao}]${PA_COR_RESET}"

	if ! ui_interativo; then
		if [[ -z "$padrao" ]]; then
			ui_fatal \
				"Falta um dado obrigatório: ${texto}" \
				"O modo não interativo não pergunta nada." \
				"Informe o valor por flag e rode de novo."
		fi
		_destino="$padrao"
		return 0
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s: ' "$PA_UI_M_ITEM" "$rotulo"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		[[ -z "$resposta" ]] && resposta="$padrao"

		if [[ -z "$resposta" ]]; then
			ui_aviso "Este campo é obrigatório."
			continue
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino="$resposta"
		return 0
	done
}

# ui_perguntar_opcional <var_destino> <texto> [funcao_validadora]
#
# Como ui_perguntar, mas Enter também é resposta: devolve 1 e
# deixa a variável vazia. Serve para dado que o script sabe
# dispensar, como o subdomínio do Portainer.
#
# Não trata o modo automático, de propósito. Lá o vazio não seria
# escolha de ninguém, e deixar esta função decidir espalharia a
# regra do --yes por dentro do ui.sh. Quem chama confere
# ui_interativo antes e diz, com o nome da flag na tela, o que
# falta.
ui_perguntar_opcional() {
	local -n _destino_opcional="$1"
	local texto="$2"
	local validadora="${3:-}"

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[Enter pula]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		if [[ -z "$resposta" ]]; then
			_destino_opcional=""
			return 1
		fi

		if [[ -n "$validadora" ]] && ! "$validadora" "$resposta"; then
			continue
		fi

		_destino_opcional="$resposta"
		return 0
	done
}

# ui_confirmar <texto> [padrao_sim]
#
# Devolve 0 para sim. Sem interação, adota o padrão em silêncio:
# no modo --yes ninguém está lendo a tela.
ui_confirmar() {
	local texto="$1"
	local padrao_sim="${2:-0}"

	local dica="s/N"
	[[ "$padrao_sim" == "1" ]] && dica="S/n"

	if ! ui_interativo; then
		[[ "$padrao_sim" == "1" ]]
		return $?
	fi

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%s%s %s[%s]%s: ' \
			"$PA_UI_M_ITEM" "$texto" "$PA_COR_FRACA" "$dica" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta

		case "${resposta,,}" in
			s | sim | y | yes) return 0 ;;
			n | nao | não | no) return 1 ;;
			"") [[ "$padrao_sim" == "1" ]] && return 0 || return 1 ;;
			*) ui_aviso "Responda s ou n." ;;
		esac
	done
}

# ui_escolher <var_destino> <texto> <opcao...>
#
# Menu numerado. Usado quando a máquina tem mais de um Traefik
# ou mais de uma rede candidata: casos em que chutar dá 404
# silencioso, então perguntar é obrigatório.
ui_escolher() {
	local -n _escolhido="$1"
	local texto="$2"
	shift 2
	local opcoes=("$@")

	if [[ "${#opcoes[@]}" -eq 0 ]]; then
		ui_fatal "ui_escolher chamada sem opções (erro interno do instalador)."
	fi

	if [[ "${#opcoes[@]}" -eq 1 ]]; then
		_escolhido="${opcoes[0]}"
		return 0
	fi

	if ! ui_interativo; then
		ui_fatal \
			"Mais de uma opção possível para: ${texto}" \
			"Encontradas: ${opcoes[*]}" \
			"O modo não interativo não escolhe sozinho." \
			"Informe o valor por flag e rode de novo."
	fi

	ui_vazio
	ui_info "$texto"

	local i
	for i in "${!opcoes[@]}"; do
		ui_linha "${PA_UI_M_DETALHE}${PA_COR_MARCA}$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "$((i + 1))")${PA_COR_RESET}  ${opcoes[i]}"
	done

	local resposta
	while true; do
		ui_descartar_entrada
		printf '%sNúmero da opção %s[1]%s: ' \
			"$PA_UI_M_ITEM" "$PA_COR_FRACA" "$PA_COR_RESET"
		IFS= read -r resposta || resposta=""
		ui_limpar_resposta resposta
		[[ -z "$resposta" ]] && resposta=1

		if [[ "$resposta" =~ ^[0-9]+$ ]] &&
			[[ "$resposta" -ge 1 ]] &&
			[[ "$resposta" -le "${#opcoes[@]}" ]]; then
			_escolhido="${opcoes[resposta - 1]}"
			return 0
		fi

		ui_aviso "Escolha um número entre 1 e ${#opcoes[@]}."
	done
}

# ------------------------------------------------------------
# Lista
# ------------------------------------------------------------

# ui_comando <texto...>
#
# Um comando para a pessoa copiar. Recuado, e na cor normal do
# texto: o apagado do ui_detalhe é para o que se lê, não para o que
# se digita.
ui_comando() {
	ui_linha "${PA_UI_M_DETALHE}  $*"
}

# ui_lista <titulo> [<numero> <nome> <estado> <descricao>]...
#
# A lista numerada do menu. Cada item são quatro textos: o número, o
# nome, o estado (por exemplo "instalado", ou vazio) e a descrição.
# O nome sai em negrito e a descrição apagada, em colunas alinhadas
# pelo texto mais comprido de cada uma. A coluna do estado só existe
# quando algum item tem estado.
#
# O item de número 0 é a saída, e vai sem negrito.
ui_lista() {
	local titulo="$1"
	shift

	local numeros=() nomes=() estados=() descricoes=()
	while [[ "$#" -ge 4 ]]; do
		numeros+=("$1")
		nomes+=("$2")
		estados+=("$3")
		descricoes+=("$4")
		shift 4
	done

	if [[ "$#" -ne 0 ]]; then
		ui_fatal "ui_lista recebeu $# argumento(s) sobrando (erro interno)."
	fi

	local i largura coluna_numero=0 coluna_nome=0 coluna_estado=0
	local rotulos=()
	for i in "${!nomes[@]}"; do
		rotulos+=("$(ui_numeros "$PA_TEMA_LISTA_NUMERO" "${numeros[i]}")")

		largura="$(ui_largura "${rotulos[i]}")"
		[[ "$largura" -gt "$coluna_numero" ]] && coluna_numero="$largura"

		largura="$(ui_largura "${nomes[i]}")"
		[[ "$largura" -gt "$coluna_nome" ]] && coluna_nome="$largura"

		largura="$(ui_largura "${estados[i]}")"
		[[ "$largura" -gt "$coluna_estado" ]] && coluna_estado="$largura"
	done

	ui_secao "$titulo"
	if [[ "$PA_TEMA_SECAO_LINHA" -ne 1 ]]; then
		ui_vazio
	fi

	local linha negrito espaco
	for i in "${!nomes[@]}"; do
		negrito="$PA_COR_DESTAQUE"
		[[ "${numeros[i]}" == "0" ]] && negrito=""

		espaco=$((coluna_numero - $(ui_largura "${rotulos[i]}") + 2))
		printf -v linha '%s%s%s%s%*s%s%s%s' \
			"$PA_UI_M_ITEM" "$PA_COR_MARCA" "${rotulos[i]}" "$PA_COR_RESET" \
			"$espaco" '' "$negrito" "${nomes[i]}" "$PA_COR_RESET"

		if [[ -n "${estados[i]}${descricoes[i]}" ]]; then
			espaco=$((coluna_nome - $(ui_largura "${nomes[i]}") + 3))
			printf -v linha '%s%*s' "$linha" "$espaco" ''

			if [[ "$coluna_estado" -gt 0 ]]; then
				espaco=$((coluna_estado - $(ui_largura "${estados[i]}") + 3))
				printf -v linha '%s%s%*s' "$linha" "${estados[i]}" "$espaco" ''
			fi

			linha+="${PA_COR_FRACA}${descricoes[i]}${PA_COR_RESET}"
		fi

		ui_linha "$linha"
	done

	if [[ "$PA_TEMA_LISTA_FECHA" -eq 1 ]]; then
		ui_separador
	else
		ui_vazio
	fi
}

# ------------------------------------------------------------
# Esperas
# ------------------------------------------------------------

# ui_aguardar_ate <descricao> <timeout_seg> <comando...>
#
# Repete o comando até ele passar ou o tempo acabar. Devolve 0
# quando passou.
#
# É a alternativa ao `sleep 120` que o CLAUDE.md proíbe: o
# script espera a condição real, diz na tela o que está
# esperando e desiste num prazo conhecido em vez de travar.
ui_aguardar_ate() {
	local descricao="$1"
	local timeout="$2"
	shift 2

	local intervalo=3
	local decorrido=0

	# Os pontinhos só existem para quem está olhando a tela. Sem
	# terminal eles viram lixo no log, então a linha de progresso é
	# suprimida e fica só o resultado.
	#
	# Num terminal com cor, a linha dos pontinhos é apagada quando a
	# espera acaba, e o resultado ocupa o lugar dela: uma linha por
	# espera, e não duas dizendo a mesma coisa. Sem cor (NO_COLOR) o
	# script não manda código de controle nenhum, e o resultado vai
	# na linha de baixo.
	local animar=0
	local fim_da_linha=$'\n'
	if [[ "$PA_INTERATIVO" == "1" ]]; then
		animar=1
		[[ -n "$PA_COR_RESET" ]] && fim_da_linha=$'\r\033[K'
		printf '%s%s ' "$PA_UI_M_ITEM" "$descricao"
	fi

	while true; do
		if "$@" >/dev/null 2>&1; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_ok "${descricao}: pronto em ${decorrido}s"
			return 0
		fi

		if [[ "$decorrido" -ge "$timeout" ]]; then
			[[ "$animar" == "1" ]] && printf '%s' "$fim_da_linha"
			ui_erro "${descricao}: nada respondeu em ${timeout}s"
			return 1
		fi

		[[ "$animar" == "1" ]] && printf '.'
		sleep "$intervalo"
		decorrido=$((decorrido + intervalo))
	done
}

# ------------------------------------------------------------
# Quadro
# ------------------------------------------------------------

# ui_moldura_linha <largura interna> <fechada> <texto sem cor> <texto para a tela>
#
# Uma linha de dentro da moldura. O texto vem duas vezes: sem cor,
# para a conta do espaço que falta até a borda da direita, e como
# vai para a tela. Com a moldura aberta (fechada=0) não há borda dos
# lados nem preenchimento.
ui_moldura_linha() {
	local interna="$1" fechada="$2" simples="$3" colorido="$4"

	if [[ "$fechada" -ne 1 ]]; then
		if [[ -n "$simples" ]]; then
			ui_linha "${PA_UI_M_ITEM}${colorido}"
		else
			ui_vazio
		fi
		return 0
	fi

	local sobra=$((interna - 3 - $(ui_largura "$simples")))
	[[ "$sobra" -lt 0 ]] && sobra=0

	local linha
	printf -v linha '%s%s%s%s   %s%*s%s%s%s' \
		"$PA_UI_M_MOLDURA" "$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET" \
		"$colorido" "$sobra" '' \
		"$PA_COR_MARCA" "$PA_TEMA_LADO" "$PA_COR_RESET"
	ui_linha "$linha"
}

# ui_colunas
#
# Largura do terminal. Sem terminal, 80.
ui_colunas() {
	local colunas=""
	colunas="$(stty size 2>/dev/null | awk '{print $2}')" || true
	[[ "$colunas" =~ ^[0-9]+$ && "$colunas" -ge 40 ]] || colunas=80
	printf '%s\n' "$colunas"
}

# ui_quadro <titulo> [<linha>]...
#
# O que a pessoa precisa levar da tela: o endereço, o usuário, a
# senha. É o único destaque além do cabeçalho.
#
# Cada linha é um texto, ou "rótulo<TAB>valor", que sai em duas
# colunas com o valor em negrito. Linha vazia vira respiro.
#
# O tema escolhe, em PA_TEMA_QUADRO, entre "linhas" (uma linha em
# cima e outra embaixo) e "caixa" (moldura fechada).
#
# Nada é cortado. Na caixa, se uma linha não cabe, o quadro alarga;
# se o quadro alargado não cabe no terminal, as bordas dos lados
# somem e ficam só a de cima e a de baixo: uma senha partida no meio
# pela moldura seria pior que moldura nenhuma.
ui_quadro() {
	local titulo="${1//[[:cntrl:]]/}"
	shift

	# O que chega aqui pode ter vindo de fora: um e-mail lido do banco
	# numa retomada, um nome detectado no Traefik de outra pessoa.
	# Nenhum caractere de controle vai para a tela. A tabulação que
	# separa o rótulo do valor é guardada antes.
	local linhas=() linha rotulo valor largura
	for linha in "$@"; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			linhas+=("${rotulo//[[:cntrl:]]/}"$'\t'"${valor//[[:cntrl:]]/}")
		else
			linhas+=("${linha//[[:cntrl:]]/}")
		fi
	done

	local coluna=0
	local maior
	maior="$(ui_largura "$titulo")"

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		[[ "$linha" == *$'\t'* ]] || continue
		largura="$(ui_largura "${linha%%$'\t'*}")"
		[[ "$largura" -gt "$coluna" ]] && coluna="$largura"
	done

	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			largura=$((coluna + 3 + $(ui_largura "${linha#*$'\t'}")))
		else
			largura="$(ui_largura "$linha")"
		fi
		[[ "$largura" -gt "$maior" ]] && maior="$largura"
	done

	local interna="$PA_TEMA_LARGURA"
	[[ $((maior + 6)) -gt "$interna" ]] && interna=$((maior + 6))

	local fechado=1
	[[ "$PA_TEMA_QUADRO" == "caixa" ]] || fechado=0
	[[ $((interna + PA_TEMA_MARGEM_MOLDURA + 2)) -gt "$(ui_colunas)" ]] && fechado=0

	local traco
	if [[ "$fechado" -eq 1 ]]; then
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$interna")"
	else
		traco="$(ui_repetir "$PA_TEMA_TRACO" "$PA_UI_LARGURA_LINHA")"
	fi

	ui_vazio
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[0]}${traco}${PA_TEMA_CANTOS[1]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi

	ui_moldura_linha "$interna" "$fechado" "" ""
	ui_moldura_linha "$interna" "$fechado" "$titulo" "${PA_COR_DESTAQUE}${titulo}${PA_COR_RESET}"
	ui_moldura_linha "$interna" "$fechado" "" ""

	local simples pintado
	for linha in ${linhas[@]+"${linhas[@]}"}; do
		if [[ "$linha" == *$'\t'* ]]; then
			rotulo="${linha%%$'\t'*}"
			valor="${linha#*$'\t'}"
			largura=$((coluna - $(ui_largura "$rotulo") + 3))
			printf -v simples '%s%*s%s' "$rotulo" "$largura" '' "$valor"
			printf -v pintado '%s%*s%s%s%s' \
				"$rotulo" "$largura" '' "$PA_COR_DESTAQUE" "$valor" "$PA_COR_RESET"
			ui_moldura_linha "$interna" "$fechado" "$simples" "$pintado"
		else
			ui_moldura_linha "$interna" "$fechado" "$linha" "$linha"
		fi
	done

	ui_moldura_linha "$interna" "$fechado" "" ""
	if [[ "$fechado" -eq 1 ]]; then
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${PA_TEMA_CANTOS[2]}${traco}${PA_TEMA_CANTOS[3]}${PA_COR_RESET}"
	else
		ui_linha "${PA_UI_M_MOLDURA}${PA_COR_MARCA}${traco}${PA_COR_RESET}"
	fi
	ui_vazio
}

# ------------------------------------------------------------
# Segredos
# ------------------------------------------------------------

# ui_mascarar <segredo>
#
# Ecoa o valor com o miolo trocado por asteriscos. Serve para
# confirmar na tela que a senha certa foi usada sem imprimir a
# senha, e para o dia em que o log de execução existir.
ui_mascarar() {
	local segredo="$1"
	local tamanho="${#segredo}"

	if [[ "$tamanho" -le 8 ]]; then
		printf '%s\n' "********"
		return 0
	fi

	printf '%s********%s\n' "${segredo:0:3}" "${segredo: -2}"
}

# ============================================================
# lib/checks.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/checks.sh
# Pré-checagens e validadores.
#
# Depende de lib/ui.sh.
#
# Regra do módulo: falhar cedo, com mensagem clara em português
# e dizendo como resolver. Cada falha silenciosa aqui vira
# comentário de "não funcionou" no vídeo.
#
# Este arquivo só lê e decide. Nada aqui altera a máquina.
#
# É compartilhado pelos dois instaladores, então guarda apenas o
# que os dois usam: interpretador, privilégio, arquitetura,
# sistema operacional, memória, disco, DNS e os validadores. A
# descoberta de portas em escuta mora em lib/portas.sh, porque só
# o instalador de base precisa dela.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Ubuntu suportado no lançamento. Debian 12 entra depois de
# testado: cada SO a mais é uma matriz de teste a mais.
PA_SO_SUPORTADOS=("22.04" "24.04")

# Piso de RAM em MB.
#
# Não são 2048. Uma VPS vendida como "2 GB" reporta entre 1950 e
# 2000 MB depois do que o kernel reserva, e comparar com 2048
# reprovaria justamente as máquinas que o README promete
# suportar.
PA_RAM_MINIMA_MB=1900

# Limiar do swap em MB.
#
# Abaixo disto, e sem swap ativo, o instalador cria um swapfile de
# 2 GB.
#
# Não são 4096, pelo mesmo motivo de PA_RAM_MINIMA_MB não ser 2048:
# uma VPS vendida como "4 GB" reporta 3915 MB depois do que o kernel
# reserva, medido na máquina de teste. Comparar com 4096 daria swap
# a toda máquina de 4 GB, que não precisa.
PA_RAM_SWAP_MB=3800

# Piso de disco livre em MB. Provisório: as imagens do Mautic e
# do MariaDB somam perto de 2 GB, e o resto é folga para o banco
# crescer. O CLAUDE.md marca este número como "a medir no
# primeiro teste real".
PA_DISCO_MINIMO_MB=10240

# Faixas de CDN que fazem o domínio resolver para um IP que não
# é o da VPS sem que o DNS esteja errado.
#
# A lista fica embutida de propósito. Baixar a lista oficial a
# cada execução seria mais uma dependência de rede e mais um
# terceiro consultado, contra a promessa de que o script não
# envia nada. Fonte: https://www.cloudflare.com/ips-v4
#
# Só Cloudflare por enquanto: é o que este público usa. Fastly e
# Akamai entram se aparecerem no suporte.
PA_FAIXAS_CDN=(
	"173.245.48.0/20"
	"103.21.244.0/22"
	"103.22.200.0/22"
	"103.31.4.0/22"
	"141.101.64.0/18"
	"108.162.192.0/18"
	"190.93.240.0/20"
	"188.114.96.0/20"
	"197.234.240.0/22"
	"198.41.128.0/17"
	"162.158.0.0/15"
	"104.16.0.0/13"
	"104.24.0.0/14"
	"172.64.0.0/13"
	"131.0.72.0/22"
)

# As mesmas faixas em IPv6, para o registro AAAA de quem está atrás
# do Cloudflare com proxy. Fonte: https://www.cloudflare.com/ips-v6,
# conferida em 2026-10-27 (a de IPv4 continuava igual à de cima).
PA_FAIXAS_CDN_V6=(
	"2400:cb00::/32"
	"2606:4700::/32"
	"2803:f800::/32"
	"2405:b500::/32"
	"2405:8100::/32"
	"2a06:98c0::/29"
	"2c0f:f248::/32"
)

# Preenchidas pelas checagens, lidas pelo resto do instalador.
PA_SO_ID=""
PA_SO_VERSAO=""
PA_IP_PUBLICO=""

# Conclusão da checagem de DNS, em texto, para a tela de resumo.
# Quem lê é o orquestrador; dizer "verificado" sem dizer o que foi
# concluído não ajudaria ninguém a conferir.
PA_DNS_RESULTADO="não verificado"

# Existe para poder apontar o parser para um arquivo de exemplo
# durante os testes. Em produção nunca muda.
PA_ARQ_OS_RELEASE="/etc/os-release"

# ------------------------------------------------------------
# Interpretador
# ------------------------------------------------------------

# checks_bash
#
# O instalador usa nameref (`local -n`), que exige bash 4.3.
# Ubuntu 22.04 traz o 5.1, então isto só dispara se alguém rodar
# com `sh mautic7.sh` num sistema onde /bin/sh não é bash.
checks_bash() {
	if [[ -z "${BASH_VERSION:-}" ]]; then
		ui_fatal \
			"Este script precisa do bash." \
			"Rode com: sudo bash ${0}"
	fi

	if [[ "${BASH_VERSINFO[0]}" -lt 4 ]] ||
		{ [[ "${BASH_VERSINFO[0]}" -eq 4 ]] && [[ "${BASH_VERSINFO[1]}" -lt 3 ]]; }; then
		ui_fatal \
			"Bash ${BASH_VERSION} é antigo demais (mínimo 4.3)." \
			"Ubuntu 22.04 e 24.04 trazem o bash 5."
	fi

	ui_ok "Bash ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}"
}

# ------------------------------------------------------------
# Privilégio
# ------------------------------------------------------------

# checks_root
#
# O script exige root e **não se re-executa sozinho com sudo**.
# Num script que acabou de pedir para a pessoa ler antes de
# rodar, escalar privilégio por conta própria passa a impressão
# errada. Detecta, explica e manda rodar de novo.
checks_root() {
	if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
		ui_fatal \
			"Este script precisa de privilégio de administrador." \
			"Rode de novo assim:" \
			"" \
			"    sudo bash ${0}" \
			"" \
			"Ele não chama sudo sozinho de propósito: um script que" \
			"pede para ser lido antes de rodar não deveria escalar" \
			"privilégio por conta própria."
	fi

	ui_ok "Executando como root"
}

# ------------------------------------------------------------
# Arquitetura
# ------------------------------------------------------------

# ARM de 64 bits entrou na 0.1.1, para a VPS Ampere grátis da Oracle
# Cloud. Conferido no Docker Hub em 2026-12-10: as quatro imagens
# fixadas (Traefik, Portainer, MariaDB e Mautic) publicam arm64, e o
# repositório do Docker para Ubuntu também. Nada mais no instalador
# depende da arquitetura: o repositório do apt sai do
# `dpkg --print-architecture`, e o Docker escolhe a imagem certa.
#
# O aviso fica até uma instalação ARM passar de ponta a ponta. ARM de
# 32 bits continua de fora: o MariaDB e o Mautic não publicam imagem
# para ele.
checks_arquitetura() {
	local arq
	arq="$(uname -m)"

	case "$arq" in
		x86_64)
			ui_ok "Arquitetura x86_64"
			;;
		aarch64 | arm64)
			ui_ok "Arquitetura ${arq} (ARM de 64 bits)"
			ui_aviso "O suporte a ARM é novo e ainda não passou pelo teste completo."
			ui_detalhe "Se algo travar, anote a etapa e a mensagem da tela e avise"
			ui_detalhe "a Play Ahead: é assim que ele fica testado."
			;;
		*)
			ui_fatal \
				"Arquitetura ${arq} não é suportada." \
				"O instalador roda em x86_64 (amd64) e em ARM de 64 bits" \
				"(aarch64). As imagens do Mautic e do MariaDB não existem" \
				"para outras arquiteturas."
			;;
	esac
}

# ------------------------------------------------------------
# Oracle Cloud
# ------------------------------------------------------------

# checks_oracle
#
# Verdadeiro numa VPS da Oracle Cloud. É o mesmo sinal que o
# cloud-init usa para reconhecer a Oracle: a etiqueta do chassi,
# lida em /sys sem precisar de pacote nenhum. Como segunda prova,
# a cadeia InstanceServices, que só o firewall que vem nas imagens
# Ubuntu da Oracle tem.
#
# A Oracle importa por dois motivos, os dois sobre as portas 80 e
# 443: a lista de segurança da rede, no painel, vem fechada, e a
# imagem Ubuntu dela traz um firewall que recusa tudo que não é SSH.
checks_oracle() {
	local etiqueta=""
	etiqueta="$(cat /sys/class/dmi/id/chassis_asset_tag 2>/dev/null)" || true
	[[ "$etiqueta" == "OracleCloud.com" ]] && return 0

	grep -qs -- 'InstanceServices' /etc/iptables/rules.v4
}

# ------------------------------------------------------------
# Sistema operacional
# ------------------------------------------------------------

# checks_versao_para_numero <versao>
#
# "24.04" vira 2404, para comparar com aritmética. O 10# evita
# que "08" seja lido como octal e derrube o script.
checks_versao_para_numero() {
	local versao="$1"
	local ano="${versao%%.*}"
	local mes="${versao##*.}"

	printf '%d\n' "$((10#${ano} * 100 + 10#${mes}))"
}

# checks_e_lts <versao>
#
# LTS do Ubuntu sai em ano par, sempre em abril.
checks_e_lts() {
	local versao="$1"
	local ano="${versao%%.*}"
	local mes="${versao##*.}"

	[[ "$mes" == "04" ]] && [[ $((10#${ano} % 2)) -eq 0 ]]
}

# checks_os_release <chave>
#
# Lê uma chave do /etc/os-release sem dar source no arquivo.
#
# O arquivo foi feito para ser carregado com `.`, mas aqui não
# vale a pena: depois do build.sh todas as libs dividem o mesmo
# escopo global, e ID, VERSION_ID e PRETTY_NAME são nomes
# genéricos demais para soltar nele.
checks_os_release() {
	local chave="$1"
	local valor

	valor="$(awk -F= -v k="$chave" \
		'$1 == k {sub(/^[^=]*=/, ""); gsub(/^"|"$/, ""); print; exit}' \
		"$PA_ARQ_OS_RELEASE" 2>/dev/null)"

	printf '%s\n' "$valor"
}

# checks_sistema_operacional
#
# Ubuntu 22.04 e 24.04 passam direto. LTS mais nova que a lista
# avisa e pergunta, em vez de barrar: bloquear por padrão
# significa que o script morre sozinho no dia em que o 26.04
# sair. Qualquer outra coisa para.
checks_sistema_operacional() {
	if [[ ! -r "$PA_ARQ_OS_RELEASE" ]]; then
		ui_fatal \
			"Não consegui identificar o sistema operacional." \
			"O arquivo ${PA_ARQ_OS_RELEASE} não existe ou não pode ser lido." \
			"O instalador suporta Ubuntu 22.04 e 24.04."
	fi

	PA_SO_ID="$(checks_os_release ID)"
	PA_SO_VERSAO="$(checks_os_release VERSION_ID)"

	local nome
	nome="$(checks_os_release PRETTY_NAME)"
	[[ -z "$nome" ]] && nome="desconhecido"

	if [[ "$PA_SO_ID" != "ubuntu" ]]; then
		ui_fatal \
			"Sistema não suportado: ${nome}" \
			"O instalador suporta Ubuntu 22.04 e 24.04." \
			"Debian 12 entra numa versão futura, depois de testado."
	fi

	local suportada
	for suportada in "${PA_SO_SUPORTADOS[@]}"; do
		if [[ "$PA_SO_VERSAO" == "$suportada" ]]; then
			ui_ok "${nome}"
			return 0
		fi
	done

	local atual maior_suportada
	atual="$(checks_versao_para_numero "$PA_SO_VERSAO")"
	maior_suportada="$(checks_versao_para_numero "${PA_SO_SUPORTADOS[-1]}")"

	if [[ "$atual" -gt "$maior_suportada" ]] && checks_e_lts "$PA_SO_VERSAO"; then
		ui_aviso "${nome} é mais nova que as versões testadas."
		ui_detalhe "Testadas: Ubuntu ${PA_SO_SUPORTADOS[*]}."
		ui_detalhe "Deve funcionar, mas ninguém verificou ainda."

		if ! ui_confirmar "Continuar mesmo assim?" 1; then
			ui_fatal "Instalação cancelada."
		fi

		ui_ok "${nome} (não testada, seguindo a pedido)"
		return 0
	fi

	if [[ "$atual" -gt "$maior_suportada" ]]; then
		ui_fatal \
			"Sistema não suportado: ${nome}" \
			"Esta é uma versão intermediária do Ubuntu, com suporte curto." \
			"Use uma LTS: 22.04 ou 24.04."
	fi

	ui_fatal \
		"Sistema não suportado: ${nome}" \
		"Versão antiga demais. O instalador exige Ubuntu 22.04 ou 24.04."
}

# ------------------------------------------------------------
# Memória e disco
# ------------------------------------------------------------

checks_memoria() {
	local kb mb
	kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
	mb=$((kb / 1024))

	if [[ "$mb" -lt "$PA_RAM_MINIMA_MB" ]]; then
		ui_fatal \
			"RAM insuficiente: ${mb} MB." \
			"O mínimo é 2 GB, e 4 GB é o recomendado." \
			"Com menos que isso o Mautic é encerrado pelo sistema no" \
			"meio da instalação, sem mensagem de erro clara."
	fi

	ui_ok "RAM: ${mb} MB"

	if [[ "$mb" -lt "$PA_RAM_SWAP_MB" ]]; then
		ui_detalhe "Abaixo dos 4 GB recomendados; o swap será conferido adiante."
	fi
}

# checks_disco [caminho]
#
# Mede o sistema de arquivos que vai receber /var/lib/docker.
# Como o diretório pode não existir ainda, a medição é feita em
# /var, que existe sempre.
checks_disco() {
	local caminho="${1:-/var}"

	local mb
	mb="$(df -Pm "$caminho" | awk 'NR==2 {print $4}')"

	if [[ "$mb" -lt "$PA_DISCO_MINIMO_MB" ]]; then
		ui_fatal \
			"Espaço em disco insuficiente: ${mb} MB livres em ${caminho}." \
			"O mínimo é $((PA_DISCO_MINIMO_MB / 1024)) GB." \
			"As imagens do Mautic e do MariaDB somam perto de 2 GB, e o" \
			"resto é folga para o banco crescer."
	fi

	ui_ok "Disco livre em ${caminho}: $((mb / 1024)) GB"
}

# ------------------------------------------------------------
# Rede
# ------------------------------------------------------------

# checks_conectividade <host>
#
# Confere que dá para sair para a internet antes de gastar três
# minutos num apt que ia falhar no fim.
checks_conectividade() {
	local host="$1"

	if ! curl -fsS --max-time 15 -o /dev/null "https://${host}"; then
		ui_fatal \
			"Sem acesso a https://${host}" \
			"O instalador precisa baixar pacotes e imagens." \
			"Confira a conexão da VPS, o DNS e as regras de firewall."
	fi

	ui_ok "Conectividade com ${host}"
}

# ------------------------------------------------------------
# IP público
# ------------------------------------------------------------

# checks_ip_publico
#
# Descobre o IP local primeiro. O serviço externo é fallback
# para máquina atrás de NAT, e quando ele é usado o script diz
# na tela qual terceiro está sendo consultado: a documentação
# promete que nada é enviado, e consultar alguém carregando o IP
# da VPS merece ser anunciado.
checks_ip_publico() {
	local ip

	ip="$(ip -4 route get 1.1.1.1 2>/dev/null |
		awk '{for (i=1; i<=NF; i++) if ($i == "src") {print $(i+1); exit}}')"

	if [[ -n "$ip" ]] && ! checks_ip_privado "$ip"; then
		PA_IP_PUBLICO="$ip"
		ui_detalhe "IP público desta máquina: ${PA_IP_PUBLICO}"
		return 0
	fi

	ui_detalhe "IP local é privado; esta máquina parece estar atrás de NAT."
	ui_detalhe "Consultando https://api.ipify.org para descobrir o IP público."

	ip="$(curl -fsS --max-time 10 https://api.ipify.org 2>/dev/null || true)"

	# A resposta vem de um serviço de terceiro e vai para a tela e
	# para comparações: só serve se for um IPv4, e nada além dele.
	if [[ ! "$ip" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
		ui_aviso "Não consegui descobrir o IP público desta máquina."
		return 1
	fi

	PA_IP_PUBLICO="$ip"
	ui_detalhe "IP público desta máquina: ${PA_IP_PUBLICO}"
}

checks_ip_privado() {
	local ip="$1"

	case "$ip" in
		10.* | 127.* | 192.168.*) return 0 ;;
		172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) return 0 ;;
		169.254.*) return 0 ;;
		*) return 1 ;;
	esac
}

# checks_atras_de_nat
#
# Verdadeiro quando o IP com que esta máquina sai para a internet é
# privado, ou seja, o IP público não está em nenhuma placa de rede
# dela. É o caso da Oracle Cloud, e também o da máquina do GitHub
# que roda o teste fixo.
checks_atras_de_nat() {
	local ip
	ip="$(ip -4 route get 1.1.1.1 2>/dev/null |
		awk '{for (i=1; i<=NF; i++) if ($i == "src") {print $(i+1); exit}}')" || true

	[[ -z "$ip" ]] || checks_ip_privado "$ip"
}

# checks_alvo_local <dominio>
#
# Para onde as conferências do fim mandam o pedido ao próprio
# domínio: o próprio domínio, ou 127.0.0.1 quando a máquina está
# atrás de NAT.
#
# Numa VPS com o IP público na placa de rede, como as da
# DigitalOcean, o pedido ao próprio domínio já não sai da máquina
# (`ip route get` dá `local`). Atrás de NAT ele sairia pela internet
# e teria de voltar pela mesma VPS, e não foi confirmado que a Oracle
# faz essa volta. Sem ela, toda instalação na Oracle terminaria com
# um falso "o domínio não abre". Mandar para 127.0.0.1 mantém a
# conferência igual à da DigitalOcean: o Traefik roteia pelo nome do
# domínio, e o certificado é conferido contra ele.
checks_alvo_local() {
	if checks_atras_de_nat; then
		printf '127.0.0.1\n'
	else
		printf '%s\n' "$1"
	fi
}

# checks_curl_daqui <dominio> [argumentos do curl...]
#
# curl ao próprio domínio, com o pedido indo para checks_alvo_local.
# O --resolve troca só o endereço: o nome que vai no pedido e no
# certificado continua sendo o domínio.
checks_curl_daqui() {
	local dominio="$1"
	shift

	local alvo
	alvo="$(checks_alvo_local "$dominio")"

	local -a resolver=()
	if [[ "$alvo" != "$dominio" ]]; then
		resolver=(--resolve "${dominio}:443:${alvo}" --resolve "${dominio}:80:${alvo}")
	fi

	curl "${resolver[@]}" "$@"
}

# ------------------------------------------------------------
# CIDR
# ------------------------------------------------------------

# checks_ip_para_inteiro <ipv4>
#
# O 10# em cada octeto evita que "08" vire octal inválido.
checks_ip_para_inteiro() {
	local ip="$1"
	local a b c d

	IFS=. read -r a b c d <<<"$ip"

	printf '%u\n' "$(((10#${a} << 24) + (10#${b} << 16) + (10#${c} << 8) + 10#${d}))"
}

# checks_ip_em_faixa <ipv4> <cidr>
checks_ip_em_faixa() {
	local ip="$1"
	local cidr="$2"

	local rede="${cidr%/*}"
	local bits="${cidr#*/}"

	local ip_int rede_int mascara
	ip_int="$(checks_ip_para_inteiro "$ip")"
	rede_int="$(checks_ip_para_inteiro "$rede")"
	mascara=$((0xFFFFFFFF << (32 - bits) & 0xFFFFFFFF))

	[[ $((ip_int & mascara)) -eq $((rede_int & mascara)) ]]
}

# checks_ip_em_cdn <ipv4>
checks_ip_em_cdn() {
	local ip="$1"
	local faixa

	for faixa in "${PA_FAIXAS_CDN[@]}"; do
		if checks_ip_em_faixa "$ip" "$faixa"; then
			return 0
		fi
	done

	return 1
}

# ------------------------------------------------------------
# IPv6
# ------------------------------------------------------------

# checks_ipv6_expandir <ip>
#
# Ecoa o endereço na forma completa, 8 grupos de 4 dígitos em
# minúsculas: 2606:4700::1 vira 2606:4700:0000:...:0001. É o que
# permite comparar dois endereços escritos de jeitos diferentes e
# testar faixa sem depender de python ou de ipcalc, que não vêm no
# Ubuntu limpo. Devolve 1 para o que não for IPv6 puro.
checks_ipv6_expandir() {
	local ip="${1,,}"
	ip="${ip%%/*}"
	ip="${ip%%\%*}"

	local -a esquerda=() direita=()
	if [[ "$ip" == *"::"* ]]; then
		[[ -n "${ip%%::*}" ]] && IFS=: read -r -a esquerda <<<"${ip%%::*}"
		[[ -n "${ip#*::}" ]] && IFS=: read -r -a direita <<<"${ip#*::}"
	else
		IFS=: read -r -a esquerda <<<"$ip"
	fi

	local -a grupos=("${esquerda[@]}")
	local faltam=$((8 - ${#esquerda[@]} - ${#direita[@]}))
	local i
	for ((i = 0; i < faltam; i++)); do
		grupos+=(0)
	done
	grupos+=("${direita[@]}")

	[[ "${#grupos[@]}" -eq 8 ]] || return 1

	local saida="" grupo
	for grupo in "${grupos[@]}"; do
		[[ "$grupo" =~ ^[0-9a-f]{1,4}$ ]] || return 1
		saida+="$(printf '%04x' "0x${grupo}"):"
	done
	printf '%s\n' "${saida%:}"
}

# checks_ipv6_em_faixa <ip> <rede/bits>
checks_ipv6_em_faixa() {
	local ip rede
	ip="$(checks_ipv6_expandir "$1")" || return 1
	rede="$(checks_ipv6_expandir "${2%/*}")" || return 1
	local bits="${2#*/}"

	local -a a=() b=()
	IFS=: read -r -a a <<<"$ip"
	IFS=: read -r -a b <<<"$rede"

	local i mascara
	for ((i = 0; i < 8 && bits > 0; i++)); do
		if ((bits >= 16)); then
			[[ "${a[i]}" == "${b[i]}" ]] || return 1
			bits=$((bits - 16))
		else
			mascara=$(((0xffff << (16 - bits)) & 0xffff))
			(((0x${a[i]} & mascara) == (0x${b[i]} & mascara))) || return 1
			bits=0
		fi
	done
	return 0
}

checks_ipv6_em_cdn() {
	local faixa
	for faixa in "${PA_FAIXAS_CDN_V6[@]}"; do
		checks_ipv6_em_faixa "$1" "$faixa" && return 0
	done
	return 1
}

# checks_aaaa_do_dominio <dominio>
#
# Os IPv6 de verdade do domínio. O getent ahostsv6 devolve o IPv4
# disfarçado (::ffff:201.79.41.0) quando não existe AAAA, conferido
# na VPS em 2026-10-27, e isso não é registro AAAA nenhum.
checks_aaaa_do_dominio() {
	getent ahostsv6 "$1" 2>/dev/null |
		awk '{print tolower($1)}' | grep -v '^::ffff:' | sort -u || true
}

# checks_ipv6_desta_vps
checks_ipv6_desta_vps() {
	ip -6 addr show scope global 2>/dev/null |
		awk '/inet6/ {split($2, a, "/"); print a[1]}' || true
}

# checks_dns_aaaa <dominio> <fatal|aviso>
#
# Um AAAA que não aponta para esta VPS recebe o mesmo tratamento de
# um registro A errado, por decisão do Fabio (2026-10-22): o Let's
# Encrypt tenta o IPv6 primeiro quando ele existe, e se outro
# servidor responder ali o certificado não sai; e os visitantes com
# IPv6 chegam no servidor errado. Sem AAAA, nada a dizer. AAAA de CDN
# segue a regra do IPv4: avisa e passa.
#
# No modo fatal (domínio do Mautic) para a instalação; no modo aviso
# (Portainer) avisa e segue, como já acontece com o IPv4 dele.
checks_dns_aaaa() {
	local dominio="$1"
	local modo="$2"

	local -a aaaa=() locais=()
	mapfile -t aaaa < <(checks_aaaa_do_dominio "$dominio")
	[[ "${#aaaa[@]}" -gt 0 ]] || return 0

	mapfile -t locais < <(checks_ipv6_desta_vps)

	local -a errados=()
	local ip local_ achou cdn=0
	for ip in "${aaaa[@]}"; do
		if checks_ipv6_em_cdn "$ip"; then
			cdn=1
			continue
		fi
		achou=0
		for local_ in "${locais[@]}"; do
			[[ "$(checks_ipv6_expandir "$ip")" == "$(checks_ipv6_expandir "$local_")" ]] &&
				achou=1
		done
		[[ "$achou" -eq 1 ]] || errados+=("$ip")
	done

	if [[ "${#errados[@]}" -eq 0 ]]; then
		if [[ "$cdn" -eq 1 ]]; then
			ui_aviso "O IPv6 (AAAA) de ${dominio} também é do Cloudflare; seguindo."
		else
			ui_ok "O IPv6 (AAAA) de ${dominio} também aponta para esta VPS"
		fi
		return 0
	fi

	local desta="${locais[*]}"
	[[ -n "$desta" ]] || desta="nenhum (esta VPS não tem IPv6)"

	if [[ "$modo" == "fatal" ]]; then
		ui_fatal \
			"O domínio ${dominio} tem um registro AAAA (IPv6) que não é desta VPS." \
			"" \
			"    AAAA resolve para:  ${errados[*]}" \
			"    IPv6 desta VPS:     ${desta}" \
			"" \
			"O Let's Encrypt tenta o IPv6 primeiro quando ele existe: se outro" \
			"servidor responder ali, o certificado não é emitido, mesmo com o" \
			"registro A certo. E quem visita pelo IPv6 cai no outro servidor." \
			"" \
			"Apague o registro AAAA no seu provedor de DNS (ou aponte para o" \
			"IPv6 desta VPS) e espere a propagação. Se tiver certeza de que" \
			"está certo, rode de novo com --skip-dns-check."
	fi

	ui_aviso "${dominio} tem um registro AAAA (IPv6) que não é desta VPS."
	ui_detalhe "AAAA resolve para: ${errados[*]}"
	ui_detalhe "IPv6 desta VPS:    ${desta}"
	ui_detalhe "O Portainer vai subir, mas o certificado pode não ser emitido."
	ui_detalhe "Apague o AAAA no seu provedor de DNS, ou aponte para esta VPS."
	return 0
}

# ------------------------------------------------------------
# DNS
# ------------------------------------------------------------

# PA_DNS_RESULTADO é lida pela tela de resumo, que vive em outro
# arquivo, e uso entre arquivos não é enxergado pela análise.
# shellcheck disable=SC2034
# checks_dns <dominio>
#
# A checagem que mais economiza suporte: se o DNS aponta para
# outro lugar, o Let's Encrypt falha e a pessoa culpa o script.
#
# Usa getent, não dig: dnsutils não vem instalado no Ubuntu.
#
# O caso do Cloudflare com proxy ligado avisa em vez de barrar. O
# domínio resolve para um IP da Cloudflare, o DNS está certo, e
# abortar aqui reprovaria uma configuração correta que é comum
# neste público.
checks_dns() {
	local dominio="$1"

	local resolvidos=()
	mapfile -t resolvidos < <(getent ahostsv4 "$dominio" 2>/dev/null |
		awk '{print $1}' | sort -u)

	if [[ "${#resolvidos[@]}" -eq 0 ]]; then
		ui_fatal \
			"O domínio ${dominio} não resolve para nenhum IP." \
			"Crie um registro A apontando para ${PA_IP_PUBLICO:-o IP desta VPS}" \
			"e espere a propagação antes de rodar de novo." \
			"" \
			"Se o domínio é novo, isso costuma levar alguns minutos."
	fi

	if [[ -z "$PA_IP_PUBLICO" ]]; then
		PA_DNS_RESULTADO="não validado: IP desta VPS desconhecido"
		ui_aviso "IP público desconhecido; não dá para validar o DNS."
		ui_detalhe "Resolvido: ${resolvidos[*]}"
		checks_dns_aaaa "$dominio" fatal
		return 0
	fi

	local ip
	for ip in "${resolvidos[@]}"; do
		if [[ "$ip" == "$PA_IP_PUBLICO" ]]; then
			PA_DNS_RESULTADO="aponta para esta VPS"
			ui_ok "DNS de ${dominio} aponta para esta VPS"
			checks_dns_aaaa "$dominio" fatal
			return 0
		fi
	done

	for ip in "${resolvidos[@]}"; do
		if checks_ip_em_cdn "$ip"; then
			PA_DNS_RESULTADO="atrás de CDN, resolve para ${ip}"
			ui_aviso "${dominio} está atrás de CDN (Cloudflare)."
			ui_detalhe "Resolve para ${ip}, não para ${PA_IP_PUBLICO}."
			ui_detalhe "Isso está certo, e a instalação segue."
			ui_vazio
			ui_detalhe "Confira uma coisa no painel do Cloudflare: o modo de SSL"
			ui_detalhe "precisa estar em Full (strict). Em modo Flexible o Mautic"
			ui_detalhe "entra em laço de redirecionamento e não abre."
			ui_vazio
			checks_dns_aaaa "$dominio" fatal
			return 0
		fi
	done

	ui_fatal \
		"O domínio ${dominio} aponta para outro servidor." \
		"" \
		"    resolve para:  ${resolvidos[*]}" \
		"    esta VPS é:    ${PA_IP_PUBLICO}" \
		"" \
		"Corrija o registro A no seu provedor de DNS e espere a" \
		"propagação. Sem isso o certificado SSL não é emitido." \
		"" \
		"Se você tem certeza de que está certo, rode de novo com" \
		"--skip-dns-check."
}

# ------------------------------------------------------------
# Validadores para ui_perguntar
#
# Explicam o problema na tela e devolvem 1; ui_perguntar repete
# a pergunta.
# ------------------------------------------------------------

checks_validar_dominio() {
	local dominio="$1"

	if [[ "$dominio" =~ ^https?:// ]]; then
		ui_aviso "Informe só o domínio, sem http:// nem https://."
		return 1
	fi

	if [[ "$dominio" == *"/"* ]]; then
		ui_aviso "Informe só o domínio, sem barra nem caminho."
		return 1
	fi

	if [[ ! "$dominio" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+$ ]]; then
		ui_aviso "\"${dominio}\" não parece um domínio válido."
		ui_detalhe "Exemplo: mautic.suaempresa.com.br"
		return 1
	fi

	# Não há checagem de "isto é domínio raiz". Distinguir
	# exemplo.com.br de exemplo.com exige uma Public Suffix List,
	# e qualquer atalho fica arbitrário: contar pontos rejeitaria
	# exemplo.com.br e aceitaria exemplo.com, que é o mesmo caso.
	# Instalar na raiz é decisão de quem instala.
	return 0
}

checks_validar_email() {
	local email="$1"

	if [[ ! "$email" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[a-zA-Z]{2,}$ ]]; then
		ui_aviso "\"${email}\" não parece um e-mail válido."
		ui_detalhe "Exemplo: voce@suaempresa.com.br"
		return 1
	fi

	local parte_local="${email%@*}"
	local dominio="${email##*@}"

	# Limites do RFC 5321. Não são decoração: um valor mais longo
	# que isso quase sempre é duas coisas grudadas, que é o modo
	# como esta função falha na prática.
	if [[ "${#email}" -gt 254 ]] || [[ "${#parte_local}" -gt 64 ]]; then
		ui_aviso "Este e-mail é longo demais para ser válido."
		ui_detalhe "${#parte_local} caracteres antes do arroba, ${#email} no total."
		ui_detalhe "O limite é 64 e 254. Confira se não colou duas coisas."
		return 1
	fi

	# Ponto no começo, no fim ou dobrado. Nenhum é válido, e os
	# três aparecem quando dois valores se juntam sem separador.
	if [[ "$parte_local" == .* ]] || [[ "$parte_local" == *. ]] ||
		[[ "$email" == *..* ]] || [[ "$dominio" == .* ]]; then
		ui_aviso "\"${email}\" tem ponto fora de lugar."
		ui_detalhe "Ponto solto no começo, no fim ou dobrado não vale."
		return 1
	fi

	return 0
}

# checks_validar_nome <valor>
#
# Nome de rede, de entrypoint ou de certresolver do Traefik. Esses
# três vão parar no .env, em label de container e em YAML, e por
# isso só aceitam letra, número, ponto, hífen e sublinhado. Não
# imprime nada: quem chama sabe de onde o valor veio e diz o que
# fazer.
checks_validar_nome() {
	[[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]{0,62}$ ]]
}

# checks_validar_idioma <codigo>
#
# Código de idioma no formato do manifesto oficial do Mautic: pt_BR,
# es, fil, zh-Hans.
checks_validar_idioma() {
	[[ "$1" =~ ^[a-z]{2,3}([_-][A-Za-z]{2,8})?$ ]]
}

# checks_validar_fuso <fuso>
#
# Nome de fuso do banco de fusos: America/Sao_Paulo, UTC, Etc/GMT+3,
# America/Argentina/Buenos_Aires.
checks_validar_fuso() {
	[[ "$1" =~ ^[A-Za-z][A-Za-z0-9_+-]{1,31}(/[A-Za-z0-9_+-]{1,31}){0,2}$ ]]
}

# checks_exigir_flag <flag> <valor> <validador> <exemplo>
#
# Valor que veio por flag passa pelo mesmo validador da pergunta, e
# valor inválido para o script antes de qualquer outra coisa. Até
# 2026-11-11 só a resposta digitada era validada: o que vinha por
# flag seguia direto para o .env, para o compose e para a linha de
# comando do mautic:install. Achado da auditoria de segurança.
#
# Valor vazio passa: flag ausente não é erro aqui.
checks_exigir_flag() {
	local flag="$1" valor="$2" validador="$3" exemplo="$4"

	[[ -n "$valor" ]] || return 0
	"$validador" "$valor" && return 0

	ui_fatal \
		"O valor de ${flag} não é aceito." \
		"Exemplo do que se espera: ${flag}=${exemplo}" \
		"Nada foi alterado nesta máquina."
}

# ------------------------------------------------------------
# Orquestração
# ------------------------------------------------------------

# checks_sistema
#
# Etapa 1: o que não depende do cenário, na ordem de custo
# crescente. As checagens de porta e de DNS ficam de fora porque
# dependem do cenário detectado e do domínio informado, e são
# chamadas pelo orquestrador mais adiante.
checks_sistema() {
	ui_etapa "Conferindo o servidor"

	checks_bash
	checks_root
	checks_arquitetura
	checks_sistema_operacional
	checks_memoria
	checks_disco
}

# ============================================================
# lib/docker.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/docker.sh
# Detecção e instalação do Docker.
#
# Depende de lib/ui.sh e de checks_os_release, de lib/checks.sh.
#
# Os comandos aqui são os que rodaram na VPS de teste em
# 2026-09-01 e estão registrados em "Comandos validados em VPS"
# no CLAUDE.md. Resultado daquela execução: Docker 29.7.2,
# Compose v5.5.0, serviço enabled e active, Swarm inactive.
#
# Vale para este arquivo a mesma regra de lib/ui.sh: depois do
# build.sh tudo divide o mesmo escopo global, então todo nome
# público leva prefixo docker_ ou PA_, e não há `return` fora de
# função.
# ============================================================

# ------------------------------------------------------------
# Detecção
# ------------------------------------------------------------

docker_binario_presente() {
	command -v docker >/dev/null 2>&1
}

# docker_daemon_ok
#
# Binário presente não significa daemon de pé. Um `docker` que
# existe mas cujo serviço está parado produz erro de socket que
# não diz nada para quem está começando.
docker_daemon_ok() {
	docker info >/dev/null 2>&1
}

# docker_presente
#
# O que a detecção de cenário considera "Docker presente":
# binário instalado e daemon respondendo.
docker_presente() {
	docker_binario_presente && docker_daemon_ok
}

docker_compose_presente() {
	docker compose version >/dev/null 2>&1
}

# docker_swarm_ativo
#
# Verdadeiro quando a máquina está em Swarm, como manager ou
# worker. O estado "pending" também conta: a máquina já saiu do
# Compose puro.
docker_swarm_ativo() {
	local estado
	estado="$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)"

	[[ "$estado" == "active" || "$estado" == "pending" ]]
}

# docker_checar_swarm
#
# O instalador assume Compose puro. Suportar os dois modos dobra
# a superfície de bug: `depends_on` com `condition:
# service_healthy` é ignorado no Swarm, e rede overlay só aceita
# container externo se tiver sido criada como `attachable`.
docker_checar_swarm() {
	docker_binario_presente || return 0

	if docker_swarm_ativo; then
		ui_fatal \
			"Esta máquina está em modo Swarm." \
			"O instalador trabalha com Docker Compose puro e não se" \
			"adapta ao Swarm, onde depends_on com condition é ignorado" \
			"e rede overlay exige ser attachable." \
			"" \
			"Use uma VPS sem Swarm, ou instale o Mautic manualmente" \
			"como serviço do seu stack."
	fi
}

docker_versao() {
	docker version --format '{{.Server.Version}}' 2>/dev/null ||
		printf 'desconhecida\n'
}

docker_compose_versao() {
	docker compose version --short 2>/dev/null ||
		printf 'desconhecida\n'
}

# ------------------------------------------------------------
# Apoio ao modo de atualização
#
# Usado pelos dois instaladores, cada um para as suas stacks.
# ------------------------------------------------------------

# docker_versao_maior <a> <b>
#
# Verdadeiro quando a é mais nova que b. Compara como versão, e não
# como texto: 3.7.9 é menor que 3.7.16. Um "v" na frente é ignorado.
docker_versao_maior() {
	local uma="${1#v}" outra="${2#v}"
	[[ "$uma" != "$outra" ]] &&
		[[ "$(printf '%s\n%s\n' "$uma" "$outra" | sort -V | tail -n 1)" == "$uma" ]]
}

# docker_compose_desligado <pasta> <argumentos...>
#
# Roda `docker compose` da pasta numa sessão própria (setsid), sem
# saída na tela.
#
# Medido em 2026-10-27: a conexão SSH caiu no meio de um `up -d`, o
# comando morreu junto e a stack ficou pela metade, com container
# antigo em remoção e novo só criado. Numa sessão própria o comando
# termina mesmo que o terminal caia, e a execução seguinte encontra
# a troca feita.
docker_compose_desligado() {
	local pasta="$1"
	shift

	if command -v setsid >/dev/null 2>&1; then
		(cd "$pasta" && setsid --wait docker compose "$@" </dev/null >/dev/null 2>&1)
	else
		(cd "$pasta" && docker compose "$@" >/dev/null 2>&1)
	fi
}

# docker_imagem_do_servico <pasta> <servico>
#
# A imagem do container do serviço, parado ou não. Nada quando o
# container não existe.
docker_imagem_do_servico() {
	local id
	id="$(cd "$1" && docker compose ps -aq "$2" 2>/dev/null | head -n 1)" || true
	[[ -n "$id" ]] || return 0
	docker inspect --format '{{.Config.Image}}' "$id" 2>/dev/null || true
}

# docker_compose_registrar_hash <pasta>
#
# Guarda o sha256 do compose como o instalador o gravou. É o que
# permite ao modo de atualização dizer, antes de regravar o arquivo,
# se a pessoa mexeu nele: a alteração dela não vai junto, e ela
# precisa saber disso antes.
docker_compose_registrar_hash() {
	(cd "$1" && sha256sum docker-compose.yml >.compose.sha256) || true
}

# docker_compose_situacao <pasta>
#
# Ecoa um de: intacto, alterado, sem-registro. O último é o de
# instalação feita antes de este registro existir.
docker_compose_situacao() {
	if [[ ! -f "${1}/.compose.sha256" ]]; then
		printf 'sem-registro\n'
	elif (cd "$1" && sha256sum --status -c .compose.sha256) 2>/dev/null; then
		printf 'intacto\n'
	else
		printf 'alterado\n'
	fi
}

# ============================================================
# lib/traefik.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/traefik.sh
# Detecção do Traefik em execução.
#
# Depende de lib/ui.sh e lib/docker.sh.
#
# É compartilhado pelos dois instaladores. A base usa para não
# instalar um proxy sobre outro; o instalador de ferramenta usa
# para descobrir os nomes de rede, entrypoint e certresolver que
# precisa citar nos labels. A instalação do Traefik mora em
# lib/traefik_instalar.sh e só entra no artefato da base.
#
# É esta detecção que evita o modo de falha mais caro do projeto:
# cravar os nomes padrão faz o container subir, o Mautic
# funcionar e o domínio devolver 404 sem nenhuma mensagem.
#
# Validada em VPS contra três Traefiks: o nosso por flags de CLI,
# um de terceiro configurado por arquivo estatico com nomes
# arbitrarios, e um sem certresolver nenhum.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Redes que nunca são a rede do proxy.
PA_TRAEFIK_REDES_IGNORADAS=("bridge" "host" "none")

# Preenchidas pela detecção. Cada valor anda junto com a origem,
# porque a tela de confirmação precisa dizer de onde tirou cada
# coisa: "detectado" sem procedência não ajuda a decidir.
PA_TRAEFIK_CONTAINER=""
PA_TRAEFIK_ENTRYPOINT=""
PA_TRAEFIK_ENTRYPOINT_ORIGEM=""
PA_TRAEFIK_CERTRESOLVER=""
PA_TRAEFIK_CERTRESOLVER_ORIGEM=""
PA_TRAEFIK_NETWORK=""
PA_TRAEFIK_NETWORK_ORIGEM=""
PA_TRAEFIK_HOST_MODE=0

# ------------------------------------------------------------
# Identificação do container
# ------------------------------------------------------------

# traefik_listar_containers
#
# Identificação por imagem, como decidido: container em execução
# cuja imagem é a do Traefik.
#
# "É a do Traefik" quer dizer que o último trecho do nome, sem tag
# e sem digest, é exatamente traefik: casa com traefik:v3.7.12,
# docker.io/library/traefik e registro/qualquer/traefik:tag. Até
# 2026-10-22 bastava conter "traefik", e o traefik/whoami, imagem de
# teste da própria Traefik Labs, entrava como candidato: medido na
# VPS, o log do ACME foi procurado no container errado.
traefik_listar_containers() {
	docker ps --format '{{.Names}}\t{{.Image}}' 2>/dev/null |
		awk -F'\t' '{
			img = tolower($2)
			sub(/@.*/, "", img)
			sub(/:[^\/]*$/, "", img)
			n = split(img, parte, "/")
			if (parte[n] == "traefik") print $1
		}'
}

# traefik_detectar_container
#
# Havendo mais de um, pergunta. Havendo zero mas alguém segurando
# o 443, mostra quem é e para, sem inventar.
traefik_detectar_container() {
	local encontrados=()
	mapfile -t encontrados < <(traefik_listar_containers)

	if [[ "${#encontrados[@]}" -eq 0 ]]; then
		return 1
	fi

	ui_escolher PA_TRAEFIK_CONTAINER \
		"Mais de um Traefik em execução. Qual é o proxy desta máquina?" \
		"${encontrados[@]}"

	return 0
}

# traefik_inspect <container> <template_go>
traefik_inspect() {
	local container="$1"
	local template="$2"

	docker inspect --format "$template" "$container" 2>/dev/null || true
}

# traefik_argumentos <container>
#
# Junta Entrypoint, Cmd e Args numa linha só. Instaladores
# diferentes espalham as flags entre os três campos, e procurar
# em apenas um deles perde configuração.
traefik_argumentos() {
	local container="$1"

	traefik_inspect "$container" \
		'{{range .Config.Entrypoint}}{{.}} {{end}}{{range .Config.Cmd}}{{.}} {{end}}{{range .Args}}{{.}} {{end}}'
}

# traefik_ambiente <container>
traefik_ambiente() {
	local container="$1"

	traefik_inspect "$container" '{{range .Config.Env}}{{.}}
{{end}}'
}

# traefik_labels <container>
#
# Os $k e $v abaixo são do template do Go, não do shell: aspas
# simples são o que se quer aqui.
# shellcheck disable=SC2016
traefik_labels() {
	local container="$1"

	traefik_inspect "$container" '{{range $k, $v := .Config.Labels}}{{$k}}={{$v}}
{{end}}'
}

# traefik_config_estatica <container>
#
# Lê o arquivo de configuração de dentro do container.
#
# É a fonte que uma detecção ingênua ignora, e é justamente a que
# os instaladores populares mais usam. Quem só olha flags de CLI
# passa direto por ela e conclui que não há certresolver nenhum.
traefik_config_estatica() {
	local container="$1"
	local caminho

	for caminho in \
		/etc/traefik/traefik.yml \
		/etc/traefik/traefik.yaml \
		/traefik.yml \
		/traefik.yaml \
		/config/traefik.yml \
		/config/traefik.yaml; do
		local conteudo
		conteudo="$(docker exec "$container" cat "$caminho" 2>/dev/null || true)"

		if [[ -n "$conteudo" ]]; then
			printf '%s\n' "$conteudo"
			return 0
		fi
	done

	return 1
}

# ------------------------------------------------------------
# Entrypoint
# ------------------------------------------------------------

# traefik_detectar_entrypoint <container>
#
# Procura o entrypoint ligado à porta 443, que é o que o label do
# Mautic precisa citar. O nome fica entre "entrypoints." e
# ".address".
traefik_detectar_entrypoint() {
	local container="$1"
	local nome=""

	nome="$(traefik_argumentos "$container" |
		grep -oE -- '--entry[pP]oints\.[A-Za-z0-9_-]+\.address=:443' |
		head -1 |
		sed -E 's/.*entry[pP]oints\.([A-Za-z0-9_-]+)\.address.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="$nome"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="flags de linha de comando"
		return 0
	fi

	# O Traefik aceita configuração por variável de ambiente:
	# TRAEFIK_ENTRYPOINTS_<NOME>_ADDRESS=:443
	nome="$(traefik_ambiente "$container" |
		grep -oE '^TRAEFIK_ENTRYPOINTS_[A-Z0-9_]+_ADDRESS=:443' |
		head -1 |
		sed -E 's/^TRAEFIK_ENTRYPOINTS_(.+)_ADDRESS=.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="${nome,,}"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="variável de ambiente do container"
		return 0
	fi

	# Labels do próprio container. Muita instalação expõe o
	# dashboard do Traefik por um roteador no próprio container, e
	# esse roteador cita o entrypoint HTTPS.
	#
	# Heurística: o label pode listar vários separados por vírgula,
	# como "web,websecure", e daí não dá para saber qual é o 443.
	# Fica o último, que pela convenção é o seguro. As fontes
	# acima, que casam com address=:443, são exatas e vêm antes.
	nome="$(traefik_labels "$container" |
		grep -oE '^traefik\.http\.routers\.[A-Za-z0-9_-]+\.entry[pP]oints=.+' |
		head -1 |
		sed -E 's/.*entry[pP]oints=//' |
		tr ',' '\n' |
		tail -1 |
		tr -d '[:space:]')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_ENTRYPOINT="$nome"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="label do container do Traefik"
		return 0
	fi

	# Arquivo estático: bloco entryPoints com address ":443".
	local config
	if config="$(traefik_config_estatica "$container")"; then
		nome="$(printf '%s\n' "$config" |
			awk '
				/^[[:space:]]*entry[pP]oints:/ { dentro = 1; next }
				dentro && /^[^[:space:]]/      { dentro = 0 }
				dentro && /^[[:space:]]{2}[A-Za-z0-9_-]+:/ {
					gsub(/[[:space:]:]/, "", $0); atual = $0
				}
				dentro && /address:/ && /:443/ { print atual; exit }
			')"

		if [[ -n "$nome" ]]; then
			PA_TRAEFIK_ENTRYPOINT="$nome"
			PA_TRAEFIK_ENTRYPOINT_ORIGEM="arquivo estático dentro do container"
			return 0
		fi
	fi

	return 1
}

# ------------------------------------------------------------
# Certresolver
# ------------------------------------------------------------

# traefik_detectar_certresolver <container>
#
# Ausência é resposta legítima, não falha.
#
# Quem termina TLS no Cloudflare não tem certresolver nenhum, e
# preencher "letsencrypt" no chute produz um roteador que não
# sobe. É o outro lado do falso positivo de DNS tratado em
# checks.sh, e os dois precisam ser coerentes.
traefik_detectar_certresolver() {
	local container="$1"
	local nome=""

	nome="$(traefik_argumentos "$container" |
		grep -oE -- '--certificates[rR]esolvers\.[A-Za-z0-9_-]+\.acme' |
		head -1 |
		sed -E 's/.*certificates[rR]esolvers\.([A-Za-z0-9_-]+)\.acme.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="$nome"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="flags de linha de comando"
		return 0
	fi

	nome="$(traefik_ambiente "$container" |
		grep -oE '^TRAEFIK_CERTIFICATESRESOLVERS_[A-Z0-9_]+_ACME' |
		head -1 |
		sed -E 's/^TRAEFIK_CERTIFICATESRESOLVERS_(.+)_ACME.*/\1/')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="${nome,,}"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="variável de ambiente do container"
		return 0
	fi

	# Labels do próprio container, pelo mesmo motivo do entrypoint:
	# o roteador do dashboard costuma citar o certresolver real.
	nome="$(traefik_labels "$container" |
		grep -oE '^traefik\.http\.routers\.[A-Za-z0-9_-]+\.tls\.certresolver=[A-Za-z0-9_-]+' |
		head -1 |
		sed -E 's/.*certresolver=//')"

	if [[ -n "$nome" ]]; then
		PA_TRAEFIK_CERTRESOLVER="$nome"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="label do container do Traefik"
		return 0
	fi

	local config
	if config="$(traefik_config_estatica "$container")"; then
		nome="$(printf '%s\n' "$config" |
			awk '
				/^[[:space:]]*certificates[rR]esolvers:/ { dentro = 1; next }
				dentro && /^[^[:space:]]/                { dentro = 0 }
				dentro && /^[[:space:]]{2}[A-Za-z0-9_-]+:/ {
					gsub(/[[:space:]:]/, "", $0); print $0; exit
				}
			')"

		if [[ -n "$nome" ]]; then
			PA_TRAEFIK_CERTRESOLVER="$nome"
			PA_TRAEFIK_CERTRESOLVER_ORIGEM="arquivo estático dentro do container"
			return 0
		fi
	fi

	PA_TRAEFIK_CERTRESOLVER=""
	PA_TRAEFIK_CERTRESOLVER_ORIGEM="não encontrado"
	return 1
}

# ------------------------------------------------------------
# Rede
# ------------------------------------------------------------

# traefik_detectar_rede <container>
#
# Precedência: --providers.docker.network ganha de tudo, porque é
# a rede que o Traefik de fato usa para falar com os containers,
# mesmo estando ligado a várias.
traefik_detectar_rede() {
	local container="$1"

	local forcada
	forcada="$(traefik_argumentos "$container" |
		grep -oE -- '--providers\.docker\.network=[A-Za-z0-9_.-]+' |
		head -1 |
		sed -E 's/.*network=//')"

	if [[ -n "$forcada" ]]; then
		PA_TRAEFIK_NETWORK="$forcada"
		PA_TRAEFIK_NETWORK_ORIGEM="--providers.docker.network"
		return 0
	fi

	local modo
	modo="$(traefik_inspect "$container" '{{.HostConfig.NetworkMode}}')"

	if [[ "$modo" == "host" ]]; then
		PA_TRAEFIK_HOST_MODE=1
		PA_TRAEFIK_NETWORK=""
		PA_TRAEFIK_NETWORK_ORIGEM="container em network_mode: host"
		return 1
	fi

	local candidatas=()
	local rede
	# shellcheck disable=SC2016
	# $k é do template do Go, não do shell.
	while IFS= read -r rede; do
		[[ -z "$rede" ]] && continue

		local ignorar=0
		local reservada
		for reservada in "${PA_TRAEFIK_REDES_IGNORADAS[@]}"; do
			[[ "$rede" == "$reservada" ]] && ignorar=1
		done

		[[ "$ignorar" -eq 0 ]] && candidatas+=("$rede")
	done < <(traefik_inspect "$container" '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}
{{end}}')

	if [[ "${#candidatas[@]}" -eq 0 ]]; then
		return 1
	fi

	ui_escolher PA_TRAEFIK_NETWORK \
		"O Traefik está em mais de uma rede. Qual liga ao Mautic?" \
		"${candidatas[@]}"

	PA_TRAEFIK_NETWORK_ORIGEM="redes do container"
	return 0
}

# ------------------------------------------------------------
# Orquestração da detecção
# ------------------------------------------------------------

# traefik_detectar
#
# Preenche o que conseguir e devolve 1 quando não há Traefik.
# O que não for encontrado fica vazio, para o orquestrador
# perguntar com o padrão apenas como sugestão.
traefik_detectar() {
	if ! traefik_detectar_container; then
		return 1
	fi

	ui_ok "Traefik encontrado: ${PA_TRAEFIK_CONTAINER}"

	traefik_detectar_entrypoint "$PA_TRAEFIK_CONTAINER" || {
		PA_TRAEFIK_ENTRYPOINT=""
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="não encontrado"
	}

	traefik_detectar_certresolver "$PA_TRAEFIK_CONTAINER" || true

	traefik_detectar_rede "$PA_TRAEFIK_CONTAINER" || true

	return 0
}

# traefik_mostrar_deteccao
#
# Tabela com valor e origem de cada item. A origem existe porque
# "detectado" sozinho não permite julgar: um valor vindo das
# flags de CLI merece mais confiança que um chute em cima do
# padrão.
traefik_mostrar_deteccao() {
	ui_secao "O que encontrei no Traefik desta máquina"

	# Pelo ui_info, e não por printf direto, para a tabela começar na
	# mesma coluna do resto da tela, seja qual for o tema.
	local linha
	printf -v linha '%-16s %-24s %s' "ITEM" "VALOR" "ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"rede" \
		"${PA_TRAEFIK_NETWORK:-<não encontrada>}" \
		"$PA_TRAEFIK_NETWORK_ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"entrypoint" \
		"${PA_TRAEFIK_ENTRYPOINT:-<não encontrado>}" \
		"$PA_TRAEFIK_ENTRYPOINT_ORIGEM"
	ui_info "$linha"
	printf -v linha '%-16s %-24s %s' \
		"certresolver" \
		"${PA_TRAEFIK_CERTRESOLVER:-<nenhum>}" \
		"$PA_TRAEFIK_CERTRESOLVER_ORIGEM"
	ui_info "$linha"

	ui_vazio

	if [[ "$PA_TRAEFIK_HOST_MODE" -eq 1 ]]; then
		ui_aviso "O Traefik está em network_mode: host."
		ui_detalhe "O label traefik.docker.network deixa de fazer sentido,"
		ui_detalhe "e o Mautic precisa ser alcançado por outro caminho."
		ui_detalhe "Informe a rede à mão com --traefik-network= se souber."
		ui_vazio
	fi

	if [[ -z "$PA_TRAEFIK_CERTRESOLVER" ]]; then
		ui_aviso "Nenhum certresolver encontrado."
		ui_detalhe "É o normal em quem termina o SSL fora da VPS, no"
		ui_detalhe "Cloudflare por exemplo. O label de certresolver será"
		ui_detalhe "omitido, e não preenchido com um palpite."
		ui_detalhe "Se estiver errado, use --traefik-certresolver=."
		ui_vazio
	fi
}

# ------------------------------------------------------------
# Conferência do certificado
# ------------------------------------------------------------

# traefik_container_em_uso
#
# Ecoa o nome do container do Traefik: o detectado, ou o primeiro
# que traefik_listar_containers encontrar. A base que acabou de
# instalar o próprio Traefik não passa pela detecção.
traefik_container_em_uso() {
	if [[ -n "$PA_TRAEFIK_CONTAINER" ]]; then
		printf '%s\n' "$PA_TRAEFIK_CONTAINER"
		return 0
	fi

	traefik_listar_containers | head -n 1
}

# traefik_certificado_valido <dominio> <url>
#
# Verdadeiro quando o certificado servido para a URL é aceito sem
# -k. Medido em 2026-10-22: com o Let's Encrypt falhando, o Traefik
# serve o "TRAEFIK DEFAULT CERT", e o curl -k devolve 200 como se
# nada tivesse acontecido. Sem -k o curl sai com 60.
#
# O %{ssl_verify_result} não serve no lugar disto: no curl 8.5.0
# do Ubuntu 24.04, junto com -k, ele devolve 20 até para um
# certificado válido.
#
# O pedido vai por checks_curl_daqui, que numa VPS atrás de NAT (a
# Oracle) o manda para esta própria máquina.
traefik_certificado_valido() {
	checks_curl_daqui "$1" -sS -o /dev/null --max-time 15 "$2" >/dev/null 2>&1
}

# traefik_conferir_certificado <dominio> <url>
#
# Segunda chamada das verificações de roteamento, feita só depois
# de a primeira (com -k) chegar na aplicação. A primeira tem de
# continuar com -k: com roteador errado ou outro site no domínio o
# Traefik também serve o certificado padrão, e sem -k o 404, que é
# o diagnóstico mais útil, viraria "certificado não emitido".
#
# Espera até 2 minutos, porque a emissão pode terminar segundos
# depois de a aplicação responder. Sem certresolver não confere:
# quem termina o TLS fora da VPS é dono do certificado, e daqui de
# dentro a resposta seria sempre o certificado padrão.
traefik_conferir_certificado() {
	local dominio="$1"
	local url="$2"

	if [[ -z "${PA_TRAEFIK_CERTRESOLVER:-}" ]]; then
		ui_detalhe "Certificado não conferido: sem certresolver, ele é de"
		ui_detalhe "quem termina o SSL fora desta VPS."
		return 0
	fi

	if ui_aguardar_ate "Conferindo o certificado de ${dominio}" 120 \
		traefik_certificado_valido "$dominio" "$url"; then
		return 0
	fi

	local emissor
	emissor="$(openssl s_client -connect "$(checks_alvo_local "$dominio"):443" -servername "$dominio" \
		</dev/null 2>/dev/null | openssl x509 -noout -issuer 2>/dev/null)" || true

	ui_aviso "O site abre, mas o certificado não é válido."
	[[ -n "$emissor" ]] && ui_detalhe "emitido por: ${emissor#issuer=}"
	ui_detalhe "O navegador vai mostrar um alerta de segurança. Costuma"
	ui_detalhe "ser o Let's Encrypt que não conseguiu emitir: DNS recém"
	ui_detalhe "apontado, porta 80 fechada no firewall do provedor, ou"
	ui_detalhe "limite de emissões do Let's Encrypt."
	if checks_oracle; then
		# Na Oracle a lista de segurança da rede vem fechada, e
		# nada aqui de dentro consegue abri-la nem enxergá-la.
		ui_vazio
		ui_info "Esta VPS é da Oracle Cloud. Confira no painel da Oracle se"
		ui_info "as portas 80 e 443 estão abertas na lista de segurança"
		ui_info "(Security List) da rede da VPS. O base.sh mostra o passo a"
		ui_info "passo no fim da instalação."
	fi
	traefik_mostrar_log_acme "$dominio"
	return 1
}

# traefik_mostrar_log_acme <dominio>
#
# Mostra na tela as linhas do log do Traefik sobre a emissão do
# certificado deste domínio, em vez de só mandar a pessoa rodar o
# comando: é ali que o Let's Encrypt diz por que recusou.
traefik_mostrar_log_acme() {
	local dominio="$1"
	local container
	container="$(traefik_container_em_uso)" || true

	ui_vazio
	if [[ -z "$container" ]]; then
		ui_detalhe "Não achei o container do Traefik para ler o log."
		return 0
	fi

	# O Traefik colore o log mesmo sem terminal, e o motivo da recusa
	# fica no fim da linha, depois da URL do Let's Encrypt: o último
	# trecho entre " :: " e a aspa que fecha o error=. Linha nesse
	# formato vira "hora  motivo"; as outras saem só sem as cores.
	local linhas
	linhas="$(docker logs --since 30m "$container" 2>&1 |
		grep -i acme | grep -F "$dominio" | tail -n 4 |
		sed -E 's/\x1b\[[0-9;]*m//g' |
		sed -E 's/^([0-9-]+T[0-9:]+)Z? .*acme: error: [0-9]+ :: .* :: ((\\"|[^"])*)".*$/\1  \2/' |
		sed -E 's/\\"/"/g' | cut -c1-220)" || true

	if [[ -z "$linhas" ]]; then
		ui_detalhe "O log do Traefik não tem linhas do ACME sobre este"
		ui_detalhe "domínio nos últimos 30 minutos."
	else
		ui_info "Log do Traefik sobre o certificado (últimos 30 min):"
		local linha
		while IFS= read -r linha; do
			ui_detalhe "$linha"
		done <<<"$linhas"
	fi

	ui_vazio
	ui_info "Para ver o log completo:"
	ui_detalhe "docker logs --since 30m ${container} 2>&1 | grep -i acme"
}

# ============================================================
# lib/cenario.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/cenario.sh
# Classificação do estado da máquina.
#
# Depende de lib/ui.sh, lib/docker.sh e lib/traefik.sh.
#
# Compartilhado pelos dois instaladores, e é a razão de existir
# como arquivo próprio: a tabela de cinco estados é o trecho que
# mais sofreria se fosse duplicada nos dois orquestradores.
#
# Este arquivo **classifica, não decide**. Ele diz em que estado a
# máquina está; o que fazer com isso é política de cada
# orquestrador. Por isso a checagem de portas 80 e 443 não está
# aqui: ela só importa para quem vai subir um proxy, e isso é
# assunto da base.
# ============================================================

# ------------------------------------------------------------
# Estado
# ------------------------------------------------------------

# Preenchidas por cenario_classificar. Não há variável com o
# "número do cenário": ninguém a lia, e estes três sinalizadores
# carregam a mesma informação sem precisar de tradução.
PA_TEM_DOCKER=0
PA_TEM_COMPOSE=0
PA_TEM_TRAEFIK=0

# ------------------------------------------------------------
# Classificação
# ------------------------------------------------------------

# cenario_classificar
#
# A tabela de estados do CLAUDE.md, reduzida ao que dá para
# afirmar só olhando Docker e Traefik:
#
#   nada instalado                    -> cenário 1
#   Docker presente, sem proxy        -> cenário 1.5
#   Docker e Traefik presentes        -> cenário 2
#
# O nome do cenário fica na mensagem de tela de cada orquestrador,
# em palavras, e não numa variável: era só rótulo.
#
# As duas linhas que abortam na tabela (portas ocupadas sem
# proxy) dependem do estado das portas, e quem as trata é o
# instalador de base, porque só ele tem motivo para querer as
# portas livres.
#
# Swarm ativo para aqui, em qualquer estado.
cenario_classificar() {
	docker_checar_swarm

	docker_presente && PA_TEM_DOCKER=1
	[[ "$PA_TEM_DOCKER" -eq 1 ]] && docker_compose_presente && PA_TEM_COMPOSE=1

	if [[ "$PA_TEM_DOCKER" -eq 1 ]] && traefik_detectar; then
		PA_TEM_TRAEFIK=1
	fi

}

# cenario_base_completa
#
# Verdadeiro quando a base já está inteira: Docker, plugin do
# Compose e um Traefik em execução.
#
# É o que um instalador de ferramenta precisa saber. Para ele não
# existem cinco estados, existem dois: a base está pronta, ou
# falta rodar a base.
cenario_base_completa() {
	[[ "$PA_TEM_DOCKER" -eq 1 ]] &&
		[[ "$PA_TEM_COMPOSE" -eq 1 ]] &&
		[[ "$PA_TEM_TRAEFIK" -eq 1 ]]
}

# cenario_faltando
#
# Ecoa, em texto, o que falta da base. Serve para a mensagem que
# manda a pessoa rodar o instalador de base: dizer "falta a base"
# é menos útil que dizer o que exatamente não está lá.
cenario_faltando() {
	local faltando=()

	[[ "$PA_TEM_DOCKER" -eq 1 ]] || faltando+=("Docker")
	[[ "$PA_TEM_COMPOSE" -eq 1 ]] || faltando+=("plugin do Docker Compose")
	[[ "$PA_TEM_TRAEFIK" -eq 1 ]] || faltando+=("Traefik")

	if [[ "${#faltando[@]}" -eq 0 ]]; then
		return 1
	fi

	local texto
	texto="$(printf '%s, ' "${faltando[@]}")"
	printf '%s\n' "${texto%, }"
}

# ============================================================
# lib/mautic.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/mautic.sh
# Geração do .env, subida da stack e conclusão da instalação.
#
# Depende de lib/ui.sh, lib/checks.sh e lib/traefik.sh.
#
# Quase tudo aqui saiu do teste B14, registrado no CLAUDE.md:
# a imagem NÃO conclui a instalação sozinha, o instalador por CLI
# reprova com fuso brasileiro, e a senha do admin não tem como ir
# por stdin. Cada um desses pontos vira um detalhe de
# implementação abaixo, e nenhum deles é óbvio lendo só a
# documentação do Mautic.
# ============================================================

# ------------------------------------------------------------
# Constantes
# ------------------------------------------------------------

# Versões recomendadas: as que passaram no teste. Nunca tag
# flutuante (`7-apache`, `10.11`, `latest`); ver "Política de
# versões" no CLAUDE.md. A tag `7-apache` trocou de 7.1.2 para 7.2.2
# em 2026-10-26 sem ninguém pedir, e a instalação daquele dia saiu
# com uma versão que nunca tinha sido testada aqui.
#
# 7.2.2 corrige 8 avisos de segurança que atingem toda a 7.x antes
# dela, entre eles uma execução remota de código; a linha 7.1 parou
# na 7.1.3 e não recebeu a correção.
#
# Os mesmos valores estão como padrão no template do compose, e o
# build.sh confere que os dois batem: o template também é usado à
# mão, sem o script.
#
PA_MAUTIC_IMAGEM_RECOMENDADA="mautic/mautic:7.2.2-apache"
PA_MARIADB_IMAGEM="mariadb:10.11.19"

# Lista de tags do Mautic no Docker Hub, para a opção "mais nova".
# O endereço é o documentado (/v2/namespaces/.../tags). O name= e o
# ordering= funcionaram em 2026-10-27, mas não estão na documentação:
# se pararem, a consulta volta sem a 7.x e a pergunta some, sem
# quebrar nada.
PA_MAUTIC_HUB_TAGS="https://hub.docker.com/v2/namespaces/mautic/repositories/mautic/tags?page_size=100&name=7.&ordering=last_updated"

# Escolha da versão: recomendada ou mais-nova, como na flag
# --versao=. A imagem final vai para o compose instalado.
PA_MAUTIC_VERSAO_ESCOLHA="recomendada"
PA_MAUTIC_VERSAO_FLAG=""
PA_MAUTIC_IMAGEM="$PA_MAUTIC_IMAGEM_RECOMENDADA"

PA_MAUTIC_DIR="/opt/playahead/mautic"
PA_MAUTIC_COMPOSE="${PA_MAUTIC_DIR}/docker-compose.yml"
PA_MAUTIC_ENV="${PA_MAUTIC_DIR}/.env"
PA_MAUTIC_CREDENCIAIS="${PA_MAUTIC_DIR}/credenciais.txt"

# Marca de instalação concluída, gravada no último passo. É ela, e
# não o .env nem o volume, que diz que a instalação foi até o fim:
# o volume nasce no `up -d mariadb`, antes do mautic:install, e o
# site_url nasce no mautic:install, antes de idioma, fuso, workers,
# teste de SMTP e credenciais. Ver mautic_detectar_estado.
PA_MAUTIC_MARCA="${PA_MAUTIC_DIR}/.instalacao-concluida"

# Preenchida pelo modo de atualização; vai para o credenciais.txt.
PA_MAUTIC_NOTA_ATUALIZACAO=""

# Volume do banco. Ele sobrevive a `docker compose down`, então é o
# que distingue "nunca instalado" de "instalado e derrubado".
PA_MAUTIC_VOLUME_BANCO="playahead_mautic_mariadb"

# Volume da configuração, onde mora o config/local.php.
PA_MAUTIC_VOLUME_CONFIG="playahead_mautic_config"

# Diretório de trabalho dentro do container.
#
# Não é o padrão da imagem, que é /var/www/html/docroot. O
# console vive em /var/www/html/bin/console, então sem o -w todo
# comando morre com "Could not open input file". Descoberto no
# teste B14.
PA_MAUTIC_WORKDIR="/var/www/html"

# Nome e sobrenome do admin. Decisão do CLAUDE.md: o Mautic exige
# os dois campos e nenhum deles vale uma pergunta.
PA_MAUTIC_ADMIN_NOME="Admin"
PA_MAUTIC_ADMIN_SOBRENOME="Play Ahead"

# Pacotes de idioma. As duas URLs saíram do
# app/bundles/CoreBundle/Config/config.php do próprio Mautic 7,
# nas chaves translations_list_url e translations_fetch_url. Não
# foram adivinhadas.
PA_MAUTIC_LANG_MANIFEST="https://language-packs.mautic.com/manifest.json"
PA_MAUTIC_LANG_BASE="https://language-packs.mautic.com/"

# Faixa de proxy confiável, gravada em config/parameters_local.php.
#
# 0.0.0.0/0 confia em qualquer origem, e aqui isso é seguro: a
# porta 80 do mautic_web não é publicada no host, então ninguém
# fora da rede do Docker consegue abrir conexão com ela. Quem
# alcança o Apache é o Traefik e mais nada.
#
# A alternativa, gravar as faixas privadas ou o IP do container
# do Traefik, é mais restrita no papel e mais frágil na prática:
# a faixa varia por máquina, no cenário 2 pode ser qualquer uma,
# e o IP muda quando o proxy é recriado. Errar isso traz o laço
# de redirecionamento de volta, e sem nenhuma mensagem de erro.
PA_MAUTIC_PROXY_CONFIAVEL="0.0.0.0/0"

# Estado, preenchido durante a instalação e lido pelo bloco final.
PA_MAUTIC_SENHA_ADMIN=""
PA_MAUTIC_SENHA_BANCO=""
PA_MAUTIC_JA_INSTALADO=0

# 1 quando o script está retomando uma instalação interrompida.
PA_MAUTIC_RETOMANDO=0

# ------------------------------------------------------------
# Segredos
# ------------------------------------------------------------

# mautic_gerar_senha
#
# `openssl rand`, nunca senha fixa. Os caracteres problemáticos
# são retirados de propósito: barra e mais sobrevivem mal a
# arquivo .env lido pelo compose, e cifrão vira expansão de
# variável em algum ponto da cadeia. Sobram 28 caracteres de
# alfabeto seguro, que é entropia de sobra.
mautic_gerar_senha() {
	openssl rand -base64 32 | tr -d '/+=\n' | head -c 28
}

# ------------------------------------------------------------
# Estado da instalação
# ------------------------------------------------------------

# mautic_volume_banco_existe
mautic_volume_banco_existe() {
	docker volume inspect "$PA_MAUTIC_VOLUME_BANCO" >/dev/null 2>&1
}

# mautic_detectar_estado
#
# Ecoa um de: nada, concluida, retomar, perigoso.
#
# É a etapa 3 do fluxo, e roda antes de qualquer pergunta para
# não fazer a pessoa digitar o domínio à toa.
#
#   .env  volume  marca   estado
#   não   não     -       nada       instalação nova
#   sim   sim     sim     concluida  reconcilia e sai com 0
#   sim   -       não     retomar    segue de onde parou
#   não   sim     -       perigoso   banco sem a senha dele
#   sim   não     sim     perigoso   instalação concluída sem banco
#
# Até 2026-10-22, .env mais volume já contava como instalação
# completa. Só que o volume nasce no `up -d mariadb`, antes do
# mautic:install: reproduzido com um docker falso, uma queda entre
# os dois fazia a segunda execução dizer "instalação completa", sair
# com 0 e apontar para um credenciais.txt que não existia. E .env
# sem volume (download do MariaDB falhando) abortava para sempre,
# falando de um banco antigo que não existia. Esse caso é seguro de
# retomar: o banco nasce com a senha que já está no .env.
#
# O último caso existe porque retomar ali criaria um banco vazio
# para um config/local.php que já tem site_url: o mautic:install
# seria pulado, e o Mautic subiria sem nenhuma tabela.
mautic_detectar_estado() {
	local tem_env=0 tem_volume=0 tem_marca=0

	[[ -f "$PA_MAUTIC_ENV" ]] && tem_env=1
	mautic_volume_banco_existe && tem_volume=1
	[[ -f "$PA_MAUTIC_MARCA" ]] && tem_marca=1

	if [[ "$tem_env" -eq 0 && "$tem_volume" -eq 0 ]]; then
		printf 'nada\n'
	elif [[ "$tem_env" -eq 0 ]]; then
		printf 'perigoso\n'
	elif [[ "$tem_marca" -eq 1 && "$tem_volume" -eq 1 ]]; then
		printf 'concluida\n'
	elif [[ "$tem_marca" -eq 1 ]]; then
		printf 'perigoso\n'
	else
		printf 'retomar\n'
	fi
}

# mautic_abortar_perigoso
#
# Os dois estados em que seguir daria errado. Parar e explicar é o
# comportamento decidido, e o instalador não apaga volume de banco
# de ninguém.
mautic_abortar_perigoso() {
	if [[ ! -f "$PA_MAUTIC_ENV" ]]; then
		ui_fatal \
			"Existe o banco de uma instalação anterior, mas não o .env dele." \
			"" \
			"    volume ${PA_MAUTIC_VOLUME_BANCO}: existe" \
			"    arquivo ${PA_MAUTIC_ENV}: não existe" \
			"" \
			"A senha desse banco estava no .env. Sem ela o instalador não" \
			"consegue usá-lo, e uma senha nova contra ele daria erro de" \
			"autenticação, que pareceria bug do instalador." \
			"" \
			"Se você tem uma cópia do .env, devolva-a para esta pasta e" \
			"rode de novo. O instalador não apaga volume de banco."
	fi

	ui_fatal \
		"A instalação foi concluída antes, mas o banco não existe mais." \
		"" \
		"    marca ${PA_MAUTIC_MARCA}: existe" \
		"    volume ${PA_MAUTIC_VOLUME_BANCO}: não existe" \
		"" \
		"Seguir criaria um banco vazio para uma configuração que já se" \
		"diz instalada, e o Mautic subiria sem nenhuma tabela." \
		"" \
		"Se o volume foi apagado de propósito e você quer instalar do" \
		"zero, mova a pasta ${PA_MAUTIC_DIR} para outro lugar e rode de novo."
}

# mautic_env_valor <chave>
#
# Ecoa o valor de uma chave do .env, ou nada.
mautic_env_valor() {
	[[ -f "$PA_MAUTIC_ENV" ]] || return 0
	awk -F= -v chave="$1" '$1 == chave { sub(/^[^=]*=/, ""); print; exit }' \
		"$PA_MAUTIC_ENV"
}

# mautic_compose_label <nome_do_label>
#
# Ecoa o valor de um label do mautic_web como o compose instalado o
# resolve, já com o .env aplicado. Nada quando o label não existe,
# que é o caso do certresolver omitido.
mautic_compose_label() {
	[[ -f "$PA_MAUTIC_COMPOSE" ]] || return 0
	mautic_compose config 2>/dev/null |
		awk -v nome="$1:" '$1 == nome { $1 = ""; sub(/^ /, ""); gsub(/"/, ""); print; exit }' ||
		true
}

# mautic_site_url_gravado
#
# Verdadeiro quando o config/local.php já tem site_url, ou seja,
# quando o mautic:install terminou. Lê direto do volume, pelo host,
# para funcionar antes de qualquer container estar de pé.
mautic_site_url_gravado() {
	local origem
	origem="$(docker volume inspect -f '{{.Mountpoint}}' "$PA_MAUTIC_VOLUME_CONFIG" 2>/dev/null)" ||
		return 1
	grep -q "site_url" "${origem}/local.php" 2>/dev/null
}

# mautic_ler_credenciais
#
# Na retomada, lê o e-mail e a senha do admin do credenciais.txt,
# que passou a ser gravado logo depois do mautic:install. Sem isto,
# a regravação do fim trocaria a senha verdadeira pelo texto
# "(definida em instalação anterior)".
mautic_ler_credenciais() {
	[[ -f "$PA_MAUTIC_CREDENCIAIS" ]] || return 0

	local email senha
	email="$(awk '/^ADMIN/ {a = 1} a && /^  e-mail:/ {print $2; exit}' "$PA_MAUTIC_CREDENCIAIS")" || true
	senha="$(awk '/^ADMIN/ {a = 1} a && /^  senha:/ {print $2; exit}' "$PA_MAUTIC_CREDENCIAIS")" || true

	[[ -z "$PA_EMAIL_ADMIN" && -n "$email" ]] && PA_EMAIL_ADMIN="$email"
	[[ -n "$senha" && "$senha" != \(* ]] && PA_MAUTIC_SENHA_ADMIN="$senha"
	return 0
}

# mautic_email_admin_do_banco
#
# Último recurso para o e-mail do admin na retomada, quando o
# mautic:install terminou e o credenciais.txt não chegou a ser
# gravado. O banco precisa estar de pé.
#
# A senha vai por MYSQL_PWD, e não por -p: argumento de linha de
# comando aparece na lista de processos do host, inclusive o de
# processo que roda dentro de container.
mautic_email_admin_do_banco() {
	# A variável é expandida dentro do container, não aqui.
	# shellcheck disable=SC2016
	mautic_compose exec -T mariadb sh -c \
		'MYSQL_PWD="$MYSQL_PASSWORD" mariadb -N -umautic mautic -e "select email from users order by id limit 1"' \
		2>/dev/null | head -n 1 || true
}

# mautic_gravar_marca
#
# Último passo da instalação. Só depois disto uma nova execução
# trata a instalação como concluída.
mautic_gravar_marca() {
	printf 'Instalação concluída em %s pelo %s %s.\n' \
		"$(date -Is)" "$PA_FERRAMENTA" "$PA_VERSAO" >"$PA_MAUTIC_MARCA"
}

# ------------------------------------------------------------
# .env
# ------------------------------------------------------------

# mautic_gerar_env <dominio>
#
# Nunca sobrescreve .env existente: é a primeira regra da seção
# "nada destrutivo". Um .env reescrito com senha nova quebra o
# acesso ao banco que já está lá.
mautic_gerar_env() {
	local dominio="$1"

	mkdir -p "$PA_MAUTIC_DIR"

	if [[ -f "$PA_MAUTIC_ENV" ]]; then
		ui_ok "Arquivo .env já existe; mantido como está"
		PA_MAUTIC_SENHA_BANCO="$(
			awk -F= '/^MYSQL_PASSWORD=/ {print $2; exit}' "$PA_MAUTIC_ENV"
		)"
		return 0
	fi

	PA_MAUTIC_SENHA_BANCO="$(mautic_gerar_senha)"
	local senha_root
	senha_root="$(mautic_gerar_senha)"

	local mascara_antiga
	mascara_antiga="$(umask)"
	umask 077

	{
		printf '# Gerado pelo Play Ahead Installer em %s\n' "$(date -Is)"
		printf '# Não compartilhe este arquivo.\n\n'
		printf 'MAUTIC_DOMAIN=%s\n' "$dominio"
		printf 'MYSQL_PASSWORD=%s\n' "$PA_MAUTIC_SENHA_BANCO"
		printf 'MYSQL_ROOT_PASSWORD=%s\n' "$senha_root"

		# Só escreve os valores do Traefik quando eles diferem do
		# padrão do template, para o arquivo não ficar cheio de
		# linha redundante. O certresolver vazio é omitido de
		# propósito: o template tem default, e escrever vazio
		# produziria um label quebrado.
		if [[ -n "$PA_TRAEFIK_NETWORK" ]]; then
			printf 'TRAEFIK_NETWORK=%s\n' "$PA_TRAEFIK_NETWORK"
		fi
		if [[ -n "$PA_TRAEFIK_ENTRYPOINT" ]]; then
			printf 'TRAEFIK_ENTRYPOINT=%s\n' "$PA_TRAEFIK_ENTRYPOINT"
		fi
		if [[ -n "$PA_TRAEFIK_CERTRESOLVER" ]]; then
			printf 'TRAEFIK_CERTRESOLVER=%s\n' "$PA_TRAEFIK_CERTRESOLVER"
		fi
	} >"$PA_MAUTIC_ENV"

	umask "$mascara_antiga"
	chmod 600 "$PA_MAUTIC_ENV"

	ui_ok "Arquivo .env gerado em ${PA_MAUTIC_ENV}"
}

# mautic_gravar_compose <caminho_template>
#
# Duas origens possíveis para o compose, porque o script vive em
# dois formatos:
#
#   - rodando do repositório, copia templates/*.yml;
#   - rodando do dist/mautic7.sh, usa a função que o build.sh
#     embutiu, já que na VPS não existe pasta templates/.
#
# O template vai embutido como heredoc, e não em base64, para
# quem der `less mautic7.sh` conseguir ler o compose que vai ser
# instalado. Um blob opaco no meio do arquivo derrubaria a
# promessa de auditabilidade que justifica o passo do `less`.
mautic_gravar_compose() {
	local template="$1"

	mkdir -p "$PA_MAUTIC_DIR"

	if [[ -f "$PA_MAUTIC_COMPOSE" ]]; then
		ui_ok "docker-compose.yml já existe; mantido como está"
		return 0
	fi

	mautic_escrever_template "$PA_MAUTIC_COMPOSE" "$template"

	[[ -z "$PA_TRAEFIK_CERTRESOLVER" ]] && mautic_compose_sem_certresolver
	mautic_compose_definir_imagem
	mautic_compose_registrar_hash

	ui_ok "docker-compose.yml gravado em ${PA_MAUTIC_DIR}"
}

# mautic_escrever_template <destino> <caminho_template>
#
# Grava o template do compose em <destino>, sem nenhum ajuste. Usada
# pela instalação e pelo modo de atualização, que gera o compose
# novo num arquivo ao lado antes de trocar.
mautic_escrever_template() {
	local destino="$1"
	local template="$2"

	if declare -F mautic_template_embutido >/dev/null; then
		mautic_template_embutido >"$destino"
		return 0
	fi

	if [[ ! -f "$template" ]]; then
		ui_fatal \
			"Não encontrei o template do compose em ${template}" \
			"Rodando a partir do repositório, execute na raiz dele." \
			"Rodando o instalador publicado, o template deveria estar" \
			"embutido. Sinal de build quebrado; baixe de novo."
	fi

	cp "$template" "$destino"
}

# mautic_compose_registrar_hash
#
# O sha256 do compose como o instalador o gravou, para o modo de
# atualização saber se a pessoa mexeu nele. Ver
# docker_compose_registrar_hash.
mautic_compose_registrar_hash() {
	docker_compose_registrar_hash "$PA_MAUTIC_DIR"
}

# mautic_compose_situacao
#
# Ecoa um de: intacto, alterado, sem-registro.
mautic_compose_situacao() {
	docker_compose_situacao "$PA_MAUTIC_DIR"
}

# mautic_compose_sem_certresolver
#
# Tira o label de certresolver do compose instalado, para quem
# termina o TLS fora da VPS ou tem um Traefik sem resolver.
#
# Omitir a chave no .env não basta: o template tem default, e o
# ${TRAEFIK_CERTRESOLVER:-letsencrypt} vira "letsencrypt" do mesmo
# jeito. Medido com docker compose config em 2026-10-22. O label
# apontaria para um resolver que não existe nesse Traefik.
#
# A troca é no arquivo instalado, e não no template, para o build
# continuar conferindo o template embutido byte a byte. Se a linha
# não estiver lá no formato esperado, para em vez de seguir com o
# label errado.
#
# O arquivo é o compose instalado, a não ser que venha outro: o modo
# de atualização aplica o mesmo ajuste no compose novo, antes de
# colocá-lo no lugar.
mautic_compose_sem_certresolver() {
	local arquivo="${1:-$PA_MAUTIC_COMPOSE}"
	local label='traefik.http.routers.playahead-mautic.tls.certresolver='

	if ! grep -q -- "$label" "$arquivo"; then
		ui_fatal \
			"Não achei o label de certresolver no compose para retirar." \
			"Sinal de que o template mudou e esta função não acompanhou."
	fi

	sed -i "s|^\( *\)- \"${label}.*\"\$|\1# Sem certresolver: o TLS é terminado fora desta VPS.|" \
		"$arquivo"

	if grep -q -- "$label" "$arquivo"; then
		ui_fatal \
			"Não consegui retirar o label de certresolver do compose." \
			"Confira ${arquivo} antes de rodar de novo."
	fi
}

# ------------------------------------------------------------
# Subida da stack, em três tempos
# ------------------------------------------------------------

# mautic_compose <argumentos...>
mautic_compose() {
	(cd "$PA_MAUTIC_DIR" && docker compose "$@")
}

# mautic_console <argumentos do bin/console...>
#
# Todo comando de console passa por aqui, e a razão é permissão.
#
# `docker compose exec` entra como **root** por padrão. O Apache
# roda como www-data, e `var/cache` não está em volume: vive na
# camada de escrita do container, de dono www-data. Qualquer
# console rodado como root deixa arquivo de root lá dentro, e a
# partir daí o Apache não consegue mais escrever, e o Mautic
# responde 500.
#
# Medido na VPS de teste: um `cache:clear` como root deixou 30.737
# arquivos de root em var/cache, e o site caiu. Não é hipótese.
#
# Os dois outros detalhes vêm do teste B14: `-w` porque o console
# está um nível acima do diretório de trabalho da imagem, e
# `-d date.timezone=UTC` porque fuso brasileiro reprova na
# checagem de requisitos do instalador.
mautic_console() {
	mautic_compose exec -T -u www-data -w "$PA_MAUTIC_WORKDIR" mautic_web \
		php -d date.timezone=UTC bin/console "$@" >/dev/null 2>&1
}

# mautic_php_stdin [VARIAVEL=valor]...
#
# Roda, como www-data, um script PHP vindo do stdin desta função.
#
# Existe para escapar do inferno de aspas: o mesmo texto passaria
# por bash, ssh, docker exec, sh e php, e cada camada come uma
# barra invertida. Alimentar por stdin atravessa todas elas sem
# escape nenhum.
#
# Valor que vem de fora (idioma, fuso) entra por variável de
# ambiente, e o PHP lê com getenv(). Nunca colado dentro do código:
# até 2026-11-11 o idioma e o fuso eram interpolados no texto do
# script, e um --fuso com aspa simples virava código PHP executado
# no container e gravado no config/local.php. Achado da auditoria
# de segurança.
mautic_php_stdin() {
	local variaveis=() par

	for par in "$@"; do
		variaveis+=(-e "$par")
	done

	mautic_compose exec -T -u www-data -w "$PA_MAUTIC_WORKDIR" \
		${variaveis[@]+"${variaveis[@]}"} mautic_web php /dev/stdin
}

# mautic_limpar_cache
#
# Limpar o cache do Mautic é reiniciar a web. O compose manda o
# container jogar o cache fora toda vez que sobe, antes de o Apache
# atender, e o entrypoint da imagem monta outro inteiro: é ele que
# roda o console para conferir as migrações, e o console monta o
# cache que não encontra.
#
# Sempre depois de mexer em config/local.php: o Mautic guarda a
# configuração compilada no cache, então gravar idioma ou fuso sem
# limpar não muda nada na tela. Foi exatamente o que fez o painel
# nascer em inglês com o idioma correto salvo.
#
# Depois de recriar o container não é preciso: ele já nasce sem o
# cache que veio na imagem.
#
# Até 2026-11-11 esta função tirava a pasta do cache com o site no ar
# (mv e rm) e reiniciava em seguida. Por que deixou de ser assim:
#
#   - O restart não chega ao Apache. O processo 1 do container é um
#     bash, que ignora o sinal de parada da imagem (SIGWINCH). O
#     Apache segue atendendo por 10 segundos e então é morto. Um
#     pedido que estivesse remontando o cache nesse intervalo morria
#     no meio.
#   - O Symfony grava o container e só depois gera o resto, como os
#     proxies do Doctrine. Morrendo entre as duas coisas, o cache
#     fica pela metade para sempre: o container já existe, ninguém
#     termina o trabalho, e a tela de login responde 500. Medido numa
#     instalação limpa com o domínio recebendo pedidos: 3 dos 102
#     proxies. Reproduzido de propósito, matando o Apache no instante
#     em que o container é gravado.
#   - O cache:warmup não conserta esse estado. Ele para com
#     "DoctrineMetadataCacheWarmer must load metadata first".
#   - O mv nem era atômico, como se dizia aqui. A pasta prod vem
#     dentro da imagem, e o overlay2 do Docker não renomeia pasta
#     que veio da imagem: o mv copia tudo e apaga a original.
#
# O cache:clear também não serve: medido em 2026-10-27, ele falhou
# com "Failed to remove directory var/cache/prod: Directory not
# empty" e deixou o site em 500. É a mesma disputa pela pasta.
#
# Não recria o container: temas e plugins instalados pelo painel
# moram na camada dele (docroot/themes, docroot/plugins, vendor), e
# se perderiam.
mautic_limpar_cache() {
	# Reiniciar só refaz o cache quando o compose instalado tem o
	# entrypoint que o joga fora. Um compose gravado por um instalador
	# anterior a 2026-11-12 não tem, e este instalador nunca regrava um
	# compose que já existe: quem troca o compose é a atualização.
	if ! grep -q 'var/cache' "${PA_MAUTIC_DIR}/docker-compose.yml" 2>/dev/null; then
		ui_aviso "O compose desta instalação é de um instalador mais antigo."
		ui_detalhe "Reiniciar o Mautic não vai refazer o cache dele. Para receber o"
		ui_detalhe "compose novo, rode a atualização:"
		ui_detalhe "sudo bash ${0} --atualizar"
	fi

	if ! mautic_compose restart mautic_web >/dev/null 2>&1; then
		ui_aviso "Não consegui reiniciar o Mautic para refazer o cache."
		ui_detalhe "O painel pode demorar a refletir idioma e fuso."
		ui_detalhe "A receita para fazer à mão está em ${PA_MAUTIC_CREDENCIAIS}."
		return 1
	fi

	ui_aguardar_ate "Aguardando o Mautic voltar com o cache novo" 300 \
		mautic_container_saudavel mautic_web || return 1
}

# mautic_container_saudavel <servico>
mautic_container_saudavel() {
	local servico="$1"
	local id

	id="$(mautic_compose ps -q "$servico" 2>/dev/null)"
	[[ -n "$id" ]] || return 1

	local estado
	estado="$(docker inspect --format '{{.State.Health.Status}}' "$id" 2>/dev/null)"

	[[ "$estado" == "healthy" ]]
}

# mautic_imagens_presentes
#
# Verdadeiro quando todas as imagens do compose já estão nesta
# máquina.
mautic_imagens_presentes() {
	local imagem
	while IFS= read -r imagem; do
		[[ -n "$imagem" ]] || continue
		docker image inspect "$imagem" >/dev/null 2>&1 || return 1
	done < <(mautic_compose config --images 2>/dev/null)
}

# mautic_baixar_imagens
#
# Baixa as imagens antes de subir qualquer coisa, com o progresso
# na tela. Até 2026-10-22 o download acontecia dentro do `up -d`,
# com a saída descartada: 626 MB do Mautic e 104 MB do MariaDB
# (comprimidos, Docker Hub, amd64) com a tela parada num "Subindo o
# banco de dados", o que convida ao Ctrl-C.
#
# Sem rede mas com as imagens já presentes, segue com aviso: o
# `up -d` usa o que está aqui.
mautic_baixar_imagens() {
	ui_passo "Baixando as imagens do Mautic e do banco"
	ui_detalhe "Cerca de 730 MB na primeira vez. Pode levar alguns minutos,"
	ui_detalhe "e o progresso aparece logo abaixo."
	ui_detalhe "A VPS pode ficar lenta enquanto isso. Se o terminal cair, entre"
	ui_detalhe "de novo e rode o mesmo comando: a instalação continua de onde parou."

	if mautic_compose pull; then
		ui_ok "Imagens prontas"
		return 0
	fi

	if mautic_imagens_presentes; then
		ui_aviso "Não consegui conferir se há imagem mais nova; uso as que já estão aqui."
		return 0
	fi

	ui_fatal \
		"Não consegui baixar as imagens do Mautic." \
		"Nenhum container foi criado. Confira a conexão da VPS com" \
		"o Docker Hub e rode este instalador de novo. Para ver o erro:" \
		"" \
		"    cd ${PA_MAUTIC_DIR} && docker compose pull"
}

# mautic_subir_banco
mautic_subir_banco() {
	ui_passo "Subindo o banco de dados"

	mautic_compose up -d mariadb >/dev/null 2>&1 ||
		ui_fatal \
			"Falha ao subir o MariaDB." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mariadb"

	ui_aguardar_ate "Aguardando o banco aceitar conexão" 180 \
		mautic_container_saudavel mariadb ||
		ui_fatal \
			"O banco subiu mas não ficou saudável." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mariadb"
}

# mautic_subir_web
#
# Espera o healthcheck do mautic_web, que o template passou a ter
# depois do teste. Medido lá: healthy em 45s.
#
# Enquanto o Mautic não está instalado, ele sobe SEM rota no Traefik
# (PLAYAHEAD_PUBLICAR=false, lido pelo label traefik.enable do
# compose). Achado da auditoria de segurança de 2026-11-11: do
# instante em que o container sobe até o mautic:install terminar, o
# assistente web do Mautic respondia no domínio público, com os dados
# do banco já preenchidos pelas variáveis de ambiente. Quem chegasse
# primeiro criava o administrador, e há robôs que acompanham os
# registros públicos de certificados novos justamente para isso. A
# instalação inteira acontece por dentro do container, e a rota só é
# ligada depois, em mautic_subir_resto.
#
# Com --wizard não há como: quem conclui a instalação é a pessoa,
# pelo navegador. O aviso disso sai no main_instalar.
mautic_subir_web() {
	ui_passo "Subindo o Mautic"

	local publicar="true"
	if [[ "${PA_WIZARD:-0}" -eq 0 ]] && ! mautic_site_url_gravado; then
		publicar="false"
		ui_detalhe "Sem endereço público até a instalação terminar."
	fi

	PLAYAHEAD_PUBLICAR="$publicar" mautic_compose up -d mautic_web >/dev/null 2>&1 ||
		ui_fatal \
			"Falha ao subir o mautic_web." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_web"

	ui_aguardar_ate "Aguardando o Mautic responder" 300 \
		mautic_container_saudavel mautic_web ||
		ui_fatal \
			"O Mautic subiu mas não respondeu no tempo esperado." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_web"
}

# mautic_subir_resto
#
# Cron e worker só agora. Com depends_on: service_started eles
# subiriam antes de o banco estar instalado e ficariam em laço de
# erro, queimando CPU e poluindo o log justamente na hora em que
# a pessoa está olhando a tela.
#
# É também aqui que o Mautic ganha o endereço público: o `up -d` sem
# PLAYAHEAD_PUBLICAR recria o container da web com a rota do Traefik
# ligada (ver mautic_subir_web).
#
# O container novo joga fora o cache que veio na imagem e monta outro
# antes de atender, já com o endereço do site, o idioma e o fuso. É
# isso que faz o painel abrir em português e o cookie de login sair
# com "secure". Quando o `up -d` não recria a web, que é o caso de
# uma retomada com o Mautic já publicado, o que a retomada acabou de
# gravar só aparece depois de reiniciar, e a função reinicia.
mautic_subir_resto() {
	ui_passo "Publicando o Mautic e subindo o agendador e os workers"

	local web_antes web_depois
	web_antes="$(mautic_compose ps -q mautic_web 2>/dev/null || true)"

	mautic_compose up -d >/dev/null 2>&1 ||
		ui_fatal \
			"Falha ao subir cron e worker." \
			"O Mautic já está instalado; isto afeta campanhas e envios." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_cron"

	web_depois="$(mautic_compose ps -q mautic_web 2>/dev/null || true)"

	ui_aguardar_ate "Aguardando o Mautic responder" 300 \
		mautic_container_saudavel mautic_web ||
		ui_fatal \
			"O Mautic não voltou depois de ganhar o endereço público." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_web"

	# Com --wizard fica de fora: ainda não há site_url para compilar.
	if [[ "${PA_WIZARD:-0}" -eq 0 && -n "$web_antes" && "$web_antes" == "$web_depois" ]]; then
		mautic_limpar_cache || true
	fi

	ui_ok "Mautic, agendador e workers no ar"
}

# mautic_workers_com_limite
#
# Verdadeiro quando os workers vão encerrar sozinhos de tempos em
# tempos. Na instalação normal confere o processo em execução; com
# --wizard confere só o supervisord.conf, porque a imagem segura os
# workers até o assistente web terminar e ainda não há processo.
mautic_workers_com_limite() {
	if [[ "$PA_WIZARD" -eq 1 ]]; then
		mautic_compose exec -T mautic_worker \
			grep -q -- '--time-limit=' /etc/supervisor/conf.d/supervisord.conf
		return
	fi

	mautic_compose exec -T mautic_worker ps -eo args 2>/dev/null |
		grep -q -- 'messenger:consume email --time-limit='
}

# mautic_conferir_workers
#
# Segunda proteção do --time-limit acrescentado no entrypoint do
# mautic_worker (o motivo está no comentário dele, no compose).
#
# Aquela linha falha para o lado seguro: se uma versão nova da
# imagem mudar o supervisord.conf, ela não altera nada e o worker
# roda como antes. Só que "como antes" é o defeito medido em
# 2026-10-20: o SMTP trocado no painel não chega ao worker, o
# e-mail vai para o endereço antigo e o histórico do contato diz
# que foi enviado. Por isso a falha não pode ficar só no log do
# container, onde ninguém olha. Avisa e segue: o Mautic está no ar.
mautic_conferir_workers() {
	if ui_aguardar_ate "Conferindo se os workers releem a configuração" 90 \
		mautic_workers_com_limite; then
		return 0
	fi

	ui_aviso "Os workers subiram sem --time-limit."
	ui_detalhe "Sem ele, um SMTP trocado no painel só passa a valer"
	ui_detalhe "depois de reiniciar o worker:"
	ui_detalhe ""
	ui_detalhe "    cd ${PA_MAUTIC_DIR} && docker compose restart mautic_worker"
	ui_detalhe ""
	ui_detalhe "Causa provável: a imagem do Mautic mudou o supervisord.conf."
	ui_detalhe "    docker compose logs mautic_worker | grep playahead"
}

# ------------------------------------------------------------
# Conclusão da instalação
# ------------------------------------------------------------

# mautic_ja_instalado
#
# O teste B14 mostrou o sinal confiável: instalação concluída
# grava site_url no local.php. Antes disso o arquivo existe, mas
# só com parâmetros de banco.
# ------------------------------------------------------------
# Proxy confiável
# ------------------------------------------------------------

# mautic_gravar_proxies
#
# Sem este passo o site não abre: laço de redirecionamento.
#
# O Traefik termina o TLS e conversa com o Apache em HTTP,
# avisando por X-Forwarded-Proto que a conexão original era
# HTTPS. Para o Symfony acreditar nesse cabeçalho, alguém precisa
# ter chamado Request::setTrustedProxies(). Quem chama é o
# docroot/app/middlewares/TrustMiddleware.php, e ele lê a
# configuração pelo ConfigAwareTrait, que faz include de
# config/local.php e de config/parameters_local.php. E nada mais:
# não lê variável de ambiente nenhuma.
#
# Por isso o MAUTIC_TRUSTED_PROXIES do compose não resolve. Ele
# chega no container de injeção de dependência do Symfony, como
# json:resolve:MAUTIC_TRUSTED_PROXIES, mas esse parâmetro não é
# o que configura o HttpFoundation. Medido na VPS: com a variável
# no ambiente e o JSON válido, o ParameterLoader ainda devolvia
# trusted_proxies como array vazio.
#
# O resultado é o pior tipo de falha. O Mautic vê http, compara
# com o site_url https e devolve 301 para https; o navegador
# volta por https, o Traefik encaminha por http outra vez, e o
# laço nunca fecha. O log do Traefik fica limpo, porque o Traefik
# roteou certo.
#
# Gravar em parameters_local.php, e não em local.php, é
# deliberado. O ConfigAwareTrait mescla o parameters_local por
# cima do local, e este arquivo não é reescrito por ninguém: nem
# pelo mautic:install, nem pelo assistente web, nem pelo "salvar
# configuração" do painel, que reescrevem o local.php e não
# conhecem esta chave. Em local.php a correção sobreviveria à
# instalação e morreria no dia em que a pessoa salvasse qualquer
# ajuste na interface.
#
# Roda antes da instalação de propósito, para valer também no
# caminho do --wizard, onde o site_url só é gravado no fim.
# Verificado que não precisa de cache limpo: o middleware lê o
# arquivo a cada requisição.
mautic_gravar_proxies() {
	ui_passo "Autorizando o Traefik como proxy confiável"

	if ! mautic_php_stdin <<PHP
<?php
\$arquivo = 'config/parameters_local.php';
\$chave = "\t'trusted_proxies' => array('${PA_MAUTIC_PROXY_CONFIAVEL}'),\n";

if (!file_exists(\$arquivo)) {
    \$conteudo = '<?php' . "\n\n" . '\$parameters = array(' . "\n"
        . \$chave . ');' . "\n";

    exit(file_put_contents(\$arquivo, \$conteudo) === false ? 1 : 0);
}

\$texto = file_get_contents(\$arquivo);
if (\$texto === false) {
    exit(1);
}

if (preg_match("/'trusted_proxies'\s*=>/", \$texto)) {
    exit(0);
}

\$novo = preg_replace(
    '/\n\);\s*\$/',
    "\n" . \$chave . ");\n",
    \$texto,
    1,
    \$trocas
);

exit((\$trocas === 0 || file_put_contents(\$arquivo, \$novo) === false) ? 1 : 0);
PHP
	then
		ui_erro "Não consegui autorizar o Traefik como proxy confiável."
		ui_vazio
		ui_info "Sem isso o domínio entra em laço de redirecionamento, e"
		ui_info "o navegador mostra ERR_TOO_MANY_REDIRECTS."
		ui_vazio
		ui_info "Para fazer à mão, crie o arquivo dentro do container:"
		ui_detalhe "cd ${PA_MAUTIC_DIR}"
		ui_detalhe "docker compose exec -u www-data mautic_web \\"
		ui_detalhe "  nano config/parameters_local.php"
		ui_vazio
		ui_info "com este conteúdo:"
		ui_detalhe "<?php"
		ui_detalhe "\$parameters = array("
		ui_detalhe "  'trusted_proxies' => array('${PA_MAUTIC_PROXY_CONFIAVEL}'),"
		ui_detalhe ");"
		ui_vazio
		return 1
	fi

	ui_ok "Proxy confiável gravado em config/parameters_local.php"
}

mautic_ja_instalado() {
	mautic_compose exec -T -w "$PA_MAUTIC_WORKDIR" mautic_web \
		grep -q "site_url" config/local.php 2>/dev/null
}

# mautic_instalar <dominio> <email_admin>
#
# Duas coisas aqui não são escolha de estilo, e sim resultado de
# teste:
#
#   -d date.timezone=UTC   Sem isso o instalador reprova em
#                          "Your default timezone is not supported
#                          by PHP". A checagem do Symfony monta a
#                          lista de fusos aceitos a partir de
#                          DateTimeZone::listAbbreviations(), onde
#                          nenhum fuso brasileiro aparece desde o
#                          fim do horário de verão em 2019. O
#                          override vale só para este processo; a
#                          aplicação segue em America/Sao_Paulo.
#
#   --admin_password       O comando não lê stdin e não existe
#                          mautic:user:create. Testado: omitir a
#                          senha faz abortar com "[password] A
#                          value is required". Não há alternativa
#                          no Mautic 7.
#
#   sync-metadata-storage  Cria a tabela `migrations` antes da
#                          instalação. O último passo do
#                          mautic:install (InstallService::
#                          finalMigrationStep) roda
#                          `doctrine:migrations:version --add --all`
#                          para marcar as 104 migrações como já
#                          feitas, mas a tabela não existe nessa
#                          hora: o comando falha com "The metadata
#                          storage is not initialized", e o
#                          instalador descarta a saída sem conferir.
#                          A instalação termina com sucesso e com
#                          as 104 pendentes.
#
#                          O preço aparece na primeira vez que a
#                          web reinicia, num reboot ou numa troca
#                          de imagem: o entrypoint da imagem roda
#                          `doctrine:migrations:migrate`. Medido em
#                          2026-10-20: 84 migrações puladas por
#                          pré-checagem, que continuam pendentes e
#                          voltam a ser checadas a cada subida
#                          (cerca de 40 s com o site em 404), e 11
#                          que rodaram 51 comandos SQL num banco já
#                          atualizado, entre eles conversão de
#                          charset e recriação de índices. Numa
#                          base com meses de contatos, isso roda
#                          durante a subida.
#
#                          A imagem oficial faz a mesma coisa no
#                          caminho dela de dados de teste: sync
#                          antes do mautic:install.
mautic_instalar() {
	local dominio="$1"
	local email_admin="$2"

	if mautic_ja_instalado; then
		ui_ok "O Mautic já está instalado; não vou reinstalar por cima"
		# Lida pelo bloco final em main.sh.
		# shellcheck disable=SC2034
		PA_MAUTIC_JA_INSTALADO=1
		return 0
	fi

	ui_passo "Concluindo a instalação do Mautic"

	PA_MAUTIC_SENHA_ADMIN="$(mautic_gerar_senha)"

	if ! mautic_console doctrine:migrations:sync-metadata-storage; then
		ui_fatal \
			"Não consegui preparar a tabela de migrações do banco." \
			"Nada foi derrubado. Para ver o erro completo:" \
			"" \
			"    cd ${PA_MAUTIC_DIR}" \
			"    docker compose exec -u www-data -w ${PA_MAUTIC_WORKDIR} \\" \
			"      mautic_web php bin/console doctrine:migrations:sync-metadata-storage"
	fi

	if ! mautic_console mautic:install \
		--admin_firstname="$PA_MAUTIC_ADMIN_NOME" \
		--admin_lastname="$PA_MAUTIC_ADMIN_SOBRENOME" \
		--admin_email="$email_admin" \
		--admin_password="$PA_MAUTIC_SENHA_ADMIN" \
		--force \
		"https://${dominio}"; then

		ui_fatal \
			"A instalação do Mautic falhou." \
			"Nada foi derrubado. Para ver o erro completo:" \
			"" \
			"    cd ${PA_MAUTIC_DIR}" \
			"    docker compose exec -u www-data -w ${PA_MAUTIC_WORKDIR} \\" \
			"      mautic_web php -d date.timezone=UTC \\" \
			"      bin/console mautic:install --force https://${dominio}"
	fi

	ui_ok "Instalação concluída"

	# O mautic:install não confere o passo das migrações, então a
	# conferência fica aqui. Avisa e segue: o Mautic funciona, e o
	# problema só aparece na próxima subida da web.
	if mautic_console doctrine:migrations:up-to-date; then
		ui_ok "Migrações do banco registradas"
	else
		ui_aviso "Ficaram migrações do banco sem registro."
		ui_detalhe "Na próxima vez que a web reiniciar, ela vai tentar"
		ui_detalhe "aplicá-las de novo. Para conferir:"
		ui_detalhe ""
		ui_detalhe "    cd ${PA_MAUTIC_DIR}"
		ui_detalhe "    docker compose exec -u www-data -w ${PA_MAUTIC_WORKDIR} \\"
		ui_detalhe "      mautic_web php bin/console doctrine:migrations:status"
	fi
}

# ------------------------------------------------------------
# Idioma e configuração regional
#
# O Mautic nasce em inglês e com o fuso que o processo do
# instalador usou. Os dois se resolvem depois da instalação, e os
# dois precisam de cache refeito para aparecer na tela.
# ------------------------------------------------------------

# mautic_idioma_existe <codigo>
#
# Confere o código contra o manifesto oficial antes de baixar, só
# para a mensagem de erro poder ser específica. Manifesto fora do
# ar não impede nada: o download seguinte fala por si.
mautic_idioma_existe() {
	local codigo="$1"

	local manifesto
	manifesto="$(curl -fsSL --max-time 20 "$PA_MAUTIC_LANG_MANIFEST" 2>/dev/null || true)"

	[[ -n "$manifesto" ]] || return 0

	printf '%s' "$manifesto" | grep -qF "\"locale\": \"${codigo}\""
}

# mautic_instalar_idioma <codigo>
#
# Baixa e extrai o pacote de idioma.
#
# Tudo acontece dentro do container e como www-data, de propósito:
# `unzip` não existe no Ubuntu limpo, mas a imagem tem PHP com
# ZipArchive; e extrair como www-data já deixa o dono certo, sem
# um chown depois. O zip oficial já vem com o diretório do idioma
# na raiz, então extrair em translations/ basta.
#
# Falha aqui é aviso, não erro: o Mautic funciona em inglês.
mautic_instalar_idioma() {
	local codigo="$1"

	case "$codigo" in
		en | en_US)
			ui_ok "Idioma inglês: o Mautic já vem com ele"
			return 0
			;;
	esac

	ui_passo "Instalando o idioma ${codigo}"
	ui_detalhe "O pacote vem de language-packs.mautic.com, o servidor de"
	ui_detalhe "idiomas do Mautic. Nada desta máquina é enviado."

	if ! mautic_idioma_existe "$codigo"; then
		ui_aviso "\"${codigo}\" não está na lista oficial de idiomas."
		ui_detalhe "Veja os códigos válidos em ${PA_MAUTIC_LANG_MANIFEST}"
		ui_detalhe "Seguindo em inglês."
		return 1
	fi

	# Nome com um trecho aleatório: o /tmp do container é de todos os
	# processos dele, e um nome fixo poderia ser ocupado antes.
	local zip
	zip="/tmp/pa-idioma.$(openssl rand -hex 8).zip"

	if ! mautic_compose exec -T -u www-data mautic_web \
		curl -fsSL --max-time 90 -o "$zip" \
		"${PA_MAUTIC_LANG_BASE}${codigo}.zip" >/dev/null 2>&1; then

		ui_aviso "Não consegui baixar o pacote de idioma ${codigo}."
		ui_detalhe "Seguindo em inglês. Dá para instalar depois pelo painel,"
		ui_detalhe "em Configurações."
		return 1
	fi

	# Antes de extrair, confere o que o zip traz. O pacote oficial só
	# tem uma pasta, com o código do idioma. Um zip com outra coisa
	# (um .htaccess na raiz, um caminho com "..") poderia desligar a
	# proteção de docroot/translations ou gravar fora dela, então é
	# recusado inteiro.
	if ! mautic_php_stdin "PA_ZIP=${zip}" "PA_IDIOMA=${codigo}" <<'PHP' >/dev/null 2>&1; then
<?php
$zip = new ZipArchive();
if ($zip->open(getenv('PA_ZIP')) !== true) {
    exit(1);
}
$pasta = getenv('PA_IDIOMA') . '/';
for ($i = 0; $i < $zip->numFiles; $i++) {
    $nome = $zip->getNameIndex($i);
    if ($nome === false
        || strncmp($nome, $pasta, strlen($pasta)) !== 0
        || strpos($nome, '..') !== false
        || strpos($nome, '\\') !== false
        || strtolower(basename($nome)) === '.htaccess') {
        exit(1);
    }
}
$ok = $zip->extractTo('docroot/translations/');
$zip->close();
exit($ok ? 0 : 1);
PHP
		ui_aviso "Baixei o pacote de idioma mas não consegui extrair."
		ui_detalhe "Seguindo em inglês."
		mautic_compose exec -T -u www-data mautic_web \
			rm -f "$zip" >/dev/null 2>&1 || true
		return 1
	fi

	mautic_compose exec -T -u www-data mautic_web \
		rm -f "$zip" >/dev/null 2>&1 || true

	ui_ok "Idioma ${codigo} instalado"
}

# mautic_gravar_config <idioma> <fuso>
#
# Grava idioma e fuso no config/local.php.
#
# O fuso precisa deste passo por causa do contorno do instalador:
# ele roda com `-d date.timezone=UTC` para passar na checagem de
# requisitos, e o Mautic guarda esse UTC como fuso padrão da
# aplicação. Sem corrigir depois, horário de campanha e relatório
# saem em UTC.
#
# A edição é por substituição no texto, não por include e
# var_export: o local.php guarda a senha do banco e outras chaves
# que não têm por que passar por um round-trip. Chave ausente é
# inserida antes do fecho do array.
mautic_gravar_config() {
	local idioma="$1"
	local fuso="$2"

	ui_passo "Gravando idioma e fuso na configuração"

	# Heredoc citado: nada do bash entra no texto do PHP. O idioma e
	# o fuso chegam por variável de ambiente, e o próprio PHP recusa o
	# que não tiver cara de código de idioma e de fuso, para o valor
	# nunca virar outra coisa dentro do local.php.
	if ! mautic_php_stdin "PA_IDIOMA=${idioma}" "PA_FUSO=${fuso}" <<'PHP'
<?php
$arquivo = 'config/local.php';
$valores = [
    'locale'           => (string) getenv('PA_IDIOMA'),
    'default_timezone' => (string) getenv('PA_FUSO'),
];

foreach ($valores as $valor) {
    if (!preg_match('/^[A-Za-z0-9_+\/-]{2,64}$/', $valor)) {
        exit(1);
    }
}

$texto = file_get_contents($arquivo);
if ($texto === false) {
    exit(1);
}

foreach ($valores as $chave => $valor) {
    $padrao = "/('" . preg_quote($chave, '/') . "'\s*=>\s*)'[^']*'/";
    $novo = preg_replace_callback(
        $padrao,
        function ($m) use ($valor) {
            return $m[1] . "'" . $valor . "'";
        },
        $texto,
        1,
        $trocas
    );

    if ($trocas > 0) {
        $texto = $novo;
        continue;
    }

    $linha = "\n\t'" . $chave . "' => '" . $valor . "',\n);\n";
    $texto = preg_replace_callback(
        '/\n\);\s*$/',
        function () use ($linha) {
            return $linha;
        },
        $texto,
        1,
        $trocas
    );

    if ($trocas === 0) {
        exit(1);
    }
}

exit(file_put_contents($arquivo, $texto) === false ? 1 : 0);
PHP
	then
		ui_aviso "Não consegui gravar idioma e fuso na configuração."
		ui_detalhe "O Mautic funciona, mas em inglês e com fuso UTC."
		ui_detalhe "Ajuste no painel, em Configurações."
		return 1
	fi

	ui_ok "Idioma ${idioma} e fuso ${fuso} gravados"
}

# mautic_regionalizar <idioma> <fuso>
#
# Pacote de idioma e configuração. Os dois só aparecem na tela depois
# de o cache ser refeito, e quem refaz é o mautic_subir_resto: o
# container que ganha o endereço público nasce sem o cache da imagem
# e monta outro, já com o que foi gravado aqui.
mautic_regionalizar() {
	local idioma="$1"
	local fuso="$2"

	mautic_instalar_idioma "$idioma" || idioma="en_US"
	mautic_gravar_config "$idioma" "$fuso" || true
}

# ------------------------------------------------------------
# Versão do Mautic
# ------------------------------------------------------------

# mautic_versao_da_imagem <imagem>
#
# mautic/mautic:7.2.2-apache vira 7.2.2.
mautic_versao_da_imagem() {
	local tag="${1##*:}"
	printf '%s\n' "${tag%-apache}"
}

# mautic_consultar_mais_nova
#
# Ecoa a tag mais nova da linha 7 (ex.: 7.2.3-apache), ou nada.
#
# O filtro é ancorado, e não "começa com 7": existem tags como
# 7.2.2-20261026-apache e 7.0.0-beta-apache, que não são versões a
# oferecer. A ordem é por número de versão (sort -V), e não pela
# data, porque uma 7.1.x reconstruída hoje teria data mais nova que
# a 7.2.2. Nunca a tag latest: um dia ela pula para o Mautic 8.
#
# O JSON é lido com grep, porque jq não vem no Ubuntu limpo. Se o
# formato mudar, o grep não acha nada e a função ecoa vazio, que é
# o mesmo caminho de uma consulta que falhou.
mautic_consultar_mais_nova() {
	curl -fsS --max-time 5 "$PA_MAUTIC_HUB_TAGS" 2>/dev/null |
		grep -o '"name": *"[^"]*"' |
		sed -E 's/"name": *"([^"]*)"/\1/' |
		grep -E '^7\.[0-9]+\.[0-9]+-apache$' |
		sort -V | tail -n 1 || true
}

# mautic_versao_maior <a> <b>
#
# Verdadeiro quando a é mais nova que b.
mautic_versao_maior() {
	[[ "$1" != "$2" ]] &&
		[[ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" == "$1" ]]
}

# mautic_escolher_versao
#
# Política de versões do CLAUDE.md: recomendada (testada, padrão do
# Enter) ou mais nova da mesma linha (sem teste, por conta da
# pessoa). A consulta ao Docker Hub é anunciada na tela, como as
# outras consultas a terceiros do script. Consulta falhando ou sem
# versão mais nova, não há pergunta e a recomendada segue.
mautic_escolher_versao() {
	local recomendada nova tag
	recomendada="$(mautic_versao_da_imagem "$PA_MAUTIC_IMAGEM_RECOMENDADA")"

	ui_vazio
	ui_info "Consultando o Docker Hub (hub.docker.com) para ver se há Mautic 7"
	ui_info "mais novo que o ${recomendada}, a versão testada pela Play Ahead."
	ui_detalhe "Só lê a lista pública de versões; nada desta máquina é enviado."

	tag="$(mautic_consultar_mais_nova)"

	if [[ -z "$tag" ]]; then
		ui_aviso "Não consegui consultar o Docker Hub; fica a versão recomendada."
		[[ "$PA_MAUTIC_VERSAO_FLAG" == "mais-nova" ]] &&
			ui_detalhe "O --versao=mais-nova não tem efeito sem a consulta."
		PA_MAUTIC_VERSAO_ESCOLHA="recomendada"
		return 0
	fi

	nova="$(mautic_versao_da_imagem "$tag")"

	if ! mautic_versao_maior "$nova" "$recomendada"; then
		ui_ok "A versão recomendada (${recomendada}) é a mais nova da linha 7"
		PA_MAUTIC_VERSAO_ESCOLHA="recomendada"
		return 0
	fi

	local escolha="${PA_MAUTIC_VERSAO_FLAG:-}"

	if [[ -z "$escolha" ]]; then
		if ! ui_interativo; then
			escolha="recomendada"
		else
			local opcao_recomendada="Recomendada: Mautic ${recomendada}, testada pela Play Ahead"
			local opcao_nova="Mais nova: Mautic ${nova}, sem teste, por sua conta"
			# O nome não pode ser "resposta": o ui_escolher recebe a
			# variável por referência e tem uma local com esse nome, e
			# a escolha iria para a dele. Medido: a opção 2 voltava 1.
			local versao_escolhida=""
			ui_escolher versao_escolhida "Qual versão do Mautic instalar?" \
				"$opcao_recomendada" "$opcao_nova"
			escolha="recomendada"
			[[ "$versao_escolhida" == "$opcao_nova" ]] && escolha="mais-nova"
		fi
	fi

	PA_MAUTIC_VERSAO_ESCOLHA="$escolha"

	if [[ "$escolha" == "mais-nova" ]]; then
		PA_MAUTIC_IMAGEM="mautic/mautic:${tag}"
		ui_aviso "Mautic ${nova} não passou pelo teste da Play Ahead."
		ui_detalhe "Se algo der errado, a versão testada é a ${recomendada}."
	else
		ui_ok "Fica a versão recomendada, ${recomendada}"
		ui_detalhe "Existe a ${nova}, ainda sem teste da Play Ahead."
	fi
}

# mautic_compose_definir_imagem
#
# Troca o padrão da imagem do Mautic no compose instalado pela
# escolhida, quando ela não é a recomendada. Mesmo jeito do
# certresolver: o template não muda, e o build segue conferindo o
# embutido byte a byte. Para se não achar o padrão, em vez de
# instalar uma versão e anunciar outra.
mautic_compose_definir_imagem() {
	[[ "$PA_MAUTIC_IMAGEM" != "$PA_MAUTIC_IMAGEM_RECOMENDADA" ]] || return 0

	local antes="\${MAUTIC_IMAGE:-${PA_MAUTIC_IMAGEM_RECOMENDADA}}"
	local depois="\${MAUTIC_IMAGE:-${PA_MAUTIC_IMAGEM}}"

	grep -qF -- "$antes" "$PA_MAUTIC_COMPOSE" ||
		ui_fatal \
			"Não achei a imagem recomendada no compose para trocar." \
			"Sinal de que o template mudou e esta função não acompanhou."

	sed -i "s|${antes//\$/\\\$}|${depois//\$/\\\$}|g" "$PA_MAUTIC_COMPOSE"

	if grep -qF -- "$antes" "$PA_MAUTIC_COMPOSE" ||
		! grep -qF -- "$depois" "$PA_MAUTIC_COMPOSE"; then
		ui_fatal \
			"Não consegui trocar a imagem do Mautic no compose." \
			"Confira ${PA_MAUTIC_COMPOSE} antes de rodar de novo."
	fi
}

# mautic_descrever_versao
#
# Uma linha para o resumo, o bloco final e o credenciais.txt.
mautic_descrever_versao() {
	local versao
	versao="$(mautic_versao_da_imagem "$PA_MAUTIC_IMAGEM")"
	case "$PA_MAUTIC_VERSAO_ESCOLHA" in
		mais-nova) printf '%s (mais nova, sem teste da Play Ahead)\n' "$versao" ;;
		em-andamento) printf '%s (a da instalação em andamento)\n' "$versao" ;;
		*) printf '%s (recomendada, testada pela Play Ahead)\n' "$versao" ;;
	esac
}

# ------------------------------------------------------------
# Saída SMTP
# ------------------------------------------------------------

# Host do Amazon SES usado só para abrir a conexão. Qualquer região
# serve: o que se mede é se o provedor da VPS deixa a porta sair.
PA_SMTP_HOST_TESTE="email-smtp.us-east-1.amazonaws.com"

# Preenchidos por mautic_testar_smtp: aberta, bloqueada ou
# desconhecida (sem DNS, não deu para testar).
PA_SMTP_587=""
PA_SMTP_2587=""

# mautic_porta_sai <host> <porta>
#
# Só abre a conexão TCP e fecha. Nada é enviado. Usa o /dev/tcp do
# bash porque nc e telnet não são garantidos no Ubuntu limpo.
#
# Medido na DigitalOcean em 2026-10-20: a porta bloqueada não
# recusa, simplesmente não responde, e por isso o timeout é o que
# decide. A aberta conecta na hora.
mautic_porta_sai() {
	local host="$1"
	local porta="$2"

	timeout 5 bash -c "exec 3<>/dev/tcp/${host}/${porta}" 2>/dev/null
}

# mautic_testar_smtp
#
# A DigitalOcean bloqueia a saída nas portas 25, 465 e 587, que são
# as que todo tutorial de SMTP manda usar. O painel do Mautic aceita
# a configuração, o envio falha, e o histórico do contato diz "Email
# Enviado". O SES também atende nas portas 2587 (STARTTLS) e 2465,
# que passam. Medido na VPS de teste: 25, 465 e 587 sem resposta;
# 2465 e 2587 abertas.
#
# O script não configura SMTP (ver "Fora de escopo" no CLAUDE.md).
# Ele só mede e diz qual porta usar, porque esta é a primeira coisa
# que a pessoa vai fazer depois de instalar, e a falha é silenciosa.
#
# A conexão vai a um servidor da Amazon, e isso é dito na tela: a
# documentação promete que o script não envia nada sem avisar.
mautic_testar_smtp() {
	ui_passo "Testando a saída de e-mail (SMTP) desta VPS"
	ui_detalhe "Só abre uma conexão com ${PA_SMTP_HOST_TESTE},"
	ui_detalhe "o servidor do Amazon SES, e fecha. Nada é enviado."

	if ! getent hosts "$PA_SMTP_HOST_TESTE" >/dev/null 2>&1; then
		PA_SMTP_587="desconhecida"
		PA_SMTP_2587="desconhecida"
		ui_aviso "Não consegui resolver ${PA_SMTP_HOST_TESTE}; teste pulado."
		return 0
	fi

	PA_SMTP_587="bloqueada"
	PA_SMTP_2587="bloqueada"
	mautic_porta_sai "$PA_SMTP_HOST_TESTE" 587 && PA_SMTP_587="aberta"
	mautic_porta_sai "$PA_SMTP_HOST_TESTE" 2587 && PA_SMTP_2587="aberta"

	if [[ "$PA_SMTP_587" == "aberta" ]]; then
		ui_ok "Saída pela porta 587 liberada"
		return 0
	fi

	if [[ "$PA_SMTP_2587" == "aberta" ]]; then
		ui_aviso "Esta VPS não consegue sair pela porta 587."
		ui_detalhe "É bloqueio do provedor (a DigitalOcean bloqueia 25, 465 e 587)."
		ui_detalhe "No Amazon SES, use a porta 2587 (STARTTLS) no painel do Mautic."
		return 0
	fi

	ui_aviso "Esta VPS não consegue sair nem pela porta 587 nem pela 2587."
	ui_detalhe "Nenhum envio por SMTP vai funcionar daqui. Peça ao provedor"
	ui_detalhe "a liberação da saída SMTP antes de configurar o e-mail."
}

# ------------------------------------------------------------
# Credenciais
# ------------------------------------------------------------

# mautic_gravar_credenciais <dominio> <email_admin>
#
# Arquivo com chmod 600, que não é apagado automaticamente.
#
# O público esquece o terminal aberto e fecha; ficar sem acesso é
# pior que o arquivo local, que está no mesmo servidor onde o
# .env já vive. A senha do admin não está no .env e no banco está
# com hash: se o terminal se perder, ela se perde junto.
mautic_gravar_credenciais() {
	local dominio="$1"
	local email_admin="$2"

	local mascara_antiga
	mascara_antiga="$(umask)"
	umask 077

	{
		printf '============================================================\n'
		printf ' PLAY AHEAD - credenciais do Mautic\n'
		printf ' Gerado em %s\n' "$(date -Is)"
		printf '============================================================\n\n'
		printf 'URL:      https://%s\n\n' "$dominio"

		printf 'VERSÃO\n'
		printf '  Mautic %s\n' "$(mautic_descrever_versao)"
		printf '  imagem: %s\n' "$PA_MAUTIC_IMAGEM"
		printf '  banco:  %s\n' "$PA_MARIADB_IMAGEM"
		printf '  instalador: %s %s\n' "$PA_FERRAMENTA" "$PA_VERSAO"
		[[ -n "$PA_MAUTIC_NOTA_ATUALIZACAO" ]] &&
			printf '  %s\n' "$PA_MAUTIC_NOTA_ATUALIZACAO"
		printf '\n'

		printf 'ADMIN\n'
		printf '  e-mail: %s\n' "$email_admin"
		if [[ -n "$PA_MAUTIC_SENHA_ADMIN" ]]; then
			printf '  senha:  %s\n' "$PA_MAUTIC_SENHA_ADMIN"
		elif [[ "${PA_WIZARD:-0}" -eq 1 ]]; then
			printf '  senha:  (a que você definir no assistente web)\n'
			printf '\n'
			printf '  Terminado o assistente, reinicie o Mautic uma vez, para o\n'
			printf '  cache ser montado com o endereço do site:\n'
			printf '    cd %s && docker compose restart mautic_web\n' "$PA_MAUTIC_DIR"
		else
			printf '  senha:  (definida em instalação anterior)\n'
		fi

		printf '\nBANCO DE DADOS\n'
		printf '  host:    mariadb\n'
		printf '  porta:   3306\n'
		printf '  base:    mautic\n'
		printf '  usuário: mautic\n'
		printf '  senha:   %s\n' "$PA_MAUTIC_SENHA_BANCO"

		printf '\nGuarde estes dados num gerenciador de senhas.\n'
		printf 'Este arquivo não é apagado automaticamente.\n'

		printf '\n'
		printf '============================================================\n'
		printf ' E-MAIL (SMTP)\n'
		printf '============================================================\n\n'
		printf 'Saída desta VPS, medida na instalação:\n'
		printf '  porta 587:  %s\n' "${PA_SMTP_587:-não testada}"
		printf '  porta 2587: %s\n\n' "${PA_SMTP_2587:-não testada}"
		printf 'Vários provedores bloqueiam a saída nas portas 25, 465 e\n'
		printf '587; a DigitalOcean é um deles. No Amazon SES, com a 587\n'
		printf 'bloqueada, use a porta 2587 (STARTTLS) ou a 2465 (TLS).\n\n'
		printf 'Depois de alterar a configuração de e-mail no painel, os\n'
		printf 'workers que fazem o envio passam a usá-la em até 5 minutos,\n'
		printf 'sozinhos. Para valer na hora:\n\n'
		printf '  cd %s\n' "$PA_MAUTIC_DIR"
		printf '  docker compose restart mautic_worker\n\n'
		printf 'Confira o envio pelo log, não pelo histórico do contato: o\n'
		printf 'Mautic marca "Email Enviado" mesmo quando o servidor de\n'
		printf 'e-mail recusou. O log fica em:\n\n'
		printf '  docker compose exec mautic_web ls /var/www/html/var/logs\n'

		printf '\n'
		printf '============================================================\n'
		printf ' LIMPAR O CACHE\n'
		printf '============================================================\n\n'
		printf 'Limpar cache é a primeira coisa que se tenta quando algo\n'
		printf 'estranho acontece. Nesta instalação, limpar o cache do\n'
		printf 'Mautic é reiniciar o serviço da web:\n\n'
		printf '  cd %s\n' "$PA_MAUTIC_DIR"
		printf '  docker compose restart mautic_web\n\n'
		printf 'Ao subir, o container joga o cache fora e monta outro\n'
		printf 'inteiro antes de voltar a atender. Leva cerca de um minuto,\n'
		printf 'e o site fica fora do ar nesse tempo: faça num horário de\n'
		printf 'pouco movimento. Temas e plugins instalados pelo painel não\n'
		printf 'são tocados.\n\n'
		printf 'Não use o cache:clear. Medido: com o site no ar, ele disputa\n'
		printf 'a pasta com o próprio Mautic, falha no meio e pode deixar o\n'
		printf 'site em erro 500.\n\n'
		printf 'Não recrie o container para limpar o cache (up -d com\n'
		printf '%s): temas e plugins instalados pelo painel\n' "--force-recreate"
		printf 'moram dentro dele e se perderiam.\n\n'
		printf 'Comando de console (php bin/console) vai SEMPRE com\n'
		printf '%s. Sem ele o comando roda como root, deixa arquivos\n' "-u www-data"
		printf 'de root no cache, e o Mautic passa a responder 500. Foi\n'
		printf 'medido: 30.737 arquivos de root e o site fora do ar. Se isso\n'
		printf 'já aconteceu, reiniciar também recupera: ao subir, o\n'
		printf 'container devolve os arquivos ao www-data.\n'
	} >"$PA_MAUTIC_CREDENCIAIS"

	umask "$mascara_antiga"
	chmod 600 "$PA_MAUTIC_CREDENCIAIS"

	ui_ok "Credenciais gravadas em ${PA_MAUTIC_CREDENCIAIS}"
}

# ------------------------------------------------------------
# Verificação anti-404
# ------------------------------------------------------------

# mautic_conferir_cookie <dominio>
#
# O cookie de login tem de sair com a marca "secure". O Mautic decide
# isso quando monta o cache, olhando se o endereço do site começa com
# https, e o cache é montado quando o container sobe (ver o entrypoint
# da web, no compose). Se a limpeza do cache não aconteceu, o
# container atende com o cache que veio na imagem, o cookie sai sem a
# marca, e nada mais na tela denuncia. Pode acontecer com uma imagem
# de outro formato, que é o caso de --versao=mais-nova.
#
# Avisa e segue, como as outras conferências do fim.
mautic_conferir_cookie() {
	local dominio="$1"
	local cabecalhos=""

	cabecalhos="$(checks_curl_daqui "$dominio" -skI --max-time 20 "https://${dominio}/s/login" 2>/dev/null)" || true

	# Sem cookie na resposta não há o que conferir.
	grep -qi '^set-cookie:' <<<"$cabecalhos" || return 0

	if grep -qiE '^set-cookie:.*; *secure' <<<"$cabecalhos"; then
		ui_ok "O cookie de login sai marcado como seguro"
		return 0
	fi

	ui_aviso "O cookie de login saiu sem a marca \"secure\"."
	ui_detalhe "O cache do Mautic não foi refeito com o endereço deste site."
	ui_detalhe "Reinicie o Mautic e abra o painel de novo:"
	ui_detalhe "cd ${PA_MAUTIC_DIR} && docker compose restart mautic_web"
	return 1
}

# mautic_verificar_roteamento <dominio>
#
# Sem este passo o modo de falha mais caro do projeto continua
# silencioso: o container sobe, o Mautic funciona, e o domínio não
# serve o Mautic.
#
# SEGUE OS REDIRECIONAMENTOS ATÉ O FIM, e só aceita 200 numa
# página que é reconhecidamente do Mautic.
#
# A versão anterior aceitava 301 e 302 como "roteamento correto", e
# isso custou caro em 2026-09-30: o domínio estava em laço de
# redirecionamento, o site não abria em navegador nenhum, e o
# script declarou sucesso. Um 301 não diz que deu certo, diz só
# que alguém respondeu. Para onde ele aponta é que importa, e o
# destino pode ser o mesmo endereço.
#
# Não derruba nada em caso de falha. Imprime o estado e como
# corrigir, conforme a regra de não haver rollback.
mautic_verificar_roteamento() {
	local dominio="$1"

	ui_passo "Conferindo se o domínio abre o Mautic"

	# Sem plano B com nome fixo em /tmp: um nome previsível, gravado
	# por root, é convite para link simbólico. Sem arquivo temporário
	# não há conferência, e isso é dito.
	local corpo
	if ! corpo="$(mktemp)"; then
		ui_aviso "Não consegui criar um arquivo temporário para a conferência."
		ui_detalhe "Costuma ser disco cheio. Abra no navegador: https://${dominio}"
		return 1
	fi

	local codigo="" url_final="" saltos="" medida=""
	local rc=0
	local lacos=0
	local _tentativa

	for _tentativa in $(seq 1 20); do
		rc=0

		# -L segue os redirecionamentos. O --max-redirs 10 é o que
		# transforma um laço infinito em resposta: o curl para e
		# sai com 47, e é assim que o laço fica detectável.
		medida="$(
			checks_curl_daqui "$dominio" -skL --max-redirs 10 --max-time 20 \
				-o "$corpo" \
				-w '%{http_code}|%{url_effective}|%{num_redirects}' \
				"https://${dominio}/" 2>/dev/null
		)" || rc="$?"

		codigo="${medida%%|*}"
		saltos="${medida##*|}"
		url_final="${medida#*|}"
		url_final="${url_final%|*}"

		# 47 é "Maximum (10) redirects followed". Laço não se
		# resolve com o tempo, então duas medidas bastam: a
		# primeira pode pegar a aplicação ainda subindo.
		if [[ "$rc" -eq 47 ]]; then
			lacos=$((lacos + 1))
			[[ "$lacos" -ge 2 ]] && break
			sleep 6
			continue
		fi

		if [[ "$codigo" == "200" ]] &&
			mautic_pagina_do_mautic "$url_final" "$corpo"; then

			rm -f "$corpo"
			ui_ok "O domínio abre o Mautic"
			ui_detalhe "terminou em ${url_final}, com 200"
			[[ "${saltos:-0}" -gt 0 ]] &&
				ui_detalhe "depois de ${saltos} redirecionamento(s)"

			# A medida acima usa -k para classificar; o certificado
			# é conferido à parte, só agora que o Mautic respondeu.
			traefik_conferir_certificado "$dominio" "$url_final"
			return
		fi

		sleep 6
	done

	local trecho=""
	if [[ -s "$corpo" ]]; then
		trecho="$(tr -d '\000-\037' <"$corpo" | head -c 60)"
	fi
	rm -f "$corpo"

	# ----- laço de redirecionamento -----
	if [[ "$lacos" -ge 2 ]]; then
		ui_erro "O domínio entra em laço de redirecionamento."
		ui_vazio
		ui_info "No navegador isso aparece como ERR_TOO_MANY_REDIRECTS."
		ui_info "O Traefik roteou certo; quem redireciona é o Mautic."
		ui_vazio
		ui_info "Quase sempre é o proxy confiável: o Mautic não sabe"
		ui_info "que a conexão era HTTPS, compara com o site_url e"
		ui_info "manda de volta para HTTPS, sem fim."
		ui_vazio
		ui_info "Confira se o arquivo tem a chave:"
		ui_detalhe "cd ${PA_MAUTIC_DIR}"
		ui_detalhe "docker compose exec -u www-data mautic_web \\"
		ui_detalhe "  cat config/parameters_local.php"
		ui_vazio
		ui_info "Ele precisa conter:"
		ui_detalhe "'trusted_proxies' => array('${PA_MAUTIC_PROXY_CONFIAVEL}'),"
		ui_vazio
		ui_info "Faltando, rode este instalador de novo: ele grava a"
		ui_info "chave e não reinstala nada por cima."
		ui_vazio
		return 1
	fi

	# ----- 404: o Traefik atendeu e não achou o roteador -----
	if [[ "$codigo" == "404" ]]; then
		ui_erro "O Traefik respondeu, mas não roteou para o Mautic."
		ui_vazio
		ui_info "O proxy está no ar e atendeu o domínio, mas não encontrou"
		ui_info "o roteador do Mautic. Quase sempre é nome errado."
		ui_vazio
		ui_info "Valores usados:"
		ui_detalhe "rede         ${PA_TRAEFIK_NETWORK:-<padrão do template>}"
		ui_detalhe "entrypoint   ${PA_TRAEFIK_ENTRYPOINT:-<padrão do template>}"
		ui_detalhe "certresolver ${PA_TRAEFIK_CERTRESOLVER:-<omitido>}"
		ui_vazio
		ui_info "Para corrigir, edite o .env e suba de novo:"
		ui_detalhe "nano ${PA_MAUTIC_ENV}"
		ui_detalhe "cd ${PA_MAUTIC_DIR} && docker compose up -d"
		ui_vazio
		ui_info "Confira os nomes reais com:"
		ui_detalhe "docker inspect <container-do-traefik>"
		ui_vazio
		return 1
	fi

	# ----- 200, mas a página não é do Mautic -----
	if [[ "$codigo" == "200" ]]; then
		ui_aviso "O domínio respondeu 200, mas a página não é do Mautic."
		ui_detalhe "terminou em: ${url_final}"
		[[ -n "$trecho" ]] && ui_detalhe "começa com: ${trecho}"
		ui_vazio
		ui_info "Costuma ser outro site respondendo por este domínio, ou"
		ui_info "o DNS apontando para outro servidor. O Mautic em si"
		ui_info "está no ar dentro da máquina."
		ui_vazio
		return 1
	fi

	# ----- qualquer outra coisa -----
	ui_aviso "O domínio respondeu ${codigo:-nada} em vez de 200."
	[[ -n "$url_final" ]] && ui_detalhe "terminou em: ${url_final}"
	ui_detalhe "O Mautic está no ar dentro da máquina."
	ui_detalhe "Pode ser propagação de DNS ou emissão de certificado,"
	ui_detalhe "que às vezes levam alguns minutos. Tente abrir no"
	ui_detalhe "navegador daqui a pouco: https://${dominio}"
	ui_vazio

	return 1
}

# mautic_pagina_do_mautic <url_final> <arquivo_do_corpo>
#
# Um 200 sozinho não prova nada. O Traefik pode estar servindo
# outro site no mesmo domínio, e um DNS apontado para o servidor
# errado também devolve 200 de outra coisa. Por isso o teste olha
# onde a navegação parou e o que veio no corpo.
#
# São dois destinos legítimos:
#
#   /s/login      instalação concluída, sem sessão. Medido na VPS:
#                 a raiz devolve 302 para /s/dashboard, que devolve
#                 302 para /s/login, que devolve 200.
#   installer     caminho do --wizard, em que a instalação fica
#                 deliberadamente pela metade.
#
# O marcador do corpo é o campo de usuário do formulário de login.
# Procurar a palavra "Mautic" não serviria: ela aparece em
# qualquer página de erro da aplicação, inclusive na de 500.
mautic_pagina_do_mautic() {
	local url="$1"
	local corpo="$2"

	case "$url" in
		*installer*) return 0 ;;
	esac

	[[ -s "$corpo" ]] || return 1

	case "$url" in
		*/s/*)
			grep -q '_username' "$corpo" 2>/dev/null && return 0
			;;
	esac

	return 1
}

# ============================================================
# lib/mautic_atualizar.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/mautic_atualizar.sh
# Modo de atualização do Mautic:
#
#     sudo bash mautic7.sh --atualizar
#
# Leva uma instalação concluída para a versão recomendada deste
# instalador. Nunca para a mais nova, e nunca sozinho: é ação
# pedida, com confirmação na tela.
#
# A ordem é a da regra de ouro do projeto, nada destrutivo:
#
#   1. confere a instalação e diz o que vai mudar;
#   2. baixa as imagens novas, com o site ainda no ar;
#   3. para o Mautic e faz o backup: banco, compose, .env,
#      configuração e os temas e plugins instalados pelo painel;
#   4. só então regrava o compose e sobe a versão nova, que aplica
#      as migrações do banco sozinha;
#   5. confere o resultado e diz onde o backup ficou.
#
# Não há volta automática. A migração do banco não desfaz, e um
# script que tentasse restaurar sozinho no meio de uma falha teria
# de adivinhar em que ponto a falha parou. Em vez disso, qualquer
# saída com erro depois do backup mostra os comandos para restaurar
# e o comando para continuar.
#
# ESTE É O ÚNICO PONTO DO PROJETO QUE SOBRESCREVE O COMPOSE. O
# motivo: a versão recomendada mora no template, e é o único caminho
# para uma instalação antiga receber as correções do compose (o
# --time-limit dos workers, a rotação de log). O compose antigo vai
# para o backup antes. O .env continua nunca sendo sobrescrito.
# ============================================================

# 1 quando o script foi chamado com --atualizar.
PA_ATUALIZAR=0

PA_MAUTIC_BACKUPS="${PA_MAUTIC_DIR}/backups"

# Existe do fim do backup até o fim da atualização. Guarda a pasta
# do backup e as versões de antes, para uma segunda execução seguir
# de onde a primeira parou em vez de fazer outro backup, já de um
# banco pela metade.
PA_MAUTIC_ATUALIZANDO="${PA_MAUTIC_DIR}/.atualizacao-em-andamento"

# O compose novo é gerado aqui, comparado com o instalado, e só vai
# para o lugar depois do backup.
PA_MAUTIC_COMPOSE_NOVO="${PA_MAUTIC_COMPOSE}.novo"

PA_MAUTIC_DOCROOT="${PA_MAUTIC_WORKDIR}/docroot"

# Preenchidas no planejamento.
PA_MAUTIC_BACKUP=""
PA_MAUTIC_VERSAO_DE=""
PA_MARIADB_VERSAO_DE=""
PA_MAUTIC_VERSAO_PARA=""
PA_MARIADB_VERSAO_PARA=""
PA_MAUTIC_COMPOSE_MUDA=0
PA_MAUTIC_ATUALIZACAO_RETOMADA=0
PA_MAUTIC_TEMAS_EXTRAS=()
PA_MAUTIC_PLUGINS_EXTRAS=()

# 1 do fim do backup até o fim da atualização. É o que faz a saída
# com erro mostrar como restaurar.
PA_MAUTIC_TROCANDO=0

# 1 depois que o Mautic foi parado para o backup. Saindo com erro
# antes de qualquer troca, é o que faz a saída ligá-lo de novo.
PA_MAUTIC_PARADO=0

# ------------------------------------------------------------
# Leitura do estado
# ------------------------------------------------------------

# mautic_andamento_valor <chave>
#
# Ecoa um valor do arquivo de atualização em andamento, ou nada.
mautic_andamento_valor() {
	[[ -f "$PA_MAUTIC_ATUALIZANDO" ]] || return 0
	awk -F= -v chave="$1" '$1 == chave { sub(/^[^=]*=/, ""); print; exit }' \
		"$PA_MAUTIC_ATUALIZANDO"
}

# mautic_imagem_em_uso <servico>
#
# A imagem do container do serviço, parado ou não.
mautic_imagem_em_uso() {
	docker_imagem_do_servico "$PA_MAUTIC_DIR" "$1"
}

# mautic_versao_em_uso
#
# A versão do Mautic que está rodando, lida de dentro do container
# e não da tag da imagem: uma instalação antiga pode ter subido com
# a tag flutuante 7-apache, que não diz o número. Com o container
# parado, cai para a tag, quando ela é numerada.
mautic_versao_em_uso() {
	local versao=""
	versao="$(mautic_compose exec -T mautic_web \
		cat "${PA_MAUTIC_DOCROOT}/app/release_metadata.json" 2>/dev/null |
		sed -n 's/.*"version": *"\([0-9][0-9.]*\)".*/\1/p' | head -n 1)" || true

	if [[ -z "$versao" ]]; then
		local imagem
		imagem="$(mautic_imagem_em_uso mautic_web)"
		if [[ "$imagem" =~ ^mautic/mautic:([0-9]+\.[0-9]+\.[0-9]+)-apache$ ]]; then
			versao="${BASH_REMATCH[1]}"
		fi
	fi

	printf '%s\n' "$versao"
}

# mautic_banco_versao_em_uso
#
# A versão do MariaDB que está rodando, perguntada ao próprio banco.
# A senha vai por variável de ambiente (MYSQL_PWD), dentro do
# container, para não aparecer na lista de processos.
mautic_banco_versao_em_uso() {
	local versao=""
	# A expansão acontece dentro do container, não aqui.
	# shellcheck disable=SC2016
	versao="$(mautic_compose exec -T mariadb sh -c \
		'MYSQL_PWD="$MYSQL_PASSWORD" mariadb -N -umautic -e "select version()"' 2>/dev/null |
		sed -n 's/^\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' | head -n 1)" || true

	if [[ -z "$versao" ]]; then
		local imagem
		imagem="$(mautic_imagem_em_uso mariadb)"
		if [[ "$imagem" =~ ^mariadb:([0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
			versao="${BASH_REMATCH[1]}"
		fi
	fi

	printf '%s\n' "$versao"
}

# mautic_tamanho_banco_mb
#
# Tamanho do banco em MB, para a conta do espaço do backup.
mautic_tamanho_banco_mb() {
	local mb=""
	# shellcheck disable=SC2016
	mb="$(mautic_compose exec -T mariadb sh -c \
		'MYSQL_PWD="$MYSQL_PASSWORD" mariadb -N -umautic mautic -e "select coalesce(ceil(sum(data_length + index_length) / 1048576), 0) from information_schema.tables where table_schema = database()"' \
		2>/dev/null | tr -dc '0-9')" || true
	printf '%s\n' "${mb:-0}"
}

# mautic_listar_extras <themes|plugins>
#
# Pastas que não vieram na imagem: tema enviado pelo painel, plugin
# instalado pelo Marketplace. Moram na camada do container, fora de
# qualquer volume, e somem quando ele é recriado.
#
# Quem responde é o `docker diff`, que lista o que o container tem
# de diferente da imagem. Só o primeiro nível, e só nome simples.
mautic_listar_extras() {
	local id prefixo
	id="$(mautic_compose ps -aq mautic_web 2>/dev/null | head -n 1)" || true
	[[ -n "$id" ]] || return 0

	prefixo="A ${PA_MAUTIC_DOCROOT}/$1/"
	docker diff "$id" 2>/dev/null |
		awk -v p="$prefixo" '
			index($0, p) == 1 {
				resto = substr($0, length(p) + 1)
				if (resto ~ /^[A-Za-z0-9._-]+$/) print resto
			}' || true
}

# ------------------------------------------------------------
# Pré-condições
# ------------------------------------------------------------

# mautic_atualizar_exigir_concluida
#
# A atualização só roda sobre instalação concluída, a que tem a
# marca. Nos outros estados ela diz o que fazer antes.
mautic_atualizar_exigir_concluida() {
	local estado
	estado="$(mautic_detectar_estado)"

	case "$estado" in
		concluida) return 0 ;;
		perigoso) mautic_abortar_perigoso ;;
		nada)
			ui_fatal \
				"Não há Mautic instalado por este instalador nesta VPS." \
				"Não encontrei nada em ${PA_MAUTIC_DIR}." \
				"" \
				"Para instalar, rode sem --atualizar:" \
				"" \
				"    sudo bash ${0}"
			;;
		retomar)
			ui_fatal \
				"Há uma instalação que parou antes do fim." \
				"A atualização só roda sobre instalação concluída." \
				"" \
				"Rode sem --atualizar para concluir a instalação:" \
				"" \
				"    sudo bash ${0}" \
				"" \
				"Ela já termina na versão recomendada."
			;;
	esac
}

# mautic_atualizar_conferir_env
#
# O .env pode fixar a imagem (MAUTIC_IMAGE, MARIADB_IMAGE), e ele
# vence o padrão do compose. Como o instalador nunca mexe no .env,
# uma linha dessas apontando para outra versão faria a atualização
# regravar o compose e subir a mesma versão de antes.
mautic_atualizar_conferir_env() {
	local chave fixada recomendada

	for chave in MAUTIC_IMAGE MARIADB_IMAGE; do
		fixada="$(mautic_env_valor "$chave")"
		[[ -n "$fixada" ]] || continue

		recomendada="$PA_MAUTIC_IMAGEM_RECOMENDADA"
		[[ "$chave" == "MARIADB_IMAGE" ]] && recomendada="$PA_MARIADB_IMAGEM"
		[[ "$fixada" == "$recomendada" ]] && continue

		ui_fatal \
			"O .env desta instalação fixa a imagem, e ele vence o compose." \
			"" \
			"    ${chave}=${fixada}" \
			"    recomendada: ${recomendada}" \
			"" \
			"O instalador nunca altera o .env. Para atualizar, apague essa" \
			"linha de ${PA_MAUTIC_ENV}" \
			"e rode de novo. Nada foi alterado."
	done
}

# ------------------------------------------------------------
# Planejamento
# ------------------------------------------------------------

# mautic_atualizar_planejar
#
# Lê o que está instalado, decide o que muda e para quando não há
# nada a fazer ou quando atualizar seria voltar versão. Não altera
# nada além de gravar o compose novo num arquivo ao lado.
mautic_atualizar_planejar() {
	ui_etapa "Conferindo a instalação"

	PA_DOMINIO="$(mautic_env_valor MAUTIC_DOMAIN)"
	if [[ -z "$PA_DOMINIO" ]]; then
		ui_fatal \
			"O .env desta instalação não diz o domínio." \
			"Falta a linha MAUTIC_DOMAIN= em ${PA_MAUTIC_ENV}."
	fi

	mautic_atualizar_conferir_env

	PA_MAUTIC_VERSAO_PARA="$(mautic_versao_da_imagem "$PA_MAUTIC_IMAGEM_RECOMENDADA")"
	PA_MARIADB_VERSAO_PARA="${PA_MARIADB_IMAGEM##*:}"

	# Atualização que parou no meio: o backup já existe e as versões
	# de antes estão anotadas. Ler de novo agora traria a versão de
	# um container que já pode ser o novo.
	if [[ -f "$PA_MAUTIC_ATUALIZANDO" ]]; then
		PA_MAUTIC_BACKUP="$(mautic_andamento_valor backup)"
		if [[ -n "$PA_MAUTIC_BACKUP" && -f "${PA_MAUTIC_BACKUP}/banco.sql.gz" ]]; then
			PA_MAUTIC_ATUALIZACAO_RETOMADA=1
			PA_MAUTIC_VERSAO_DE="$(mautic_andamento_valor mautic_de)"
			PA_MARIADB_VERSAO_DE="$(mautic_andamento_valor mariadb_de)"
		else
			ui_aviso "Havia uma atualização em andamento, mas o backup dela sumiu."
			ui_detalhe "Começo de novo, com um backup novo."
			rm -f "$PA_MAUTIC_ATUALIZANDO"
			PA_MAUTIC_BACKUP=""
		fi
	fi

	if [[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 0 ]]; then
		PA_MAUTIC_VERSAO_DE="$(mautic_versao_em_uso)"
		PA_MARIADB_VERSAO_DE="$(mautic_banco_versao_em_uso)"

		if [[ -z "$PA_MAUTIC_VERSAO_DE" || -z "$PA_MARIADB_VERSAO_DE" ]]; then
			ui_fatal \
				"Não consegui ler a versão que está em uso." \
				"O Mautic e o banco precisam estar no ar para a atualização" \
				"saber de onde está saindo. Suba a stack e rode de novo:" \
				"" \
				"    cd ${PA_MAUTIC_DIR} && docker compose up -d" \
				"" \
				"Nada foi alterado."
		fi

		PA_MAUTIC_BACKUP="${PA_MAUTIC_BACKUPS}/$(date +%Y-%m-%d-%H%M%S)"
	fi

	mautic_atualizar_recusar_volta "Mautic" \
		"$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA" '^7\.'
	mautic_atualizar_recusar_volta "MariaDB" \
		"$PA_MARIADB_VERSAO_DE" "$PA_MARIADB_VERSAO_PARA" '^10\.11\.'

	mautic_gerar_compose_novo
	PA_MAUTIC_COMPOSE_MUDA=1
	cmp -s "$PA_MAUTIC_COMPOSE_NOVO" "$PA_MAUTIC_COMPOSE" && PA_MAUTIC_COMPOSE_MUDA=0

	if [[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 1 ]]; then
		ui_ok "Atualização interrompida encontrada; sigo de onde ela parou"
		ui_detalhe "backup já feito: ${PA_MAUTIC_BACKUP}"
		mapfile -t PA_MAUTIC_TEMAS_EXTRAS < <(mautic_backup_listar temas)
		mapfile -t PA_MAUTIC_PLUGINS_EXTRAS < <(mautic_backup_listar plugins)
		return 0
	fi

	if [[ "$PA_MAUTIC_VERSAO_DE" == "$PA_MAUTIC_VERSAO_PARA" &&
		"$PA_MARIADB_VERSAO_DE" == "$PA_MARIADB_VERSAO_PARA" &&
		"$PA_MAUTIC_COMPOSE_MUDA" -eq 0 ]]; then
		rm -f "$PA_MAUTIC_COMPOSE_NOVO"
		ui_ok "Nada a atualizar"
		ui_detalhe "Mautic ${PA_MAUTIC_VERSAO_DE} e MariaDB ${PA_MARIADB_VERSAO_DE} já são as versões"
		ui_detalhe "recomendadas deste instalador, e o compose está em dia."
		ui_vazio
		ui_info "Nada foi alterado nesta máquina."
		ui_vazio
		exit 0
	fi

	mapfile -t PA_MAUTIC_TEMAS_EXTRAS < <(mautic_listar_extras themes)
	mapfile -t PA_MAUTIC_PLUGINS_EXTRAS < <(mautic_listar_extras plugins)

	ui_ok "Mautic ${PA_MAUTIC_VERSAO_DE} e MariaDB ${PA_MARIADB_VERSAO_DE} em uso"
}

# mautic_atualizar_recusar_volta <nome> <de> <para> <linha>
#
# Para em dois casos em que atualizar faria mal: a versão em uso é
# de outra linha principal, ou é mais nova que a recomendada deste
# instalador. No segundo, "atualizar" seria voltar versão, e o banco
# já migrado não volta.
mautic_atualizar_recusar_volta() {
	local nome="$1" de="$2" para="$3" linha="$4"

	if ! [[ "$de" =~ $linha ]]; then
		ui_fatal \
			"O ${nome} em uso é o ${de}, de outra linha." \
			"Este instalador só atualiza dentro da linha do ${nome} ${para}." \
			"Nada foi alterado."
	fi

	if docker_versao_maior "$de" "$para"; then
		ui_fatal \
			"O ${nome} em uso (${de}) é mais novo que o recomendado deste instalador (${para})." \
			"Atualizar seria voltar versão, e o banco já migrado não volta." \
			"" \
			"Baixe o instalador mais recente e rode a atualização com ele:" \
			"" \
			"    https://get.playahead.com.br/mautic7" \
			"" \
			"Nada foi alterado."
	fi
}

# mautic_gerar_compose_novo
#
# Grava, ao lado do compose instalado, o que este instalador
# gravaria hoje. Sempre com a imagem recomendada. O que a instalação
# decidiu sobre o certresolver é lido do compose antigo: se o label
# não está lá, o novo também sai sem ele.
mautic_gerar_compose_novo() {
	local label='traefik.http.routers.playahead-mautic.tls.certresolver='

	mautic_escrever_template "$PA_MAUTIC_COMPOSE_NOVO" "$PA_TEMPLATE_MAUTIC"

	if ! grep -q -- "^ *- \"${label}" "$PA_MAUTIC_COMPOSE"; then
		mautic_compose_sem_certresolver "$PA_MAUTIC_COMPOSE_NOVO"
	fi
}

# ------------------------------------------------------------
# Espaço em disco
# ------------------------------------------------------------

# mautic_atualizar_conferir_disco
#
# O backup do banco e a imagem nova precisam caber antes de qualquer
# coisa parar. Imagem antiga não é apagada pelo instalador.
mautic_atualizar_conferir_disco() {
	local banco precisa_backup precisa_imagem=0
	banco="$(mautic_tamanho_banco_mb)"
	# O dump comprimido fica bem menor que o banco, mas a conta usa o
	# tamanho cheio: sobrar é melhor que faltar no meio.
	precisa_backup=$((banco + 300))

	[[ "$PA_MARIADB_VERSAO_DE" != "$PA_MARIADB_VERSAO_PARA" ]] && precisa_imagem=600
	[[ "$PA_MAUTIC_VERSAO_DE" != "$PA_MAUTIC_VERSAO_PARA" ]] && precisa_imagem=3000

	local pasta_docker="/var/lib/docker"
	[[ -d "$pasta_docker" ]] || pasta_docker="/var"

	local disco_backup disco_docker livre_backup livre_docker
	read -r disco_backup livre_backup < <(df -Pm "$PA_MAUTIC_DIR" | awk 'NR==2 {print $1, $4}')
	read -r disco_docker livre_docker < <(df -Pm "$pasta_docker" | awk 'NR==2 {print $1, $4}')

	# No mesmo disco, que é o caso de quase toda VPS, as duas contas
	# disputam o mesmo espaço.
	if [[ "$disco_backup" == "$disco_docker" ]]; then
		precisa_backup=$((precisa_backup + precisa_imagem))
		precisa_imagem=0
	fi

	if [[ "$livre_backup" -lt "$precisa_backup" || "$livre_docker" -lt "$precisa_imagem" ]]; then
		ui_fatal \
			"Falta espaço em disco para atualizar com segurança." \
			"" \
			"    banco de dados:   ${banco} MB" \
			"    livre no disco:   ${livre_backup} MB" \
			"    necessário:       $((precisa_backup + precisa_imagem)) MB (backup e imagem nova)" \
			"" \
			"Libere espaço e rode de novo. Nada foi alterado."
	fi

	ui_ok "Espaço em disco: ${livre_backup} MB livres, ${precisa_backup} MB necessários"
}

# ------------------------------------------------------------
# Confirmação
# ------------------------------------------------------------

# mautic_atualizar_descrever <de> <para>
mautic_atualizar_descrever() {
	if [[ "$1" == "$2" ]]; then
		printf '%s (sem mudança)\n' "$1"
	else
		printf '%s para %s\n' "$1" "$2"
	fi
}

# mautic_atualizar_confirmar
#
# Último ponto antes de parar o site. O resumo sai sempre, inclusive
# com --yes. A pergunta tem "não" como resposta do Enter: aqui o
# engano custa o site fora do ar.
mautic_atualizar_confirmar() {
	local acao_compose="sem mudança"
	[[ "$PA_MAUTIC_COMPOSE_MUDA" -eq 1 ]] &&
		acao_compose="regravar a partir deste instalador"

	local situacao="atualização"
	[[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 1 ]] &&
		situacao="continuando a atualização interrompida"

	ui_resumo "Confira antes de atualizar" \
		"Situação" "$situacao" detectado \
		"Domínio" "https://${PA_DOMINIO}" detectado \
		"Mautic" "$(mautic_atualizar_descrever "$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA")" detectado \
		"MariaDB" "$(mautic_atualizar_descrever "$PA_MARIADB_VERSAO_DE" "$PA_MARIADB_VERSAO_PARA")" detectado \
		"Compose" "$acao_compose" detectado \
		"Backup" "$PA_MAUTIC_BACKUP" padrao

	ui_info "O site fica fora do ar durante a troca. Costuma levar"
	ui_info "alguns minutos; com banco grande, mais."
	ui_info "A migração do banco não tem volta automática: o caminho de"
	ui_info "volta é o backup, feito antes de qualquer troca."

	mautic_atualizar_avisar_compose
	mautic_atualizar_avisar_extras
	ui_vazio

	ui_interativo || return 0

	if ui_confirmar "Posso atualizar?" 0; then
		return 0
	fi

	rm -f "$PA_MAUTIC_COMPOSE_NOVO"
	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio
	exit 0
}

# mautic_atualizar_avisar_compose
#
# Acréscimo do Fabio ao desenho: se a pessoa mexeu no compose, ela
# precisa saber antes que a alteração não vai junto.
mautic_atualizar_avisar_compose() {
	[[ "$PA_MAUTIC_COMPOSE_MUDA" -eq 1 ]] || return 0
	[[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 0 ]] || return 0

	case "$(mautic_compose_situacao)" in
		intacto) return 0 ;;
		alterado)
			ui_vazio
			ui_aviso "O docker-compose.yml foi alterado depois da instalação."
			ui_detalhe "A alteração NÃO vai junto: o arquivo é regravado a partir"
			ui_detalhe "deste instalador. O antigo fica guardado no backup:"
			ui_detalhe "${PA_MAUTIC_BACKUP}/docker-compose.yml"
			ui_detalhe "Se ela ainda for necessária, refaça no arquivo novo depois."
			;;
		*)
			ui_vazio
			ui_aviso "Não sei dizer se o docker-compose.yml foi alterado à mão."
			ui_detalhe "Esta instalação é anterior ao registro que permite conferir."
			ui_detalhe "Se você mexeu nele, a alteração NÃO vai junto: o arquivo é"
			ui_detalhe "regravado. O antigo fica guardado no backup:"
			ui_detalhe "${PA_MAUTIC_BACKUP}/docker-compose.yml"
			;;
	esac
}

# mautic_atualizar_avisar_extras
#
# Temas e plugins instalados pelo painel moram dentro do container,
# e trocar a imagem recria o container. Os temas voltam sozinhos,
# porque são só arquivos. Plugin não: o Marketplace instala pelo
# composer, com dependências em vendor/, e copiar a pasta de volta
# deixaria um plugin pela metade.
mautic_atualizar_avisar_extras() {
	if [[ "${#PA_MAUTIC_TEMAS_EXTRAS[@]}" -gt 0 ]]; then
		ui_vazio
		ui_info "Temas instalados pelo painel: ${PA_MAUTIC_TEMAS_EXTRAS[*]}"
		ui_detalhe "Vão para o backup e são devolvidos depois da troca."
	fi

	if [[ "${#PA_MAUTIC_PLUGINS_EXTRAS[@]}" -gt 0 ]]; then
		ui_vazio
		ui_aviso "Plugins instalados pelo painel: ${PA_MAUTIC_PLUGINS_EXTRAS[*]}"
		ui_detalhe "Eles NÃO voltam sozinhos: moram dentro do container, que é"
		ui_detalhe "recriado. Uma cópia vai para o backup, e depois da troca"
		ui_detalhe "você reinstala pelo Marketplace do Mautic."
	fi

	return 0
}

# ------------------------------------------------------------
# Backup
# ------------------------------------------------------------

# mautic_backup_listar <temas|plugins>
#
# Os nomes guardados num backup já feito, para a retomada.
mautic_backup_listar() {
	local pasta="${PA_MAUTIC_BACKUP}/$1"
	[[ -d "$pasta" ]] || return 0
	find "$pasta" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null || true
}

# mautic_backup_banco <arquivo.sql.gz>
#
# Dump do banco inteiro, com o DROP e o CREATE do banco dentro, para
# que restaurar seja um comando só e não deixe para trás tabela que
# a versão nova criou.
#
# --single-transaction lê uma fotografia consistente sem travar
# tabela. O Mautic já está parado nesta hora, então a fotografia é o
# estado final. A senha vai por MYSQL_PWD, dentro do container, para
# não aparecer na lista de processos.
#
# Conferido no fim: o mariadb-dump só escreve "Dump completed" na
# última linha quando chegou ao fim.
mautic_backup_banco() {
	local arquivo="$1"

	# shellcheck disable=SC2016
	if ! mautic_compose exec -T mariadb sh -c \
		'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mariadb-dump -uroot --single-transaction --quick --routines --triggers --add-drop-database --databases mautic' \
		2>"${arquivo}.erro" | gzip >"$arquivo"; then
		return 1
	fi

	gzip -t "$arquivo" 2>/dev/null || return 1
	gunzip -c "$arquivo" | tail -n 1 | grep -q 'Dump completed' || return 1

	rm -f "${arquivo}.erro"
}

# mautic_backup_extras <themes|plugins> <temas|plugins> <nomes...>
mautic_backup_extras() {
	local origem="$1" destino="${PA_MAUTIC_BACKUP}/$2"
	shift 2
	[[ "$#" -gt 0 ]] || return 0

	local id nome
	id="$(mautic_compose ps -aq mautic_web 2>/dev/null | head -n 1)" || true
	[[ -n "$id" ]] || return 1

	mkdir -p "$destino"
	for nome in "$@"; do
		docker cp "${id}:${PA_MAUTIC_DOCROOT}/${origem}/${nome}" "${destino}/" >/dev/null 2>&1 ||
			return 1
	done

	# O que sai do container chega aqui como arquivo de root. Um
	# arquivo com setuid ou setgid deixado num tema por um Mautic
	# comprometido viraria programa de root no host e, na devolução,
	# no container novo. Tira as duas marcas de tudo.
	chmod -R u-s,g-s "$destino" 2>/dev/null || true
}

# mautic_fazer_backup
#
# Tudo que a atualização pode estragar, numa pasta só, legível só
# por root: o dump tem os contatos, e o .env tem as senhas.
mautic_fazer_backup() {
	ui_passo "Fazendo o backup"

	local mascara_antiga
	mascara_antiga="$(umask)"
	umask 077

	mkdir -p "$PA_MAUTIC_BACKUP"
	chmod 700 "$PA_MAUTIC_BACKUPS" "$PA_MAUTIC_BACKUP"

	if ! mautic_backup_banco "${PA_MAUTIC_BACKUP}/banco.sql.gz"; then
		umask "$mascara_antiga"
		ui_fatal \
			"O backup do banco não terminou. A atualização parou aqui." \
			"" \
			"O que o banco respondeu está em:" \
			"    ${PA_MAUTIC_BACKUP}/banco.sql.gz.erro"
	fi
	ui_ok "Banco de dados: $(du -h "${PA_MAUTIC_BACKUP}/banco.sql.gz" | awk '{print $1}') (comprimido, conferido até o fim)"

	cp -p "$PA_MAUTIC_COMPOSE" "${PA_MAUTIC_BACKUP}/docker-compose.yml"
	cp -p "$PA_MAUTIC_ENV" "${PA_MAUTIC_BACKUP}/.env"
	[[ -f "$PA_MAUTIC_CREDENCIAIS" ]] &&
		cp -p "$PA_MAUTIC_CREDENCIAIS" "${PA_MAUTIC_BACKUP}/credenciais.txt"

	local config
	config="$(docker volume inspect -f '{{.Mountpoint}}' "$PA_MAUTIC_VOLUME_CONFIG" 2>/dev/null)" || true
	if [[ -n "$config" && -f "${config}/local.php" ]]; then
		mkdir -p "${PA_MAUTIC_BACKUP}/config"
		cp -p "${config}/local.php" "${PA_MAUTIC_BACKUP}/config/"
		[[ -f "${config}/parameters_local.php" ]] &&
			cp -p "${config}/parameters_local.php" "${PA_MAUTIC_BACKUP}/config/"
	fi
	ui_ok "Compose, .env e configuração do Mautic"

	if ! mautic_backup_extras themes temas "${PA_MAUTIC_TEMAS_EXTRAS[@]}" ||
		! mautic_backup_extras plugins plugins "${PA_MAUTIC_PLUGINS_EXTRAS[@]}"; then
		umask "$mascara_antiga"
		ui_fatal \
			"Não consegui copiar os temas e plugins para o backup." \
			"A atualização parou aqui."
	fi
	if [[ "${#PA_MAUTIC_TEMAS_EXTRAS[@]}" -gt 0 || "${#PA_MAUTIC_PLUGINS_EXTRAS[@]}" -gt 0 ]]; then
		ui_ok "Temas e plugins instalados pelo painel"
	fi

	mautic_atualizar_como_restaurar arquivo >"${PA_MAUTIC_BACKUP}/COMO-RESTAURAR.txt"

	# Fecha o que foi criado, sem depender do umask. Medido na máquina
	# do GitHub em 2026-11-11: com o umask em 077, o dump nasceu com
	# modo 666 dentro da pasta 700, o que é o sinal de pasta com ACL
	# padrão, onde o umask não vale. A pasta fechada já impedia o
	# acesso; o chmod explícito tira a dependência. Só o primeiro
	# nível e a configuração: os arquivos dos temas voltam para o
	# container com o modo que tinham.
	find "$PA_MAUTIC_BACKUP" -maxdepth 1 -exec chmod go-rwx {} +
	if [[ -d "${PA_MAUTIC_BACKUP}/config" ]]; then
		chmod -R go-rwx "${PA_MAUTIC_BACKUP}/config"
	fi

	# Só agora: este arquivo é a promessa de que o backup terminou.
	{
		printf 'backup=%s\n' "$PA_MAUTIC_BACKUP"
		printf 'mautic_de=%s\n' "$PA_MAUTIC_VERSAO_DE"
		printf 'mariadb_de=%s\n' "$PA_MARIADB_VERSAO_DE"
	} >"$PA_MAUTIC_ATUALIZANDO"

	umask "$mascara_antiga"

	ui_ok "Backup completo em ${PA_MAUTIC_BACKUP}"
}

# mautic_atualizar_religar
#
# Saída com erro antes de qualquer troca: liga de novo o que foi
# parado para o backup, na versão de antes.
#
# Primeiro espera a parada terminar, e só então liga. Medido em
# 2026-11-11: um Ctrl-C no meio do "docker compose stop" interrompe
# o comando, mas não a parada, que continua valendo dentro do
# Docker. Ligar na hora não tinha efeito, e os containers caíam dez
# segundos depois, com a tela dizendo que tinham sido ligados.
#
# Os dois comandos rodam em sessão própria, para um segundo Ctrl-C
# não deixar o serviço pela metade.
mautic_atualizar_religar() {
	mautic_compose_desligado stop mautic_cron mautic_worker mautic_web || true
	mautic_compose_desligado start mautic_web mautic_cron mautic_worker || true
}

# ------------------------------------------------------------
# Como restaurar
# ------------------------------------------------------------

# mautic_atualizar_como_restaurar
#
# O mesmo texto vai para a tela, quando a atualização sai com erro,
# e para o arquivo COMO-RESTAURAR.txt dentro do backup.
mautic_atualizar_como_restaurar() {
	local pasta="$PA_MAUTIC_BACKUP"

	# Na tela, o texto vem depois de uma atualização que saiu com
	# erro. No arquivo do backup ele é lido meses depois, por quem
	# não está no meio de atualização nenhuma.
	printf '\n'
	if [[ "${1:-}" == "arquivo" ]]; then
		printf '    Backup feito em %s, antes de atualizar o Mautic\n' "$(date +%Y-%m-%d)"
		printf '    %s para o %s.\n' "$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA"
		printf '\n'
		printf '    Pasta deste backup:\n'
		printf '        %s\n' "$pasta"
	else
		printf '    A atualização do Mautic não terminou.\n'
		printf '\n'
		printf '    O backup de antes dela está inteiro em:\n'
		printf '        %s\n' "$pasta"
		printf '\n'
		printf '    PARA CONTINUAR de onde parou (o backup não é refeito):\n'
		printf '\n'
		printf '        sudo bash %s --atualizar\n' "$0"
	fi
	printf '\n'
	printf '    PARA VOLTAR ao Mautic %s, como estava antes:\n' "$PA_MAUTIC_VERSAO_DE"
	printf '\n'
	printf '        cd %s\n' "$PA_MAUTIC_DIR"
	printf '        docker compose stop mautic_web mautic_cron mautic_worker\n'
	printf '        cp %s/docker-compose.yml docker-compose.yml\n' "$pasta"
	printf '        docker compose up -d mariadb\n'
	printf '        gunzip -c %s/banco.sql.gz | docker compose exec -T mariadb \\\n' "$pasta"
	# As aspas simples são do comando que a pessoa vai colar.
	# shellcheck disable=SC2016
	printf '          sh -c %s\n' "'MYSQL_PWD=\"\$MYSQL_ROOT_PASSWORD\" mariadb -uroot'"
	printf '        docker compose up -d\n'
	printf '        rm -f %s %s\n' "$PA_MAUTIC_ATUALIZANDO" "${PA_MAUTIC_DIR}/.compose.sha256"
	printf '\n'
	printf '    O comando do gunzip apaga o banco atual e devolve o do backup.\n'
	printf '    Espere o banco ficar no ar (docker compose ps) antes de rodá-lo.\n'
	if [[ "${#PA_MAUTIC_TEMAS_EXTRAS[@]}" -gt 0 || "${#PA_MAUTIC_PLUGINS_EXTRAS[@]}" -gt 0 ]]; then
		printf '    Temas e plugins instalados pelo painel estão em %s,\n' "$pasta"
		printf '    nas pastas temas e plugins.\n'
	fi
	printf '\n'
}

# mautic_atualizar_ao_sair
#
# Tratador de saída da atualização, para erro e para Ctrl-C. São
# dois casos:
#
#   - depois do backup, mostra como continuar e como voltar;
#   - entre parar o Mautic e terminar o backup, nada foi trocado:
#     liga o Mautic de novo, para o site não ficar fora do ar por
#     causa de uma atualização que nem começou.
#
# Escreve na cópia da tela guardada pelo ui_tratar_interrupcao, pelo
# mesmo motivo do Ctrl-C: a saída do momento pode estar
# redirecionada.
mautic_atualizar_ao_sair() {
	local codigo=$?

	if [[ "$codigo" -ne 0 && "$PA_MAUTIC_TROCANDO" -eq 1 ]]; then
		mautic_atualizar_como_restaurar >&"$PA_UI_FD_TELA" 2>&1 || true
	elif [[ "$codigo" -ne 0 && "$PA_MAUTIC_PARADO" -eq 1 ]]; then
		printf '    Nada foi trocado. Ligando o Mautic de novo, na versão de antes.\n' \
			>&"$PA_UI_FD_TELA" 2>&1 || true
		mautic_atualizar_religar
		{
			printf '    Mautic ligado. Para tentar outra vez:\n'
			printf '        sudo bash %s --atualizar\n\n' "$0"
		} >&"$PA_UI_FD_TELA" 2>&1 || true
	fi

	ui_restaurar_terminal
}

# ------------------------------------------------------------
# A troca
# ------------------------------------------------------------

# mautic_compose_desligado <argumentos...>
#
# O `docker compose` da stack numa sessão própria, para a troca de
# container terminar mesmo que o terminal caia no meio. O motivo
# está em docker_compose_desligado.
mautic_compose_desligado() {
	docker_compose_desligado "$PA_MAUTIC_DIR" "$@"
}

# mautic_atualizar_baixar
#
# Antes de parar qualquer coisa. Falhando aqui, nada mudou.
mautic_atualizar_baixar() {
	ui_passo "Baixando as imagens novas"
	if [[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 0 ]]; then
		ui_detalhe "O site continua no ar enquanto isso. O progresso aparece abaixo."
	fi

	local imagem
	for imagem in "$PA_MARIADB_IMAGEM" "$PA_MAUTIC_IMAGEM_RECOMENDADA"; do
		if docker image inspect "$imagem" >/dev/null 2>&1; then
			ui_ok "${imagem} já está nesta máquina"
			continue
		fi
		if ! docker pull "$imagem"; then
			rm -f "$PA_MAUTIC_COMPOSE_NOVO"
			ui_fatal \
				"Não consegui baixar ${imagem}." \
				"Nada foi alterado, e o Mautic segue no ar na versão de antes." \
				"Confira a conexão da VPS com o Docker Hub e rode de novo."
		fi
		ui_ok "${imagem} baixada"
	done
}

# mautic_atualizar_parar
mautic_atualizar_parar() {
	ui_passo "Parando o Mautic"
	ui_detalhe "O site fica fora do ar a partir daqui, até a versão nova subir."

	PA_MAUTIC_PARADO=1
	mautic_compose stop mautic_cron mautic_worker mautic_web >/dev/null 2>&1 ||
		ui_fatal \
			"Não consegui parar os containers do Mautic." \
			"Nada foi trocado. Veja o estado com:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose ps"

	ui_ok "Mautic, agendador e workers parados; o banco segue no ar"
}

# mautic_atualizar_trocar_compose
mautic_atualizar_trocar_compose() {
	if [[ "$PA_MAUTIC_COMPOSE_MUDA" -eq 1 ]]; then
		mv -f "$PA_MAUTIC_COMPOSE_NOVO" "$PA_MAUTIC_COMPOSE"
		ui_ok "docker-compose.yml regravado a partir deste instalador"
	else
		rm -f "$PA_MAUTIC_COMPOSE_NOVO"
		ui_ok "docker-compose.yml já está em dia"
	fi

	mautic_compose_registrar_hash
}

# mautic_atualizar_subir
#
# Banco, depois a web, depois o resto, como na instalação. A imagem
# do Mautic aplica as migrações do banco na subida da web, e é por
# isso que a espera dela é longa.
mautic_atualizar_subir() {
	ui_passo "Subindo o banco de dados"
	mautic_compose_desligado up -d mariadb ||
		ui_fatal \
			"Falha ao subir o MariaDB ${PA_MARIADB_VERSAO_PARA}." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mariadb"

	ui_aguardar_ate "Aguardando o banco aceitar conexão" 300 \
		mautic_container_saudavel mariadb ||
		ui_fatal \
			"O banco subiu mas não ficou saudável." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mariadb"

	ui_passo "Subindo o Mautic ${PA_MAUTIC_VERSAO_PARA}"
	ui_detalhe "A versão nova aplica as migrações do banco ao subir."
	mautic_compose_desligado up -d mautic_web ||
		ui_fatal \
			"Falha ao subir o Mautic ${PA_MAUTIC_VERSAO_PARA}." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_web"

	ui_aguardar_ate "Aguardando o Mautic responder" 900 \
		mautic_container_saudavel mautic_web ||
		ui_fatal \
			"O Mautic novo subiu mas não respondeu no tempo esperado." \
			"Com banco grande, a migração pode ainda estar rodando. Veja:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs --tail 50 mautic_web"

	local subiu
	subiu="$(mautic_versao_em_uso)"
	if [[ "$subiu" == "$PA_MAUTIC_VERSAO_PARA" ]]; then
		ui_ok "Mautic ${subiu} no ar"
	else
		ui_aviso "O Mautic subiu, mas diz ser a versão ${subiu:-desconhecida}, e não a ${PA_MAUTIC_VERSAO_PARA}."
		ui_detalhe "Confira se o .env fixa outra imagem (MAUTIC_IMAGE)."
	fi

	if mautic_console doctrine:migrations:up-to-date; then
		ui_ok "Migrações do banco em dia"
	else
		ui_aviso "O Mautic diz que há migração de banco pendente."
		ui_detalhe "Veja o que ficou faltando:"
		ui_detalhe "cd ${PA_MAUTIC_DIR} && docker compose exec -u www-data -w ${PA_MAUTIC_WORKDIR} \\"
		ui_detalhe "  mautic_web php bin/console doctrine:migrations:status"
	fi

	mautic_atualizar_devolver_temas

	# O container novo já montou o cache dele ao subir, com o endereço
	# do site, o idioma e o fuso. Só reinicia de novo quando voltou
	# algum tema: não foi medido se o Mautic guarda a lista de temas
	# no cache, e reiniciar custa menos de um minuto e tira a dúvida.
	if [[ "${#PA_MAUTIC_TEMAS_EXTRAS[@]}" -gt 0 ]]; then
		mautic_limpar_cache || true
	fi

	ui_passo "Subindo o agendador e os workers"
	mautic_compose_desligado up -d ||
		ui_fatal \
			"Falha ao subir cron e worker." \
			"O Mautic já está no ar; isto afeta campanhas e envios." \
			"Veja o log:" \
			"" \
			"    cd ${PA_MAUTIC_DIR} && docker compose logs mautic_cron"
	ui_ok "Agendador e workers no ar"

	mautic_conferir_workers
}

# mautic_atualizar_devolver_temas
#
# Copia os temas do backup para o container novo e devolve o dono
# para o www-data: o docker cp grava como root, e o Mautic não
# conseguiria editar o tema pelo painel. Avisa em vez de parar: o
# Mautic já está no ar, e a cópia continua no backup.
mautic_atualizar_devolver_temas() {
	[[ "${#PA_MAUTIC_TEMAS_EXTRAS[@]}" -gt 0 ]] || return 0

	local id nome ruim=0
	id="$(mautic_compose ps -q mautic_web 2>/dev/null | head -n 1)" || true

	for nome in "${PA_MAUTIC_TEMAS_EXTRAS[@]}"; do
		if [[ -n "$id" && -d "${PA_MAUTIC_BACKUP}/temas/${nome}" ]] &&
			docker cp "${PA_MAUTIC_BACKUP}/temas/${nome}" \
				"${id}:${PA_MAUTIC_DOCROOT}/themes/" >/dev/null 2>&1 &&
			mautic_compose exec -T mautic_web chown -R www-data:www-data \
				"${PA_MAUTIC_DOCROOT}/themes/${nome}" >/dev/null 2>&1; then
			continue
		fi
		ruim=1
	done

	if [[ "$ruim" -eq 0 ]]; then
		ui_ok "Temas devolvidos: ${PA_MAUTIC_TEMAS_EXTRAS[*]}"
	else
		ui_aviso "Não consegui devolver todos os temas instalados pelo painel."
		ui_detalhe "A cópia está em ${PA_MAUTIC_BACKUP}/temas."
	fi
}

# ------------------------------------------------------------
# Registro e bloco final
# ------------------------------------------------------------

# mautic_atualizar_registrar
#
# Regrava o credenciais.txt com a versão nova, mantendo o e-mail e a
# senha do admin que já estavam lá (o antigo também vai no backup),
# e acrescenta uma linha na marca de instalação concluída.
mautic_atualizar_registrar() {
	mautic_ler_credenciais
	[[ -n "$PA_EMAIL_ADMIN" ]] || PA_EMAIL_ADMIN="$(mautic_email_admin_do_banco)"
	PA_MAUTIC_SENHA_BANCO="$(mautic_env_valor MYSQL_PASSWORD)"
	PA_MAUTIC_JA_INSTALADO=1

	PA_MAUTIC_NOTA_ATUALIZACAO="atualizado em $(date +%Y-%m-%d): Mautic $(mautic_atualizar_descrever "$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA"), MariaDB $(mautic_atualizar_descrever "$PA_MARIADB_VERSAO_DE" "$PA_MARIADB_VERSAO_PARA")"

	mautic_testar_smtp
	mautic_gravar_credenciais "$PA_DOMINIO" "$PA_EMAIL_ADMIN"

	printf 'Atualizada em %s pelo %s %s: Mautic %s, MariaDB %s. Backup em %s.\n' \
		"$(date -Is)" "$PA_FERRAMENTA" "$PA_VERSAO" \
		"$(mautic_atualizar_descrever "$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA")" \
		"$(mautic_atualizar_descrever "$PA_MARIADB_VERSAO_DE" "$PA_MARIADB_VERSAO_PARA")" \
		"$PA_MAUTIC_BACKUP" >>"$PA_MAUTIC_MARCA"
}

mautic_atualizar_bloco_final() {
	ui_etapa "Atualização concluída"

	ui_quadro "Mautic atualizado" \
		"Endereço"$'\t'"https://${PA_DOMINIO}" \
		"Mautic"$'\t'"$(mautic_atualizar_descrever "$PA_MAUTIC_VERSAO_DE" "$PA_MAUTIC_VERSAO_PARA")" \
		"MariaDB"$'\t'"$(mautic_atualizar_descrever "$PA_MARIADB_VERSAO_DE" "$PA_MARIADB_VERSAO_PARA")" \
		"" \
		"O e-mail e a senha de acesso continuam os mesmos." \
		"" \
		"Backup de antes da atualização:" \
		"$PA_MAUTIC_BACKUP"

	ui_info "Como voltar, se precisar: COMO-RESTAURAR.txt, dentro do backup."
	ui_info "O instalador não apaga backup. Quando tiver certeza de que"
	ui_info "está tudo certo, apague a pasta para liberar espaço."

	if [[ "${#PA_MAUTIC_PLUGINS_EXTRAS[@]}" -gt 0 ]]; then
		ui_vazio
		ui_aviso "Reinstale pelo Marketplace do Mautic: ${PA_MAUTIC_PLUGINS_EXTRAS[*]}"
		ui_detalhe "Plugin instalado pelo painel não sobrevive à troca de versão."
		ui_detalhe "A cópia de antes está em ${PA_MAUTIC_BACKUP}/plugins."
	fi

	if [[ "$PA_MAUTIC_VERSAO_DE" != "$PA_MAUTIC_VERSAO_PARA" ]]; then
		ui_vazio
		ui_info "A imagem da versão antiga continua no disco. Para ver:"
		ui_detalhe "docker image ls mautic/mautic"
	fi

	ui_vazio
	ui_info "Abra no navegador para conferir: https://${PA_DOMINIO}"
	ui_vazio
}

# ------------------------------------------------------------
# Orquestração
# ------------------------------------------------------------

# mautic_atualizar
#
# Chamado pelo main quando há --atualizar, depois de conferir que a
# base está pronta.
mautic_atualizar() {
	mautic_atualizar_exigir_concluida
	mautic_atualizar_planejar

	if [[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 0 ]]; then
		mautic_atualizar_conferir_disco
	fi

	mautic_atualizar_confirmar

	ui_etapa "Atualizando o Mautic"

	# A dica do Ctrl-C da instalação fala em domínio e em retomar a
	# instalação. Aqui o que vale é a da atualização.
	PA_UI_DICA_INTERRUPCAO=("Para continuar a atualização, rode o mesmo comando de novo.")
	trap mautic_atualizar_ao_sair EXIT

	mautic_atualizar_baixar

	ui_marcar_alteracao

	if [[ "$PA_MAUTIC_ATUALIZACAO_RETOMADA" -eq 0 ]]; then
		mautic_atualizar_parar
		mautic_fazer_backup
	fi

	# Daqui em diante, sair com erro mostra como continuar e como
	# voltar, em vez de ligar a versão de antes.
	PA_MAUTIC_TROCANDO=1

	mautic_atualizar_trocar_compose
	mautic_atualizar_subir

	mautic_verificar_roteamento "$PA_DOMINIO" || true
	mautic_conferir_cookie "$PA_DOMINIO" || true

	mautic_atualizar_registrar

	rm -f "$PA_MAUTIC_ATUALIZANDO"
	PA_MAUTIC_TROCANDO=0

	mautic_atualizar_bloco_final
}

# ============================================================
# lib/mautic_main.sh
# ============================================================

# shellcheck shell=bash
#
# ============================================================
# lib/mautic_main.sh
# Orquestrador do instalador do Mautic 7.
#
# Depende das libs compartilhadas e de lib/mautic.sh. No
# dist/mautic7.sh gerado pelo build.sh, este é o último trecho, e
# a chamada a `main "$@"` fica no rodapé do arquivo.
#
# Este instalador **não instala a base**. Faltando Docker, Compose
# ou Traefik, ele diz o que falta, mostra o comando do instalador
# de base e encerra sem tocar em nada. A pessoa roda a base, vê o
# que aconteceu, e volta.
#
# Decisão de projeto por trás disso: um script que a pessoa acabou
# de ler com `less` não vai buscar e executar outro por conta
# própria. E a base num lugar só é o que faz os próximos
# instaladores herdarem infraestrutura em vez de recriá-la.
#
# O princípio que organiza o resto continua: **todas as perguntas
# acontecem antes de qualquer alteração na máquina.**
# ============================================================

# ------------------------------------------------------------
# Versão
#
# O build.sh substitui estes dois valores no dist/mautic7.sh.
# Rodando direto do repositório eles ficam como estão, o que é
# sinal de que não é um artefato publicado.
# ------------------------------------------------------------

PA_VERSAO="0.1.1"
PA_BUILD="2026-12-10T18:15:12Z"
PA_FONTE="https://github.com/play-ahead/playahead-installer"

# Qual ferramenta este instalador instala.
#
# Fica aqui, e não em lib/ui.sh, porque ui.sh é genérico e vai
# ser reaproveitado pelos próximos instaladores do repositório.
# O build.sh lê esta variável para o cabeçalho do artefato.
PA_FERRAMENTA="Mautic 7 em Docker"

# ------------------------------------------------------------
# Respostas e flags
# ------------------------------------------------------------

PA_DOMINIO=""
PA_EMAIL_ADMIN=""
PA_WIZARD=0
PA_SKIP_DNS=0
PA_NAO_INTERATIVO=0
PA_SEM_CERTRESOLVER=0

# Idioma e fuso da instalação.
#
# O Mautic nasce em inglês e, por causa do contorno do fuso no
# instalador, com fuso UTC. Os dois são corrigidos depois da
# instalação, em mautic_regionalizar.
# Os padrões ficam em constante própria porque o resumo compara
# o valor atual com eles para saber se a pessoa escolheu ou se o
# script trouxe de fábrica.
PA_IDIOMA_PADRAO="pt_BR"
PA_FUSO_PADRAO="America/Sao_Paulo"

PA_IDIOMA="$PA_IDIOMA_PADRAO"
PA_FUSO="$PA_FUSO_PADRAO"

# Caminho do template do compose. No dist/mautic7.sh o template
# vai embutido; aqui aponta para o repositório.
PA_TEMPLATE_MAUTIC="templates/docker-compose-mautic7-playahead.yml"

# ------------------------------------------------------------
# Ajuda e versão
# ------------------------------------------------------------

main_versao() {
	printf 'Play Ahead Installer - %s\n' "$PA_FERRAMENTA"
	printf 'Versão: %s\n' "$PA_VERSAO"
	printf 'Build:  %s\n' "$PA_BUILD"
	printf 'Fonte:  %s\n' "$PA_FONTE"
}

main_ajuda() {
	cat <<'AJUDA'
Play Ahead Installer - Mautic 7 em Docker

USO
    sudo bash mautic7.sh [opções]

Precisa da base instalada antes: Docker, Docker Compose e Traefik.
Faltando qualquer um, este script diz o que falta e mostra o
comando do instalador de base.

Sem nenhuma opção, o script pergunta o que precisa e instala.
Com as opções abaixo mais --yes, roda sem perguntar nada.

OPÇÕES
    --domain=DOMINIO             domínio do Mautic
    --admin-email=EMAIL          e-mail do administrador
    --traefik-network=NOME       força o nome da rede do Traefik
    --traefik-entrypoint=NOME    força o nome do entrypoint
    --traefik-certresolver=NOME  força o nome do certresolver
    --no-certresolver            para quem termina o SSL fora da VPS
    --idioma=CODIGO              idioma do painel (padrão pt_BR)
    --fuso=FUSO                  fuso horário (padrão America/Sao_Paulo)
    --versao=recomendada         instala a versão testada pela Play Ahead
                                 (padrão)
    --versao=mais-nova           instala a mais nova do Mautic 7, sem
                                 teste da Play Ahead
    --wizard                     não conclui a instalação, deixa o
                                 assistente web do Mautic
    --skip-dns-check             pula a validação de DNS
    --yes                        não interativo, sem nenhuma pergunta
    --help                       mostra esta ajuda
    --version                    mostra a versão e a data do build

EXEMPLOS
    sudo bash mautic7.sh

    sudo bash mautic7.sh --domain=mautic.exemplo.com.br \
        --admin-email=voce@exemplo.com.br --yes

DOCUMENTAÇÃO
    https://github.com/play-ahead/playahead-installer
AJUDA
}

# ------------------------------------------------------------
# Parse das flags
#
# Etapa 0. Roda antes de tudo e não toca em nada da máquina.
# --help e --version saem aqui mesmo.
# ------------------------------------------------------------

main_parse_flags() {
	local arg

	for arg in "$@"; do
		case "$arg" in
			--atualizar) PA_ATUALIZAR=1 ;;
			--domain=*) PA_DOMINIO="${arg#*=}" ;;
			--admin-email=*) PA_EMAIL_ADMIN="${arg#*=}" ;;
			--traefik-network=*) PA_TRAEFIK_NETWORK="${arg#*=}" ;;
			--traefik-entrypoint=*) PA_TRAEFIK_ENTRYPOINT="${arg#*=}" ;;
			--traefik-certresolver=*) PA_TRAEFIK_CERTRESOLVER="${arg#*=}" ;;
			--idioma=*) PA_IDIOMA="${arg#*=}" ;;
			--fuso=*) PA_FUSO="${arg#*=}" ;;
			--versao=recomendada | --versao=mais-nova)
				PA_MAUTIC_VERSAO_FLAG="${arg#*=}"
				;;
			--versao=*)
				ui_fatal \
					"Valor inválido em ${arg}." \
					"Use --versao=recomendada (o padrão) ou --versao=mais-nova."
				;;
			--no-certresolver) PA_SEM_CERTRESOLVER=1 ;;
			--wizard) PA_WIZARD=1 ;;
			--skip-dns-check) PA_SKIP_DNS=1 ;;
			--yes | -y) PA_NAO_INTERATIVO=1 ;;
			--help | -h)
				main_ajuda
				exit 0
				;;
			--version | -V)
				main_versao
				exit 0
				;;
			*)
				printf 'Opção desconhecida: %s\n\n' "$arg" >&2
				main_ajuda >&2
				exit 1
				;;
		esac
	done

	# A atualização não decide nada de novo: domínio, Traefik, idioma
	# e versão vêm da instalação que já existe. Uma flag de instalação
	# junto com --atualizar é sinal de engano, e seguir em silêncio
	# deixaria a pessoa achando que ela teve efeito.
	if [[ "$PA_ATUALIZAR" -eq 1 ]]; then
		for arg in "$@"; do
			case "$arg" in
				--atualizar | --yes | -y) ;;
				*)
					ui_fatal 						"A opção ${arg%%=*} não combina com --atualizar." 						"A atualização usa o que a instalação já decidiu e leva o" 						"Mautic para a versão recomendada. Rode só com:" 						"" 						"    sudo bash ${0} --atualizar"
					;;
			esac
		done
	fi

	# Tudo que veio por flag passa por validador antes de ser usado.
	checks_exigir_flag --domain "$PA_DOMINIO" checks_validar_dominio \
		"mautic.suaempresa.com.br"
	checks_exigir_flag --admin-email "$PA_EMAIL_ADMIN" checks_validar_email \
		"voce@suaempresa.com.br"
	checks_exigir_flag --traefik-network "$PA_TRAEFIK_NETWORK" checks_validar_nome \
		"traefik_public"
	checks_exigir_flag --traefik-entrypoint "$PA_TRAEFIK_ENTRYPOINT" checks_validar_nome \
		"websecure"
	checks_exigir_flag --traefik-certresolver "$PA_TRAEFIK_CERTRESOLVER" checks_validar_nome \
		"letsencrypt"
	checks_exigir_flag --idioma "$PA_IDIOMA" checks_validar_idioma "pt_BR"
	checks_exigir_flag --fuso "$PA_FUSO" checks_validar_fuso "America/Sao_Paulo"

	# Origem das flags, para a tabela de confirmação do cenário 2
	# não dizer "não encontrado" sobre algo que a pessoa informou.
	#
	# As três são lidas por traefik_mostrar_deteccao, em outro
	# arquivo; o shellcheck não enxerga uso entre arquivos.
	# shellcheck disable=SC2034
	[[ -n "$PA_TRAEFIK_NETWORK" ]] &&
		PA_TRAEFIK_NETWORK_ORIGEM="informado em --traefik-network"
	# shellcheck disable=SC2034
	[[ -n "$PA_TRAEFIK_ENTRYPOINT" ]] &&
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="informado em --traefik-entrypoint"
	# shellcheck disable=SC2034
	[[ -n "$PA_TRAEFIK_CERTRESOLVER" ]] &&
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="informado em --traefik-certresolver"

	return 0
}

# ------------------------------------------------------------
# Etapa 2: a base está pronta?
# ------------------------------------------------------------

# mautic_checar_base
#
# Para este instalador não existem cinco cenários, existem dois: a
# base está pronta, ou falta rodar a base.
#
# Faltando, ele **não instala nada e não busca nada na rede**. Diz
# o que falta, mostra o comando pronto na tela e encerra com 1. A
# pessoa instala a base, vê o resultado, e roda isto de novo.
mautic_checar_base() {
	ui_etapa "Conferindo a base"

	cenario_classificar

	if cenario_base_completa; then
		ui_ok "Base pronta: Docker $(docker_versao), Compose $(docker_compose_versao)"
		ui_detalhe "Traefik encontrado em ${PA_TRAEFIK_CONTAINER}."
		return 0
	fi

	local faltando
	faltando="$(cenario_faltando)"

	ui_vazio
	ui_erro "Falta a base desta VPS: ${faltando}."
	ui_vazio
	ui_info "O Mautic precisa de Docker, Docker Compose e um proxy"
	ui_info "Traefik já no ar. Quem instala isso é o instalador de base,"
	ui_info "que roda uma vez por VPS e serve a todas as ferramentas."
	ui_vazio
	if [[ "${PA_PELO_MENU:-0}" == "1" ]]; then
		# Pelo menu, a base é a opção 1 da lista que volta em
		# seguida. Mandar baixar por curl seria apontar para fora.
		ui_info "O menu volta em seguida. Escolha a opção 1, a base, e"
		ui_info "depois esta de novo."
	else
		ui_info "Baixe, leia e rode a base:"
		ui_vazio
		ui_comando "curl -sL https://get.playahead.com.br/base -o base.sh"
		ui_comando "less base.sh"
		ui_comando "sudo bash base.sh"
		ui_vazio
		ui_info "Terminada a base, rode este instalador de novo:"
		ui_vazio
		ui_comando "sudo bash ${0}"
	fi
	ui_vazio
	ui_info "Nada foi alterado nesta máquina."
	ui_vazio

	exit 1
}

# ------------------------------------------------------------
# Etapa 4: instalação anterior
# ------------------------------------------------------------

main_checar_instalacao_anterior() {
	local estado
	estado="$(mautic_detectar_estado)"

	case "$estado" in
		perigoso) mautic_abortar_perigoso ;;
		retomar) main_preparar_retomada ;;
		nada)
			# Sobra de uma instalação que foi desmontada à mão.
			rm -f "$PA_MAUTIC_MARCA"
			;;
		concluida)
			ui_secao "Instalação encontrada"
			ui_ok "Já existe uma instalação completa em ${PA_MAUTIC_DIR}"
			ui_vazio
			ui_info "Nada será reinstalado e nada será apagado."
			ui_vazio
			ui_info "Para reiniciar a stack:"
			ui_detalhe "cd ${PA_MAUTIC_DIR} && docker compose up -d"
			ui_vazio
			ui_info "As credenciais estão em:"
			ui_detalhe "$PA_MAUTIC_CREDENCIAIS"
			ui_vazio
			if [[ -f "$PA_MAUTIC_ATUALIZANDO" ]]; then
				ui_aviso "Há uma atualização que parou no meio."
				ui_detalhe "Para continuar de onde ela parou:"
				ui_detalhe "sudo bash ${0} --atualizar"
			else
				ui_info "Para levar este Mautic à versão recomendada deste"
				ui_info "instalador, com backup antes:"
				ui_detalhe "sudo bash ${0} --atualizar"
			fi
			ui_vazio
			exit 0
			;;
	esac
}

# main_preparar_retomada
#
# Instalação interrompida: existe .env, mas não a marca de
# concluída. Segue de onde parou, sem perguntar de novo o que já foi
# decidido. O domínio vem do .env e os valores do Traefik vêm do
# compose instalado, que nunca é sobrescrito; um --domain diferente
# para tudo, porque instalaria um domínio por cima de outro.
#
# A senha do admin, quando o mautic:install já tinha terminado, não
# está mais na memória de ninguém: vem do credenciais.txt, que
# passou a ser gravado logo depois do mautic:install.
main_preparar_retomada() {
	local dominio_env
	dominio_env="$(mautic_env_valor MAUTIC_DOMAIN)"

	if [[ -z "$dominio_env" ]]; then
		ui_fatal \
			"Encontrei uma instalação interrompida, mas o .env não diz o domínio." \
			"Falta a linha MAUTIC_DOMAIN= em ${PA_MAUTIC_ENV}." \
			"Confira o arquivo antes de rodar de novo."
	fi

	if [[ -n "$PA_DOMINIO" && "$PA_DOMINIO" != "$dominio_env" ]]; then
		ui_fatal \
			"Há uma instalação interrompida para outro domínio." \
			"" \
			"    em andamento: ${dominio_env}" \
			"    informado:    ${PA_DOMINIO}" \
			"" \
			"Este instalador retoma a instalação que parou, e não troca o" \
			"domínio dela. Rode sem --domain para retomar ${dominio_env}."
	fi

	PA_MAUTIC_RETOMANDO=1
	PA_DOMINIO="$dominio_env"

	# Os rótulos de origem são lidos por traefik_mostrar_deteccao.
	# shellcheck disable=SC2034
	if [[ -f "$PA_MAUTIC_COMPOSE" ]]; then
		PA_TRAEFIK_NETWORK="$(mautic_compose_label traefik.docker.network)"
		PA_TRAEFIK_ENTRYPOINT="$(mautic_compose_label traefik.http.routers.playahead-mautic.entrypoints)"
		PA_TRAEFIK_CERTRESOLVER="$(mautic_compose_label traefik.http.routers.playahead-mautic.tls.certresolver)"
		PA_TRAEFIK_NETWORK_ORIGEM="lido do compose em andamento"
		PA_TRAEFIK_ENTRYPOINT_ORIGEM="lido do compose em andamento"
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="lido do compose em andamento"

		# A versão também já foi escolhida na primeira vez.
		local imagem
		imagem="$(mautic_compose config --images 2>/dev/null |
			grep '^mautic/mautic:' | head -n 1)" || true
		if [[ -n "$imagem" && "$imagem" != "$PA_MAUTIC_IMAGEM_RECOMENDADA" ]]; then
			PA_MAUTIC_IMAGEM="$imagem"
			PA_MAUTIC_VERSAO_ESCOLHA="em-andamento"
		fi
	fi

	mautic_ler_credenciais

	ui_secao "Instalação interrompida encontrada"
	ui_info "Uma instalação anterior parou antes do fim. Vou retomar"
	ui_info "de onde ela parou, com o que já está em ${PA_MAUTIC_DIR}:"
	ui_detalhe "domínio:  ${PA_DOMINIO}"
	if mautic_site_url_gravado; then
		ui_detalhe "o Mautic já foi instalado; falta o que vem depois"
	else
		ui_detalhe "o Mautic ainda não foi instalado"
	fi
	ui_vazio
	ui_info "Nada será apagado, e a senha do banco continua a mesma."
	ui_vazio
}

# ------------------------------------------------------------
# Etapa 5: bloco único de perguntas
# ------------------------------------------------------------

# main_validar_email_admin <email>
#
# O validador do e-mail do bloco de perguntas, com uma guarda a
# mais: a parte antes do arroba não pode conter o domínio que
# acabou de ser respondido.
#
# Defesa contra o erro de 2026-09-30, em que uma colagem deixou
# sobra na fila do terminal e a pergunta seguinte leu o domínio
# grudado no e-mail, gravando
# "testemautic.exemplo.comfabioroger7@yahoo.com.br".
#
# Vale registrar por que nenhuma validação genérica de e-mail
# pega esse valor: ele é sintaticamente válido, com 45
# caracteres antes do arroba e um domínio real. Só quem sabe o
# que foi respondido na pergunta anterior consegue saber que
# esta errado.
#
# O ui_descartar_entrada já evita a causa. Esta guarda fica
# porque custa uma comparação de string e o erro custou uma
# instalação inteira.
main_validar_email_admin() {
	local email="$1"

	checks_validar_email "$email" || return 1

	local parte_local="${email%@*}"

	if [[ -n "$PA_DOMINIO" ]] && [[ "$parte_local" == *"$PA_DOMINIO"* ]]; then
		ui_aviso "Este e-mail tem o domínio grudado antes do arroba."
		ui_detalhe "domínio respondido: ${PA_DOMINIO}"
		ui_detalhe "antes do arroba:   ${parte_local}"
		ui_detalhe "Costuma ser sobra de colagem. Digite só o e-mail."
		return 1
	fi

	return 0
}

main_perguntar() {
	# Na retomada, domínio e Traefik já foram decididos na primeira
	# vez. O e-mail do admin só falta quando o mautic:install ainda
	# não rodou; depois dele, o e-mail vem do credenciais.txt ou do
	# banco, e perguntar de novo poderia gravar um que não é o real.
	ui_etapa "Algumas perguntas antes de começar"

	if [[ "$PA_MAUTIC_RETOMANDO" -eq 1 ]]; then
		ui_info "Retomando: valem as respostas da primeira vez."
		if [[ -z "$PA_EMAIL_ADMIN" ]] && ! mautic_site_url_gravado; then
			ui_perguntar PA_EMAIL_ADMIN \
				"E-mail para entrar no Mautic" \
				"admin@${PA_DOMINIO}" main_validar_email_admin
		fi
		return 0
	fi

	ui_info "Depois daqui a instalação corre sozinha até o fim."
	ui_vazio

	# 1. domínio
	if [[ -z "$PA_DOMINIO" ]]; then
		ui_perguntar PA_DOMINIO \
			"Domínio do Mautic (ex: mautic.suaempresa.com.br)" \
			"" checks_validar_dominio
	fi

	# 2. e-mail do admin
	#
	# O e-mail do Let's Encrypt não é perguntado aqui: quem emite
	# certificado é o Traefik, e quem configura o Traefik é a base.
	if [[ -z "$PA_EMAIL_ADMIN" ]]; then
		local sugestao="admin@${PA_DOMINIO}"
		ui_vazio
		ui_perguntar PA_EMAIL_ADMIN \
			"E-mail para entrar no Mautic" \
			"$sugestao" main_validar_email_admin
	fi

	# 3. confirmação dos valores do Traefik
	#
	# Sempre, e não mais só no cenário 2: daqui em diante o Traefik é
	# sempre de outro script, mesmo quando foi a nossa base que o
	# instalou. Um caminho só, e a tela diz de onde veio cada valor.
	main_confirmar_traefik

	# 4. versão do Mautic: recomendada ou mais nova
	mautic_escolher_versao
}

# main_validar_nome_traefik <valor>
#
# Validador das três perguntas de correção do Traefik.
main_validar_nome_traefik() {
	checks_validar_nome "$1" && return 0

	ui_aviso "Use só letras, números, ponto, hífen e sublinhado."
	return 1
}

# main_confirmar_traefik
#
# Mostra o que foi detectado, com a origem de cada valor, e pede
# confirmação. Cravar os nomes padrão faz o container subir, o
# Mautic funcionar e o domínio devolver 404 sem mensagem nenhuma.
main_confirmar_traefik() {
	if [[ "$PA_SEM_CERTRESOLVER" -eq 1 ]]; then
		PA_TRAEFIK_CERTRESOLVER=""
		# Lida por traefik_mostrar_deteccao, em outro arquivo.
		# shellcheck disable=SC2034
		PA_TRAEFIK_CERTRESOLVER_ORIGEM="omitido por --no-certresolver"
	fi

	traefik_mostrar_deteccao

	if ui_confirmar "Os valores acima estão corretos?" 1; then
		return 0
	fi

	ui_vazio
	ui_info "Informe os valores corretos. Enter mantém o detectado."

	ui_perguntar PA_TRAEFIK_NETWORK \
		"Rede do Traefik" "${PA_TRAEFIK_NETWORK:-traefik_public}" \
		main_validar_nome_traefik
	ui_perguntar PA_TRAEFIK_ENTRYPOINT \
		"Entrypoint HTTPS" "${PA_TRAEFIK_ENTRYPOINT:-websecure}" \
		main_validar_nome_traefik

	if ui_confirmar "Este Traefik emite certificado (Let's Encrypt)?" 1; then
		ui_perguntar PA_TRAEFIK_CERTRESOLVER \
			"Nome do certresolver" "${PA_TRAEFIK_CERTRESOLVER:-letsencrypt}" \
			main_validar_nome_traefik
	else
		PA_TRAEFIK_CERTRESOLVER=""
		ui_detalhe "O label de certresolver será omitido."
	fi
}

# ------------------------------------------------------------
# Etapa 6: validação
# ------------------------------------------------------------

main_validar() {
	ui_etapa "Conferindo o domínio"

	if [[ "$PA_SKIP_DNS" -eq 1 ]]; then
		PA_DNS_RESULTADO="não verificado, por --skip-dns-check"
		ui_aviso "Validação de DNS pulada por --skip-dns-check."
		return 0
	fi

	checks_ip_publico || true
	checks_dns "$PA_DOMINIO"
}

# ------------------------------------------------------------
# Confirmação
# ------------------------------------------------------------

# main_confirmar
#
# Último ponto antes de escrever qualquer coisa. Mostra tudo que
# foi decidido e pede licença para começar.
#
# Vem depois da validação de DNS, e não antes, para o resumo poder
# dizer o que a validação concluiu. Um "aponta para esta VPS" na
# tela vale mais que a promessa de que foi verificado.
main_confirmar() {
	local certresolver="${PA_TRAEFIK_CERTRESOLVER:-omitido}"

	local conclusao="concluir pela linha de comando"
	local origem_conclusao="padrao"
	if [[ "$PA_WIZARD" -eq 1 ]]; then
		conclusao="deixar o assistente web (--wizard)"
		origem_conclusao="informado"
	fi

	# Idioma e fuso: comparar com o padrão distingue "a pessoa
	# escolheu" de "o script trouxe de fábrica" sem precisar
	# guardar mais estado no parse. Quem passar --idioma=pt_BR
	# explicitamente aparece como padrão, e isso não incomoda
	# ninguém.
	local origem_idioma="padrao"
	local origem_fuso="padrao"
	[[ "$PA_IDIOMA" != "$PA_IDIOMA_PADRAO" ]] && origem_idioma="informado"
	[[ "$PA_FUSO" != "$PA_FUSO_PADRAO" ]] && origem_fuso="informado"

	# Os três valores do Traefik entram como detectado mesmo
	# quando vieram de flag: a tela anterior, a do
	# main_confirmar_traefik, já mostrou a origem de cada um numa
	# tabela própria, e repetir aqui só tiraria peso da marca de
	# "veio de você" nas duas linhas que importam.
	# Na retomada o domínio e o e-mail vêm da instalação anterior, e
	# não da pessoa: marcá-los como "veio de você" pediria conferência
	# de um valor que ela não digitou agora.
	local origem_dominio="informado"
	local origem_email="informado"
	local email_mostrado="$PA_EMAIL_ADMIN"
	local situacao="instalação nova"
	if [[ "$PA_MAUTIC_RETOMANDO" -eq 1 ]]; then
		origem_dominio="detectado"
		situacao="retomando a instalação interrompida"
		if [[ -z "$PA_EMAIL_ADMIN" ]]; then
			email_mostrado="o que já está no banco"
			origem_email="detectado"
		elif mautic_site_url_gravado; then
			origem_email="detectado"
		fi
	fi

	# A versão só é "veio de você" quando a pessoa escolheu a mais
	# nova: é a única hipótese em que ela tem algo a conferir.
	local origem_versao="padrao"
	[[ "$PA_MAUTIC_VERSAO_ESCOLHA" == "mais-nova" ]] && origem_versao="informado"
	[[ "$PA_MAUTIC_VERSAO_ESCOLHA" == "em-andamento" ]] && origem_versao="detectado"

	ui_resumo "Confira antes de começar" \
		"Situação" "$situacao" detectado \
		"Domínio" "https://${PA_DOMINIO}" "$origem_dominio" \
		"E-mail do admin" "$email_mostrado" "$origem_email" \
		"Mautic" "$(mautic_descrever_versao)" "$origem_versao" \
		"DNS" "$PA_DNS_RESULTADO" detectado \
		"Rede do Traefik" "${PA_TRAEFIK_NETWORK:-traefik_public}" detectado \
		"Entrypoint" "${PA_TRAEFIK_ENTRYPOINT:-websecure}" detectado \
		"Certresolver" "$certresolver" detectado \
		"Idioma" "$PA_IDIOMA" "$origem_idioma" \
		"Fuso horário" "$PA_FUSO" "$origem_fuso" \
		"Pasta" "$PA_MAUTIC_DIR" padrao \
		"Conclusão" "$conclusao" "$origem_conclusao"

	ui_confirmar_resumo
}

# ------------------------------------------------------------
# Etapas 7 e 8: instalação
# ------------------------------------------------------------

main_instalar() {
	ui_marcar_alteracao
	ui_etapa "Instalando o Mautic"

	mautic_gravar_compose "$PA_TEMPLATE_MAUTIC"
	mautic_gerar_env "$PA_DOMINIO"

	mautic_baixar_imagens
	mautic_subir_banco
	mautic_subir_web

	# Antes da instalação, e fora do if, porque vale para os três
	# caminhos: linha de comando, --wizard e reexecução sobre uma
	# instalação que já existe. É o passo que evita o laço de
	# redirecionamento, e é idempotente.
	mautic_gravar_proxies || true

	if [[ "$PA_WIZARD" -eq 1 ]]; then
		ui_ok "Instalação por linha de comando pulada por --wizard"
		ui_detalhe "Conclua pelo navegador; as credenciais do banco estão"
		ui_detalhe "no bloco final e em ${PA_MAUTIC_CREDENCIAIS}."
		ui_aviso "Conclua o assistente web assim que este instalador terminar."
		ui_detalhe "Até lá ele fica aberto na internet, e quem abrir o endereço"
		ui_detalhe "primeiro cria o administrador."

		# Com --wizard o pacote de idioma entra, mas a configuração
		# não: quem completa o assistente reescreve o local.php no
		# fim, e gravar idioma e fuso antes disso seria trabalho
		# jogado fora. Com o pacote no lugar, o idioma já aparece
		# como opção na tela do assistente.
		mautic_instalar_idioma "$PA_IDIOMA" || true
		ui_detalhe "Escolha o idioma e o fuso no próprio assistente."
	else
		mautic_instalar "$PA_DOMINIO" "$PA_EMAIL_ADMIN"

		if [[ "$PA_MAUTIC_JA_INSTALADO" -eq 0 ]]; then
			# Logo depois do mautic:install, e de novo no fim: a senha
			# do admin só existe na memória deste processo, e uma queda
			# daqui até o fim a levaria junto. O "Esqueceu a senha" do
			# Mautic depende de SMTP, que o script não configura.
			mautic_gravar_credenciais "$PA_DOMINIO" "$PA_EMAIL_ADMIN"
		elif [[ -z "$PA_EMAIL_ADMIN" ]]; then
			# Retomada depois do mautic:install sem credenciais.txt.
			PA_EMAIL_ADMIN="$(mautic_email_admin_do_banco)"
		fi

		# Sempre que o script chega aqui, inclusive na retomada:
		# instalação concluída sai antes, em
		# main_checar_instalacao_anterior, então nada que a pessoa
		# tenha configurado no painel é sobrescrito. Na retomada, a
		# queda pode ter sido justamente no meio desta etapa.
		mautic_regionalizar "$PA_IDIOMA" "$PA_FUSO"
	fi

	# O container que nasce aqui monta o cache já com o endereço do
	# site, o idioma e o fuso. Ver mautic_subir_resto.
	mautic_subir_resto

	mautic_conferir_workers

	# Antes das credenciais, porque o resultado vai para o arquivo.
	mautic_testar_smtp
	mautic_gravar_credenciais "$PA_DOMINIO" "$PA_EMAIL_ADMIN"
}

# ------------------------------------------------------------
# Etapa 11: bloco final
# ------------------------------------------------------------

main_bloco_final() {
	ui_etapa "Pronto"

	local linhas=(
		"Endereço"$'\t'"https://${PA_DOMINIO}"
		"Versão"$'\t'"Mautic $(mautic_descrever_versao)"
	)

	if [[ "$PA_WIZARD" -eq 1 ]]; then
		linhas+=(
			""
			"Falta concluir pelo navegador. Na tela do banco, use:"
			"Host"$'\t'"mariadb"
			"Porta"$'\t'"3306"
			"Base"$'\t'"mautic"
			"Usuário"$'\t'"mautic"
			"Senha"$'\t'"${PA_MAUTIC_SENHA_BANCO}"
			""
			"Terminado o assistente, reinicie o Mautic uma vez, para o"
			"cache ser montado com o endereço do site:"
			"cd ${PA_MAUTIC_DIR} && docker compose restart mautic_web"
		)
	elif [[ "$PA_MAUTIC_JA_INSTALADO" -eq 1 && -z "$PA_MAUTIC_SENHA_ADMIN" ]]; then
		linhas+=(
			"E-mail"$'\t'"${PA_EMAIL_ADMIN}"
			"Senha"$'\t'"a definida na instalação anterior"
		)
	else
		linhas+=(
			"E-mail"$'\t'"${PA_EMAIL_ADMIN}"
			"Senha"$'\t'"${PA_MAUTIC_SENHA_ADMIN}"
		)
	fi

	linhas+=("" "Guardado em ${PA_MAUTIC_CREDENCIAIS}")

	ui_quadro "Mautic instalado e no ar" "${linhas[@]}"

	ui_info "Guarde num gerenciador de senhas. O arquivo não é apagado."
	ui_info "Arquivos da instalação: ${PA_MAUTIC_DIR}"

	# Medido em 2026-10-22: o IP público está na placa de rede, e a
	# requisição da conferência nem sai da máquina. Um firewall do
	# provedor fechando a 443 não apareceria nela.
	ui_vazio
	ui_info "A conferência do endereço rodou de dentro desta VPS e não"
	ui_info "passa pelo firewall do provedor. Abra no navegador para ter"
	ui_info "certeza: https://${PA_DOMINIO}"

	# Repetido aqui porque o aviso da etapa já rolou para fora da
	# tela, e esta é a primeira coisa que a pessoa vai configurar.
	if [[ "$PA_SMTP_587" == "bloqueada" ]]; then
		ui_vazio
		if [[ "$PA_SMTP_2587" == "aberta" ]]; then
			ui_aviso "A porta 587 está bloqueada nesta VPS."
			ui_detalhe "No Amazon SES, configure a porta 2587 no painel."
		else
			ui_aviso "A saída SMTP está bloqueada nesta VPS (587 e 2587)."
			ui_detalhe "Peça a liberação ao provedor antes de configurar o e-mail."
		fi
		ui_detalhe "Detalhes em ${PA_MAUTIC_CREDENCIAIS}."
	fi

	ui_vazio
	ui_info "Quer receber avisos de novas versões, correções e conteúdos"
	ui_info "da Play Ahead sobre automação de marketing?"
	ui_detalhe "https://playahead.com.br/avisos"
	ui_vazio
}

# ------------------------------------------------------------
# main
# ------------------------------------------------------------

main() {
	main_parse_flags "$@"

	ui_init "$PA_NAO_INTERATIVO"
	ui_tratar_interrupcao \
		"Para continuar, rode o mesmo comando de novo: o instalador" \
		"retoma de onde parou, sem perguntar o domínio de novo."
	ui_cabecalho

	# A atualização tem fluxo próprio. Das checagens de máquina ela só
	# precisa do bash e do root: o piso de RAM e de disco da instalação
	# não vale para uma máquina que já roda o Mautic, e o espaço que a
	# atualização precisa é conferido por ela, com a conta do backup.
	if [[ "$PA_ATUALIZAR" -eq 1 ]]; then
		ui_etapas 6
		ui_etapa "Conferindo o servidor"
		checks_bash
		checks_root
		mautic_checar_base
		mautic_atualizar
		return 0
	fi

	# Oito etapas: servidor, base, perguntas, domínio, resumo,
	# instalação, endereço e o fim.
	ui_etapas 8

	checks_sistema

	# Encerra aqui, sem tocar em nada, se a base não estiver pronta.
	mautic_checar_base

	# Antes de qualquer pergunta, para não fazer a pessoa digitar o
	# domínio à toa quando o script vai apenas reconciliar e sair.
	main_checar_instalacao_anterior

	main_perguntar
	main_validar
	main_confirmar
	main_instalar

	# Não aborta: o Mautic está no ar de qualquer jeito, e a regra do
	# projeto é não derrubar nada quando algo dá errado.
	ui_etapa "Conferindo o endereço"
	mautic_verificar_roteamento "$PA_DOMINIO" || true

	# Com --wizard ainda não há endereço gravado: o cache certo só
	# existe depois de a pessoa concluir o assistente e reiniciar.
	if [[ "$PA_WIZARD" -eq 0 ]]; then
		mautic_conferir_cookie "$PA_DOMINIO" || true
	fi

	# Último passo. A verificação acima não conta: ela avisa sem
	# derrubar, e o Mautic está instalado de qualquer jeito.
	mautic_gravar_marca

	main_bloco_final
}

# ============================================================
# Template do compose, embutido pelo build.sh
# ============================================================

mautic_template_embutido() {
	cat <<'PA_FIM_DO_TEMPLATE_MAUTIC'
# ============================================================
# PLAY AHEAD
# Mautic 7 - Docker Stack
#
# Treinamento completo de automação:
# https://impulse.playahead.com.br/
#
# Arquitetura:
# Mautic Web + MariaDB + Cron + Worker
# ============================================================
#
# ESTE ARQUIVO É GERADO PELO INSTALADOR.
#
# Se você chegou aqui pelo instalador da Play Ahead, não há nada
# a fazer: a instalação já foi concluída por linha de comando e
# as credenciais estão em credenciais.txt, nesta mesma pasta.
#
# Para reiniciar a stack:
#     cd /opt/playahead/mautic && docker compose up -d
#
# ------------------------------------------------------------
# USO MANUAL, sem o instalador
#
# 1) Crie um .env nesta pasta com:
#      MYSQL_PASSWORD=senha_forte_aqui
#      MYSQL_ROOT_PASSWORD=outra_senha_forte_aqui
#      MAUTIC_DOMAIN=mautic.seudominio.com.br
#
#    Opcional, se você JÁ tem um Traefik com outros nomes:
#      TRAEFIK_NETWORK=nome_da_sua_rede        # padrão: traefik_public
#      TRAEFIK_ENTRYPOINT=nome_do_entrypoint   # padrão: websecure
#      TRAEFIK_CERTRESOLVER=nome_do_resolver   # padrão: letsencrypt
#
#    Opcional, para trocar de versão:
#      MAUTIC_IMAGE=mautic/mautic:7.2.2-apache
#      MARIADB_IMAGE=mariadb:10.11.19
#
# 2) docker compose up -d mariadb   # espere ficar healthy
# 3) docker compose up -d mautic_web
#
# 4) Autorize o Traefik como proxy confiável. Este passo NÃO é
#    opcional: sem ele o domínio entra em laço de
#    redirecionamento e o navegador mostra
#    ERR_TOO_MANY_REDIRECTS. A variável MAUTIC_TRUSTED_PROXIES
#    abaixo não resolve sozinha; veja o comentário dela.
#
#      docker compose exec -u www-data -w /var/www/html \
#        mautic_web nano config/parameters_local.php
#
#    com este conteúdo:
#
#      <?php
#      $parameters = array(
#        'trusted_proxies' => array('0.0.0.0/0'),
#      );
#
# 5) Conclua a instalação. Duas opções:
#    a) por linha de comando, que é o que o instalador faz:
#         docker compose exec -w /var/www/html mautic_web \
#           php -d date.timezone=UTC bin/console mautic:install \
#           --admin_email=voce@exemplo.com --admin_password=SENHA \
#           --force https://mautic.seudominio.com.br
#       O -d date.timezone=UTC não é opcional: com fuso
#       brasileiro o instalador reprova na checagem de requisitos.
#    b) pelo assistente web, acessando o domínio no navegador
#       (host do banco: mariadb)
# 6) docker compose up -d            # sobe cron e worker
# 7) docker compose restart mautic_web
#    Refaz o cache do Mautic, agora com o endereço do site. Sem
#    isso o cookie de login sai sem a marca "secure".
# ============================================================

services:

  # ============================================================
  # MARIADB - Banco de dados
  # 10.11 é o MÍNIMO exigido pelo Mautic 7 (LTS, suporte até 2028)
  # ============================================================

  mariadb:
    image: ${MARIADB_IMAGE:-mariadb:10.11.19}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"

    environment:
      MYSQL_DATABASE: mautic
      MYSQL_USER: mautic
      MYSQL_PASSWORD: ${MYSQL_PASSWORD}
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      # O root do banco só entra de dentro do próprio container. Sem
      # isto a imagem cria root@%, que aceita conexão de qualquer
      # container da rede. Ninguém aqui usa o root pela rede: o Mautic
      # usa o usuário mautic, e o backup da atualização roda dentro do
      # container do banco. Só vale para banco criado do zero.
      MARIADB_ROOT_HOST: localhost
      TZ: America/Sao_Paulo

    command:
      - --character-set-server=utf8mb4
      - --collation-server=utf8mb4_unicode_ci
      - --innodb-file-per-table=1
      - --max_allowed_packet=256M     # importante para importar CSV grande

    volumes:
      - playahead_mautic_mariadb:/var/lib/mysql

    networks:
      - playahead_mautic_internal

    healthcheck:
      test:
        [
          "CMD-SHELL",
          "healthcheck.sh --connect --innodb_initialized"
        ]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 30s


  # ============================================================
  # MAUTIC WEB - O site (Apache + PHP)
  # ============================================================

  mautic_web:
    image: ${MAUTIC_IMAGE:-mautic/mautic:7.2.2-apache}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"

    # Toda vez que este container sobe, o cache compilado do Mautic é
    # jogado fora antes de o Apache começar a atender, e o entrypoint
    # original monta outro, inteiro, antes de liberar o site.
    #
    # Dois motivos. A imagem traz um cache pronto, de quando ela foi
    # construída, sem o endereço deste site: com ele o cookie de login
    # sai sem a marca "secure". E limpar o cache com o site no ar não é
    # seguro: se o container reinicia enquanto um visitante está
    # remontando o cache, ele fica pela metade e o painel responde erro
    # 500 até alguém limpar de novo. Aqui não há visitante: o Apache
    # ainda não subiu.
    #
    # Por isso, limpar o cache do Mautic é reiniciar este serviço:
    #
    #     docker compose restart mautic_web
    #
    # Não apaga nada além do cache. Temas e plugins instalados pelo
    # painel moram em outras pastas e ficam como estão.
    #
    # O chown devolve a pasta var/ ao www-data. Um comando de console
    # rodado como root deixa arquivos de root ali, e o Mautic, que roda
    # como www-data, passa a responder erro 500.
    #
    # Se var/cache não for uma pasta comum, nada é apagado, e um aviso
    # sai no log do container. As pastas var/ e var/cache são do
    # www-data, o usuário do site: quem invadisse o Mautic poderia
    # trocar uma delas por um link simbólico, e este trecho, que roda
    # como root, apagaria uma pasta "prod" no lugar para onde o link
    # aponta. Medido em 2026-11-12. O chown leva -h para agir no link,
    # e nunca no arquivo para onde ele aponta.
    entrypoint:
      - /bin/sh
      - -c
      - |
        v=/var/www/html/var
        if [ -d "$$v/cache" ] && [ ! -L "$$v" ] && [ ! -L "$$v/cache" ]; then
          rm -rf -- "$$v/cache/prod" "$$v/cache/pro_" "$$v/cache/pro~" "$$v/cache/prod.velho"
        else
          echo "playahead: AVISO: var/cache não é uma pasta comum; o cache do Mautic não foi apagado"
        fi
        chown -R -h www-data:www-data "$$v"
        exec /entrypoint.sh

    depends_on:
      mariadb:
        condition: service_healthy

    environment:

      DOCKER_MAUTIC_ROLE: mautic_web
      DOCKER_MAUTIC_LOAD_TEST_DATA: "false"

      # ----------------------------------------------------------
      # DATABASE
      # ----------------------------------------------------------

      MAUTIC_DB_HOST: mariadb
      MAUTIC_DB_PORT: 3306
      MAUTIC_DB_DATABASE: mautic
      MAUTIC_DB_USER: mautic
      MAUTIC_DB_PASSWORD: ${MYSQL_PASSWORD}

      # ----------------------------------------------------------
      # PROXY REVERSO
      #
      # ATENCAO: esta variavel NAO basta, e sozinha ela nao evita
      # o laco de redirecionamento.
      #
      # Quem chama Request::setTrustedProxies() e o middleware
      # docroot/app/middlewares/TrustMiddleware.php, e ele le a
      # configuracao de config/local.php e de
      # config/parameters_local.php. Nao le variavel de ambiente
      # nenhuma. Esta variavel chega ao container de injecao de
      # dependencia do Symfony, como parametro
      # mautic.trusted_proxies, e ali nao configura o
      # HttpFoundation.
      #
      # Medido em VPS: com a variavel abaixo definida e o JSON
      # valido, o ParameterLoader devolvia trusted_proxies como
      # array vazio, o Mautic via a requisicao como http, comparava
      # com o site_url https e devolvia 301 para https num laco
      # infinito. O log do Traefik ficava limpo.
      #
      # O instalador grava a chave em config/parameters_local.php,
      # na funcao mautic_gravar_proxies. Se voce usa este template
      # sozinho, crie o arquivo dentro do container, como
      # www-data:
      #
      #     <?php
      #     $parameters = array(
      #       'trusted_proxies' => array('0.0.0.0/0'),
      #     );
      #
      # A variavel fica aqui porque alimenta o parametro do Symfony
      # e tirar nao ganha nada. So nao confie nela para isto.
      # ----------------------------------------------------------

      MAUTIC_TRUSTED_PROXIES: '["0.0.0.0/0"]'
      MAUTIC_SITE_URL: https://${MAUTIC_DOMAIN}

      # ----------------------------------------------------------
      # FILAS - sem isso os workers não têm nada para consumir
      # ATENÇÃO: sem aspas no valor (as aspas entrariam na variável)
      # ----------------------------------------------------------

      MAUTIC_MESSENGER_DSN_EMAIL: doctrine://default
      MAUTIC_MESSENGER_DSN_HIT: doctrine://default

      # ----------------------------------------------------------
      # PHP - nomes conforme README oficial da imagem
      # ----------------------------------------------------------

      PHP_INI_VALUE_MEMORY_LIMIT: 1024M
      PHP_INI_VALUE_UPLOAD_MAX_FILESIZE: 512M
      PHP_INI_VALUE_POST_MAX_FILESIZE: 512M
      PHP_INI_VALUE_MAX_EXECUTION_TIME: 300
      PHP_INI_VALUE_DATE_TIMEZONE: America/Sao_Paulo

    volumes:
      - playahead_mautic_config:/var/www/html/config
      - playahead_mautic_media:/var/www/html/docroot/media
      - playahead_mautic_logs:/var/www/html/var/logs
      - playahead_mautic_translations:/var/www/html/docroot/translations

    networks:
      - playahead_mautic_internal
      - traefik_public

    labels:

      # ----------------------------------------------------------
      # TRAEFIK - proxy reverso + certificado SSL automático
      # O valor da regra PRECISA estar entre crases (exigência do Traefik)
      # ----------------------------------------------------------

      # "true", a não ser durante a instalação. O instalador sobe o
      # Mautic com PLAYAHEAD_PUBLICAR=false enquanto ele não está
      # instalado: sem isso, o assistente web fica aberto na internet
      # por um ou dois minutos, com os dados do banco já preenchidos,
      # e quem chegasse primeiro criaria o administrador. Terminada a
      # instalação, o container é recriado com a rota ligada.
      - "traefik.enable=${PLAYAHEAD_PUBLICAR:-true}"

      - "traefik.http.routers.playahead-mautic.rule=Host(`${MAUTIC_DOMAIN}`)"

      - "traefik.http.routers.playahead-mautic.entrypoints=${TRAEFIK_ENTRYPOINT:-websecure}"

      - "traefik.http.routers.playahead-mautic.tls=true"

      - "traefik.http.routers.playahead-mautic.tls.certresolver=${TRAEFIK_CERTRESOLVER:-letsencrypt}"

      - "traefik.http.services.playahead-mautic.loadbalancer.server.port=80"

      # Dois cuidados aplicados pelo Traefik antes de o pedido chegar
      # ao Mautic:
      #
      # HSTS: o navegador que já abriu este endereço por HTTPS não
      # volta a tentar HTTP, nem na primeira requisição de uma visita
      # nova. Um ano, só para este domínio (sem subdomínios).
      #
      # Cabeçalho "Forwarded" removido: o Mautic confia no proxy para
      # saber o IP e o protocolo do visitante, e o Traefik informa isso
      # pelos X-Forwarded-*, que ele mesmo regrava. O "Forwarded" ele
      # deixa passar como veio. Medido em 2026-11-11: qualquer pedido
      # com esse cabeçalho recebia erro 500, inclusive no pixel e no
      # mtc.js, porque os dois cabeçalhos se contradiziam.
      - "traefik.http.middlewares.playahead-mautic-seguranca.headers.stsSeconds=31536000"
      - "traefik.http.middlewares.playahead-mautic-seguranca.headers.customRequestHeaders.Forwarded="
      - "traefik.http.routers.playahead-mautic.middlewares=playahead-mautic-seguranca"

      - "traefik.docker.network=${TRAEFIK_NETWORK:-traefik_public}"

    # ----------------------------------------------------------
    # HEALTHCHECK
    # O script espera este healthcheck ficar healthy antes de
    # rodar o mautic:install. Sem ele não há como "esperar de
    # verdade", e o instalador viraria um sleep torcendo.
    # start_period alto porque o primeiro boot faz cache warmup.
    # ----------------------------------------------------------

    healthcheck:
      test:
        [
          "CMD-SHELL",
          "curl -fsS -o /dev/null http://localhost/ || exit 1"
        ]
      interval: 15s
      timeout: 10s
      retries: 20
      start_period: 120s


  # ============================================================
  # MAUTIC CRON - tarefas agendadas (campanhas, segmentos, envios)
  # ============================================================

  mautic_cron:
    image: ${MAUTIC_IMAGE:-mautic/mautic:7.2.2-apache}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"

    depends_on:
      mariadb:
        condition: service_healthy
      mautic_web:
        condition: service_started

    environment:

      DOCKER_MAUTIC_ROLE: mautic_cron

      MAUTIC_DB_HOST: mariadb
      MAUTIC_DB_PORT: 3306
      MAUTIC_DB_DATABASE: mautic
      MAUTIC_DB_USER: mautic
      MAUTIC_DB_PASSWORD: ${MYSQL_PASSWORD}

      MAUTIC_TRUSTED_PROXIES: '["0.0.0.0/0"]'
      MAUTIC_SITE_URL: https://${MAUTIC_DOMAIN}

      MAUTIC_MESSENGER_DSN_EMAIL: doctrine://default
      MAUTIC_MESSENGER_DSN_HIT: doctrine://default

      PHP_INI_VALUE_MEMORY_LIMIT: 1024M
      PHP_INI_VALUE_DATE_TIMEZONE: America/Sao_Paulo

    volumes:
      - playahead_mautic_config:/var/www/html/config
      - playahead_mautic_media:/var/www/html/docroot/media
      - playahead_mautic_logs:/var/www/html/var/logs
      - playahead_mautic_translations:/var/www/html/docroot/translations

    networks:
      - playahead_mautic_internal


  # ============================================================
  # MAUTIC WORKER - consumidores das filas (e-mail, hit, failed)
  # Só faz sentido com MAUTIC_MESSENGER_DSN_* configurado acima
  # ============================================================

  mautic_worker:
    image: ${MAUTIC_IMAGE:-mautic/mautic:7.2.2-apache}
    restart: unless-stopped
    # Log com rotação: até 5 arquivos de 20 MB, comprimidos.
    logging:
      driver: local
      options:
        max-size: "20m"
        max-file: "5"

    # Cada worker lê a configuração de e-mail (config/local.php) uma vez,
    # quando nasce, e o da imagem nunca termina: trocar o SMTP no painel
    # não chegava a ele, e o e-mail saía para o endereço antigo.
    # Com --time-limit=300 cada worker encerra a cada 5 minutos, depois
    # de terminar a mensagem em curso, e o supervisord o cria de novo,
    # já com a configuração nova.
    #
    # A imagem não oferece variável para isso, então a linha abaixo
    # acrescenta a opção ao supervisord.conf da própria imagem e chama o
    # entrypoint original. Se o formato do arquivo mudar numa versão
    # futura, nada é alterado, o worker roda como antes e o aviso sai em
    # `docker compose logs mautic_worker`.
    entrypoint:
      - /bin/sh
      - -c
      - |
        conf=/etc/supervisor/conf.d/supervisord.conf
        sed -i -E 's#^(command=php /var/www/html/bin/console messenger:consume [a-z]+)$$#\1 --time-limit=300#' "$$conf"
        grep -q -- '--time-limit=' "$$conf" || echo "playahead: AVISO: --time-limit não aplicado em $$conf; os workers não releem a configuração de e-mail sozinhos"
        exec /entrypoint.sh

    depends_on:
      mariadb:
        condition: service_healthy
      mautic_web:
        condition: service_started

    environment:

      DOCKER_MAUTIC_ROLE: mautic_worker

      MAUTIC_DB_HOST: mariadb
      MAUTIC_DB_PORT: 3306
      MAUTIC_DB_DATABASE: mautic
      MAUTIC_DB_USER: mautic
      MAUTIC_DB_PASSWORD: ${MYSQL_PASSWORD}

      MAUTIC_TRUSTED_PROXIES: '["0.0.0.0/0"]'
      MAUTIC_SITE_URL: https://${MAUTIC_DOMAIN}

      MAUTIC_MESSENGER_DSN_EMAIL: doctrine://default
      MAUTIC_MESSENGER_DSN_HIT: doctrine://default

      PHP_INI_VALUE_MEMORY_LIMIT: 1024M
      PHP_INI_VALUE_DATE_TIMEZONE: America/Sao_Paulo

      DOCKER_MAUTIC_WORKERS_CONSUME_EMAIL: 2
      DOCKER_MAUTIC_WORKERS_CONSUME_HIT: 2
      DOCKER_MAUTIC_WORKERS_CONSUME_FAILED: 2

    volumes:
      - playahead_mautic_config:/var/www/html/config
      - playahead_mautic_media:/var/www/html/docroot/media
      - playahead_mautic_logs:/var/www/html/var/logs
      - playahead_mautic_translations:/var/www/html/docroot/translations

    networks:
      - playahead_mautic_internal


# ============================================================
# VOLUMES - dados persistentes
# ============================================================

volumes:

  playahead_mautic_mariadb:
    name: playahead_mautic_mariadb

  playahead_mautic_config:
    name: playahead_mautic_config

  playahead_mautic_media:
    name: playahead_mautic_media

  playahead_mautic_logs:
    name: playahead_mautic_logs

  playahead_mautic_translations:
    name: playahead_mautic_translations


# ============================================================
# NETWORKS
# ============================================================

networks:

  playahead_mautic_internal:
    name: playahead_mautic_internal
    driver: bridge

  traefik_public:
    external: true
    name: ${TRAEFIK_NETWORK:-traefik_public}
PA_FIM_DO_TEMPLATE_MAUTIC
}

# ============================================================
# Ponto de entrada
# ============================================================

main "$@"
PA_FIM_DO_INSTALADOR_MAUTIC7
}

menu_registrar "mautic7.sh" "0.1.1" \
	"Mautic 7" \
	"Precisa da base instalada." \
	"marketing" \
	"/opt/playahead/mautic/.instalacao-concluida"

# ============================================================
# Ponto de entrada
# ============================================================

main "$@"
