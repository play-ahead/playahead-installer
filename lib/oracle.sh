#!/usr/bin/env bash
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
