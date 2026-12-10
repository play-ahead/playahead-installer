# Instalar na VPS ARM da Oracle: passo a passo do teste

Para quem vai instalar a base e o Mautic 7 numa VPS ARM da Oracle Cloud com a
versão 0.1.1 do instalador, e mandar o retorno. É a primeira vez que o
instalador roda em ARM e na Oracle: travar faz parte do teste, e o que você
anotar vira correção.

Leva uns 20 minutos, mais o tempo do DNS.

## O que ter em mãos antes de começar

- **Acesso SSH à VPS**, com um usuário que pode usar `sudo`.
- **Acesso ao painel da Oracle** (cloud.oracle.com), na conta dona da VPS.
- **O domínio do Mautic**, por exemplo `mautic.suaempresa.com.br`.
- **O subdomínio do Portainer**, por exemplo `painel.suaempresa.com.br`. É
  opcional: se não quiser o Portainer, aperte Enter na pergunta dele.
- **Um e-mail** para o Let's Encrypt avisar sobre o certificado SSL.
- **Quem cria os registros no DNS** do domínio. Combine isso antes: sem o
  registro, o certificado não sai.

## 1. Antes da instalação

**Abra as portas 80 e 443 no painel da Oracle.** O instalador não consegue
fazer isso, e sem elas o certificado SSL não sai.

1. Entre em cloud.oracle.com e abra Compute > Instances.
2. Clique na VPS. Na aba Networking (ou na parte Primary VNIC), clique no
   nome da Subnet.
3. Na Subnet, abra Security (ou Security Lists) e clique na Default Security
   List.
4. Clique em Add Ingress Rules e preencha:
   - Source CIDR: `0.0.0.0/0`
   - IP Protocol: TCP
   - Destination Port Range: `80,443`
5. Clique em Add Ingress Rules para salvar.

Abra só a 80 e a 443, mais nada.

**Crie os registros no DNS.** Um registro do tipo A para o domínio do Mautic,
e outro para o do Portainer, os dois apontando para o IP público da VPS (o
painel da Oracle mostra o IP na página da instância). Se o domínio está no
Cloudflare, deixe a nuvenzinha cinza (só DNS) nesta primeira instalação.

Para conferir se o DNS já chegou na VPS, rode lá:

    getent hosts mautic.suaempresa.com.br

Tem de aparecer o IP público da VPS. Sem isso, espere alguns minutos e tente
de novo antes de seguir.

## 2. Baixar e ler o instalador

Na VPS, numa pasta qualquer (a sua pasta pessoal serve):

    curl -sL https://raw.githubusercontent.com/play-ahead/playahead-installer/claude/suporte-arm-oracle-80b66c/dist/playahead.sh -o playahead.sh
    less playahead.sh

No `less`, as setas descem, e o `q` sai. O link só funciona depois de o ramo
ser publicado no GitHub: se ele der erro 404, avise o Fábio.

## 3. A base

    sudo bash playahead.sh

Escolha **1** (Base). O que vai aparecer:

- Em "Conferindo o servidor", um aviso de que o suporte a ARM é novo. É
  esperado.
- Em "Descobrindo a situação desta máquina", a linha **VPS da Oracle Cloud**,
  dizendo que o firewall do Ubuntu vai ser liberado nas portas 80 e 443.
- As perguntas: o e-mail do certificado e o subdomínio do Portainer.
- A tela "Confira antes de começar", com o passo a passo do painel da Oracle
  logo embaixo. Se você já abriu as portas no passo 1, responda que pode
  começar.

Quando terminar, a lista do menu volta.

## 4. O Mautic

Escolha **2** (Mautic 7). Ele pergunta o domínio, o e-mail do administrador,
confirma os nomes do Traefik (Enter aceita) e a versão (Enter fica na
recomendada). Depois corre sozinho por alguns minutos.

No fim aparece um quadro com o endereço, o usuário e a senha. **Guarde a
senha num gerenciador de senhas agora.** Ela também fica em
`/opt/playahead/mautic/credenciais.txt`, que só o root lê.

Para sair do menu, digite `0`.

## 5. Conferir

Marque o que funcionou e o que não:

1. O Mautic abre no navegador, com cadeado, e o login entra.
2. O Portainer abre no navegador, com cadeado, e o login entra (a senha está
   em `/opt/playahead/portainer/credenciais.txt`).
3. O agente de vídeo continua funcionando: o painel abre e um render termina
   normalmente.
4. Depois do próximo reinício da VPS, o Mautic volta sozinho (pode levar um
   minuto depois que a VPS liga).

## 6. Se a VPS tem o vigia de segurança do agente de vídeo

A instalação abre de propósito as portas 80 e 443, e o vigia vai avisar no
Telegram que apareceu porta nova. Depois de conferir que está tudo certo, na
pasta do agente:

    python3 -m agente.seguranca_vps --aceitar

## 7. Opcional: dar prioridade à edição de vídeo

Se o render ficar mais lento com o Mautic instalado, o README tem a receita
para o Mautic ceder o processador quando o render precisar: a seção "VPS
dividida com outro trabalho pesado". Faça logo depois de instalar.

## Quando travar

Não apague nada e não rode a instalação de novo antes de anotar:

1. **Em que etapa parou.** Aparece no título, no formato `[3/8] Título`.
2. **Uma foto ou print da tela**, com as últimas linhas.
3. **A versão**, com:

       sudo bash base.sh --version
       sudo bash mautic7.sh --version

   (o menu deixa os dois arquivos na pasta em que você rodou.)

Se o problema for o certificado SSL (o navegador mostra alerta de segurança),
mande também o resultado de:

    sudo iptables -S INPUT
    sudo docker ps

Depois de anotar, pode rodar o mesmo comando de novo: a instalação continua
de onde parou e não apaga nada.

## Como mandar o retorno

Mande para o Fábio, numa mensagem só: o que funcionou, o que travou (com a
etapa, o print e a versão) e o que ficou confuso na tela, mesmo que tenha
dado certo no fim. Frase que você precisou ler duas vezes também é retorno.

**Nunca mande senha**: nem o `credenciais.txt`, nem print do quadro final com
a senha à mostra, nem o conteúdo do `.env`. Se o print mostrar a senha, corte
antes de mandar.
