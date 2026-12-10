#!/usr/bin/env bash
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
PA_BUILD="desenvolvimento"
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
