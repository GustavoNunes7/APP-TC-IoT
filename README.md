# APP-TC-IoT

Aplicativo mobile complementar ao **TechCampus**, criado para realizar a validação do token de retirada e solicitar a autorização da máquina inteligente integrada ao ESP8266.

O aplicativo faz parte da solução TechCampus, conectando a experiência do aluno ao backend do sistema e ao dispositivo físico de retirada.

## Imagens do projeto

Adicione as capturas de tela na pasta indicada e substitua os caminhos abaixo.

### Tela inicial
![Tela inicial do aplicativo](docs/images/tela-inicial.png)

### Digitação do token
![Tela de digitação do token](docs/images/digitacao-token.png)

### Validação e autorização
![Tela de validação do token](docs/images/validacao-token.png)

### Aplicativo em funcionamento
![Aplicativo em um celular](docs/images/app-celular.png)

## Funcionalidades

- Interface mobile com identidade visual TechCampus.
- Entrada e apresentação de token numérico de seis dígitos.
- Comunicação com o backend TechCampus pela rede.
- Verificação de disponibilidade do servidor.
- Validação do token junto à API.
- Solicitação de autorização da máquina após a validação.
- Exibição do resultado da validação e encaminhamento para a tela de status.

> O aplicativo solicita a autorização ao backend. A execução física é realizada pelo ESP8266, que consulta a fila de comandos do servidor. A tela de saúde do aplicativo verifica a API; ela não representa, por si só, a telemetria ou o estado físico do ESP8266.

## Tecnologias

- React Native
- Expo SDK 58
- Expo Router
- JavaScript
- Fetch API

## Como o fluxo funciona

1. O aluno recebe um token de retirada gerado pelo TechCampus após a confirmação do pagamento.
2. O aluno informa o token de seis dígitos no aplicativo.
3. O aplicativo envia o token para a API TechCampus validar.
4. Se a validação for positiva, o aplicativo solicita a autorização da máquina.
5. O backend registra um comando pendente.
6. O ESP8266 consulta o backend e recebe o comando autorizado.
7. O dispositivo executa a liberação física.
8. O ESP8266 envia a confirmação da execução ao backend, que registra a retirada.

## Requisitos

- Node.js compatível com o Expo SDK utilizado.
- npm.
- Backend TechCampus em execução.
- Expo Go compatível com o SDK do projeto ou ambiente Android configurado.
- Para celular físico: notebook e celular conectados à mesma rede local.

## Instalação

Clone ou baixe o repositório e abra o terminal na pasta do aplicativo:

```bash
npm install
```

## Configuração da API

O endereço do backend é definido pela variável `EXPO_PUBLIC_API_URL`.

Crie um arquivo `.env` na raiz do aplicativo:

```env
EXPO_PUBLIC_API_URL=http://IP_DO_SERVIDOR:3022
```

Substitua `IP_DO_SERVIDOR` pelo endereço IPv4 do computador que está executando o TechCampus.

### Celular físico

1. Inicie o backend TechCampus no computador.
2. Conecte o celular e o computador à mesma rede Wi-Fi ou ao mesmo ponto de acesso.
3. No Linux, descubra o IP com `hostname -I`. No Windows, use `ipconfig`.
4. Configure o endereço no arquivo `.env`.
5. No navegador do celular, teste:

   ```text
   http://IP_DO_SERVIDOR:3022/api/saude
   ```

6. Se a API responder indicando que está online, inicie o Expo.

Não use `localhost` ou `127.0.0.1` no celular físico: esses endereços apontam para o próprio aparelho.

### Emulador Android

Para acessar o backend executado no mesmo computador do Android Emulator, use:

```env
EXPO_PUBLIC_API_URL=http://10.0.2.2:3022
```

Se a porta do backend for diferente, atualize o endereço.

## Executar o aplicativo

Inicie o Expo:

```bash
npx expo start
```

Para limpar o cache e carregar novamente as configurações:

```bash
npx expo start -c
```

Com o Expo iniciado, abra o projeto pelo Expo Go ou pelo emulador Android compatível.

## Integração com o backend

O aplicativo utiliza as seguintes rotas:

| Método | Rota | Finalidade |
|---|---|---|
| `GET` | `/api/saude` | Verificar se a API está online |
| `POST` | `/api/iot/validar` | Validar o token de retirada |
| `POST` | `/api/iot/autorizar` | Solicitar autorização e registrar o comando para o dispositivo |

A validação envia um JSON com o token:

```json
{
  "token": "123456"
}
```

O exemplo é ilustrativo. Utilize um token válido gerado pelo ambiente TechCampus de demonstração.

## Integração com o ESP8266

O aplicativo não se conecta diretamente ao ESP8266. A comunicação é intermediada pelo backend TechCampus:

- O APP envia a validação e a solicitação de autorização.
- O servidor mantém a fila de comandos.
- O ESP8266 consulta a rota de comandos autenticando a requisição com a chave do dispositivo.
- Após executar a liberação, o ESP8266 comunica a conclusão ao backend.

A chave do dispositivo é uma credencial privada do ambiente. Não a coloque neste repositório, no código do aplicativo ou em imagens do README.

## Estrutura do projeto

```text
APP-TC-IoT/
├── src/
│   ├── app/                 # Telas e navegação
│   ├── components/          # Componentes reutilizáveis
│   ├── constants/           # Cores e constantes visuais
│   ├── hooks/               # Hooks da aplicação
│   └── services/            # Comunicação com a API
├── app.json
├── package.json
└── README.md
```

## Solução de problemas

### O aplicativo não conecta ao servidor

- Confirme se o TechCampus está em execução.
- Confira o IP e a porta configurados em `EXPO_PUBLIC_API_URL`.
- Confirme que o celular e o computador estão na mesma rede.
- Teste `/api/saude` no navegador do celular.
- Verifique se o firewall permite a conexão.
- Reinicie o Expo com `npx expo start -c` depois de alterar o arquivo `.env`.

### O servidor está online, mas o token não é autorizado

- Confira se o token tem exatamente seis dígitos.
- Confirme se o token pertence a um pedido válido.
- Verifique no TechCampus se o pagamento foi confirmado e se o token não foi utilizado ou expirou.

### O aplicativo autoriza, mas a máquina não executa

A autorização do aplicativo cria um comando no backend. Confira se o ESP8266 está ligado, conectado à mesma rede do servidor, configurado com o endereço correto e com a chave de dispositivo correspondente. Verifique também o firmware e as conexões físicas do protótipo.

## Projeto

**APP-TC-IoT — TechCampus | SENAI**

Aplicativo mobile desenvolvido como parte da solução integrada TechCampus, unindo sistema web, aplicativo e dispositivo IoT para demonstrar um processo de retirada inteligente.
