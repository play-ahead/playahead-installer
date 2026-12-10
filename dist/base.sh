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
