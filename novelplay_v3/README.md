# NovelPlay — integração com catálogos autorizados

Projeto Android Flutter que permite catálogo, busca, episódios e reprodução MP4/HLS.

## Pesquisa do Vanta Surf — 30/10/2026

O APK fornecido contém referências a `/api/playlet/index_recommend`, `/api/playlet/info`,
`/api/playlet/channel_list` e `/api/playlet/topic_video_list`. Também inclui o
domínio `vantasurf.7nkznc.com`, mas **não há confirmação de que esse host
hospede tais rotas** nem de API pública autorizada para terceiros.

**Não há integração funcional com os vídeos do Vanta Surf.** O aplicativo mostra
um aviso explícito e um catálogo de demonstração quando não existe fonte autorizada.

## Como conectar uma fonte autorizada

No GitHub, vá em Settings > Secrets and variables > Actions > Variables:
- `CATALOG_URL`: endereço HTTPS de um arquivo JSON contendo lista de novelinhas com episódios.
- OU `API_BASE_URL`: endereço HTTPS de um servidor com API liberada para terceiros.
- Opcionalmente `API_INDEX_PATH`, `API_INFO_PATH`, `API_INFO_ID_PARAM`.

O adaptador atual espera JSON via GET sem autenticação. Será necessário adaptar
ao contrato real fornecido pelo operador; rotas estáticas encontradas em APK
não comprovam método ou parâmetros. Nunca use credenciais extraídas de outro aplicativo,
nem contorne controles de acesso ou proteção dos vídeos.

## Build

Abra a aba Actions e execute **Gerar NovelPlay v3 (APK)**. Após sucesso,
baixe o artefato `NovelPlay-v3-APK` e extraia `app-release.apk`.

## Catálogo ReelShort (fonte comunitária opcional)

Referência: https://github.com/wanglinsaputra/Rest-Api-ReelShort (MIT).
O proxy expõe `/recommended` e `/episodes/{book_id}` sob
`/api/v1/reelshort`. Este adaptador lê somente títulos, capas e a
numeração dos episódios. **Não consulta `/video` nem incorpora links HLS de
conteúdo protegido.** É preciso obter autorização da plataforma/detentores dos
direitos para disponibilizar os vídeos em outro aplicativo.

Configure `REELSHORT_API_URL` como variável do GitHub Actions com a URL
completa do prefixo do proxy, por exemplo `https://SEU-SERVIDOR/api/v1/reelshort`.
O serviço de metadados do NovelPlay foi criado no plano gratuito do Render em
https://novelplay-api.onrender.com. O aplicativo usa por padrão
https://novelplay-api.onrender.com/api/v1/reelshort, sem exigir configuração
manual. A API continua **não oficial** e pode parar de funcionar se a
estrutura interna do site mudar; não oferece reprodução dos vídeos.
Para apontar a outro servidor, altere o endereço no botão de conexão.

## Assistir na página oficial (integrado ao aplicativo)

O catálogo e os números de episódios vêm do formato de metadados do
[Rest-Api-ReelShort](https://github.com/wanglinsaputra/Rest-Api-ReelShort).
O botão **Assistir no ReelShort** abre a página oficial
`https://www.reelshort.com/id/movie/{slug}-{book_id}` numa WebView do
NovelPlay. O usuário pode escolher o episódio pelo site oficial, que aplica
suas próprias regras de acesso e assinatura.

A implementação não usa o endpoint de HLS do scraper, não injeta
credenciais, não remove DRM e não desbloqueia episódios premium.
O player próprio continua disponível para catálogos com vídeos autorizados.
Caso a WebView não reproduza vídeo ou solicite uma ação incompatível com a
WebView, use **Copiar link oficial** e abra no navegador.


## Episódios dentro do NovelPlay

A partir da versão 0.4, o app exibe a lista completa de episódios consultados
na API comunitária, sem redirecionar para o site. Episódios que a própria página
pública identifica como gratuitos podem solicitar um link HLS usando
`GET /api/v1/reelshort/video/{book_id}/{numero}?filtered_title=...&chapter_id=...`
e reproduzi-lo no player Flutter. Episódios pagos permanecem bloqueados e nunca
são requisitados. A disponibilidade pode mudar; a plataforma não garante
reprodução ou autorização para uso por terceiros.


## DramaBos (versão 0.5)

A tela principal usa a API `https://dramabos.live` diretamente no celular,
com os 42 provedores anunciados no diretório público. Inclui seleção
de plataforma, pesquisa, listagem de dramas e episódios e player Flutter
para os episódios explicitamente marcados como gratuitos (`locked:false`).
Episódios bloqueados nunca solicitam URL de vídeo. Não abre sites externos.

De acordo com a documentação pública, o acesso gratuito da DramaBos
não exige chave. O serviço pode responder HTTP 403 (Cloudflare 1010)
dependendo da origem; o app informa esse erro, sem contorná-lo.
Não foi possível verificar a reprodução real na infraestrutura
do GitHub/Render porque as consultas foram bloqueadas pelo provedor.


## Integração Google Drive API v3 — OAuth somente leitura

A aba **Meu Drive** autentica diretamente no Google usando Google Sign-In e consulta a API oficial Drive v3. O aplicativo solicita exclusivamente o escopo:

`https://www.googleapis.com/auth/drive.readonly`

A tela lista as pastas e arquivos, lê capas e reproduz os vídeos com token OAuth no cabeçalho HTTP. A chave `DRIVE_API_KEY` não é mais necessária para esse fluxo. A pasta principal configurada no app é `1O28a3-3bmKkVj_3dS9HlWX0Owyn3eFts`; a conta Google conectada precisa ter permissão de leitura sobre ela. A pasta não precisa ser pública.

### Configuração no Google Cloud

1. Ative **Google Drive API** no projeto Google Cloud.
2. Configure a tela de consentimento OAuth. Se o aplicativo estiver em modo de teste, adicione a conta Google que será usada no telefone à lista de usuários de teste.
3. Crie uma credencial OAuth do tipo **Android**, com o pacote `com.example.novelinha_app` e o SHA-1 da assinatura do APK que será instalado.
4. Instale o APK produzido pela mesma execução cujo SHA-1 foi usado. O workflow mostra esse fingerprint no log.
5. Na aba **Meu Drive**, toque em **Conectar com Google** e escolha a conta que consegue abrir a pasta principal.

**Importante:** os workflows atuais assinam builds de teste com uma chave de depuração gerada no CI; por isso, o SHA-1 pode mudar entre execuções. Para uma instalação atualizada sem refazer o cadastro OAuth, será necessário configurar uma chave de assinatura persistente e guardá-la em secrets do GitHub. Não envie chaves privadas, tokens ou senhas pelo chat.

O escopo `drive.readonly` permite listar, baixar e reproduzir arquivos, mas não permite criar, editar, enviar ou excluir arquivos. O fluxo administrativo de upload que já existe no backend é separado e continua exigindo uma credencial de servidor com permissão de escrita; ele não é usado pela tela de leitura do Drive.

### Histórico e ordenação

O histórico de reprodução permanece local no aparelho. A lista de episódios agora interpreta nomes como `S01E03`, `2x11`, `EP. 09`, `Episódio 10` e `12 - título`, ordenando pelo número do episódio. Os casos reconhecidos têm testes automatizados em `test/episode_sort_test.dart`.

## Estado da autenticação Google Drive — 05/11/2026

A aba **Meu Drive** usa agora OAuth Google direto no aplicativo, com escopo somente leitura. Separadamente, o painel administrativo mantém a conexão OAuth de servidor para enviar vídeos, recuperar arquivos antigos e verificar áudio/vídeo no Drive. O cliente OAuth é do tipo **Aplicativo da Web** e usa a URI de retorno `https://novelplay-api-ee5f.onrender.com/google-drive/callback`.

A conexão OAuth de upload solicita atualmente o escopo `https://www.googleapis.com/auth/drive` (leitura e escrita), pois o servidor cria pastas, envia vídeos e atualiza arquivos existentes. Isso **não é um escopo somente leitura**. Um token `drive.readonly` não pode executar os uploads solicitados; para voltar a somente leitura seria necessário remover as funções de escrita ou redesenhar o fluxo com outro consentimento/permissão.

O workflow **Preparar Android e obter SHA-1 do Novelinha** foi corrigido para criar um keystore de depuração antes de executar `signingReport` e falhar caso o SHA-1 não apareça. O workflow principal de APK também gera e exibe o SHA-1 da assinatura usada no APK ARM64.



### Package Android e correspondência do SHA-1

Os workflows de Android usam o identificador `com.example.novelinha_app`. Para configurar o OAuth de um APK, use o SHA-1 e instale o APK produzidos **pela mesma execução** do workflow; não misture o fingerprint de uma execução com o APK de outra. O workflow principal **Gerar NovelPlay v3 (APK)** exibe o SHA-1 antes de compilar o APK ARM64.

A chave de depuração criada no CI é temporária. O fingerprint pode mudar na próxima execução. Para atualizações contínuas com o mesmo cliente OAuth, ainda será preciso adotar uma chave persistente protegida por secret do GitHub.

## Login e painel administrativo — correção 0.5.7

A tela de autenticação continua sendo a entrada do aplicativo quando não há sessão válida. O menu do perfil no topo permite **Trocar conta / abrir login** ou sair. A sessão salva o perfil localmente para suportar o tempo de inicialização do plano gratuito do Render; o token continua sendo validado pelo endpoint `/auth/me`, e sessões rejeitadas com HTTP 401/404 são apagadas.

O painel administrativo agora possui duas áreas:
- **Usuários:** lista as contas cadastradas por meio de `GET /admin/users`.
- **Catálogo:** lista as novelinhas publicadas e permite cadastrar uma série e adicionar episódios com link HTTPS, usando os endpoints protegidos `POST /admin/catalog/series` e `POST /admin/catalog/series/:id/episodes`.

O botão administrativo só aparece quando o backend confirma `role=admin`. O usuário administrador é criado pelo serviço Render com as variáveis `ADMIN_USERNAME`, `ADMIN_EMAIL` e `ADMIN_PASSWORD`; o painel exige que essas variáveis estejam configuradas corretamente no serviço. O app usa a API implantada em `https://novelplay-api-ee5f.onrender.com`.

A compilação Android desta alteração é disparada automaticamente pelo GitHub Actions. A funcionalidade ainda precisa ser validada em aparelho com login real de usuário e administrador; a compilação, isoladamente, não comprova que a senha/conta administrativa configurada no Render está correta.


### Correção de acesso às capas do Google Drive

As miniaturas das séries também usam a API oficial Drive v3 (`files/{id}?alt=media`) com o cabeçalho OAuth `Authorization: Bearer` e, quando necessário, `X-Goog-Drive-Resource-Keys`. Isso evita depender de links públicos do tipo `drive.google.com/uc?export=view`: capas em pastas privadas podem ser carregadas pela mesma conta que já autorizou o escopo somente leitura. O teste unitário `drive_resource_test.dart` valida a URL e os cabeçalhos sem usar credenciais reais.


### Verificação automatizada

O CI executa toda a suíte de testes Flutter, incluindo ordenação numérica de episódios, construção de requisições autenticadas do Drive e um teste de widget da tela de diagnóstico. O teste de widget substitui o arquivo padrão criado automaticamente pelo Flutter, que não correspondia ao nome real do pacote nem à estrutura deste aplicativo.
