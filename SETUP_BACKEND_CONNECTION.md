# 🚀 Flutter + Backend Connection Setup

## ✅ Mudanças Realizadas

### 1. **API Service** (`lib/services/api_service.dart`)
- ✔️ Substituído MockAPI pela conexão real ao backend
- ✔️ Base URL: `http://localhost:5000`
- ✔️ Métodos de autenticação: login, register, forgot password
- ✔️ Gerenciamento de JWT token (SharedPreferences)
- ✔️ Métodos para: tours, trips, users, chats

### 2. **Screens Atualizadas**
- ✔️ **login_screen.dart** - Usa `ApiService.login()`
- ✔️ **register_screen.dart** - Usa `ApiService.register()`
- ✔️ **forgot_password_screen.dart** - Usa `ApiService.forgotPassword()`
- ✔️ **tour_list_screen.dart** - Já estava usando ApiService

### 3. **Dependencies**
- ✔️ Adicionado `shared_preferences: ^2.2.2` para persistir token

### 4. **main.dart**
- ✔️ Inicializa API Service ao iniciar o app

---

## 📋 Próximos Passos

### 1. **Instale as Dependências**
```bash
cd /d/dienthoai/1/fellow4u
flutter pub get
```

### 2. **Inicie o Backend**
```bash
cd /d/dienthoai/1/fellow4u/fellow4u-backend
npm install    # Se nunca foi instalado
npm start      # ou: node server.js
```
Backend rodará em: `http://localhost:5000`

### 3. **Configure a URL do Backend (Importante!)**

#### Configuração Atual:
URL já está configurada com IP da máquina em `api_service.dart`:
```dart
static const String baseUrl = "http://192.168.1.15:5000";
```

Isso funcionará para:
- ✅ Emulator (Android/iOS)
- ✅ Dispositivo físico (na mesma rede WiFi)
- ✅ Desktop/Web

#### Se precisar mudar novamente:
```bash
# Descubra o IP da sua máquina
# Windows
ipconfig
# Procure por "IPv4 Address"

# Mac/Linux
ifconfig | grep inet
```

Depois atualize em `lib/services/api_service.dart`:
```dart
static const String baseUrl = "http://SEU_IP:5000";
```

### 4. **Certifique-se que o Backend está Rodando**
```bash
# Teste em outro terminal
curl http://localhost:5000/api/tours
# Deve retornar um JSON com os tours
```

### 5. **Rode a Aplicação Flutter**
```bash
flutter run
```

---

## 🧪 Testando a Conexão

### Login/Signup
1. Abra a app
2. Vá para **Sign Up**
3. Preencha os dados e clique em **SIGN UP**
4. Se funcionar, você será redirecionado para **Login**
5. Faça login com os dados que criou

### Ver Logs da Resposta
Se houver erro, verifique:
1. Backend está rodando? (`npm start`)
2. URL está correta? (http://localhost:5000)
3. MongoDB está rodando? (se necessário)
4. Confira logs do backend no terminal

---

## 📡 API Endpoints

| Método | Endpoint | Descrição | Autenticação |
|--------|----------|-----------|--------------|
| POST | `/api/auth/login` | Fazer login | ❌ |
| POST | `/api/auth/register` | Criar conta | ❌ |
| POST | `/api/auth/forgot-password` | Recuperar senha | ❌ |
| GET | `/api/tours` | Listar tours | ✅ |
| GET | `/api/tours/:id` | Detalhes do tour | ✅ |
| POST | `/api/tours` | Criar tour | ✅ |
| GET | `/api/users` | Listar users | ✅ |
| GET | `/api/trips` | Listar trips | ✅ |
| POST | `/api/trips` | Criar trip | ✅ |
| GET | `/api/chats` | Listar chats | ✅ |
| POST | `/api/chats/:id/messages` | Enviar mensagem | ✅ |

✅ = Requer Bearer Token

---

## 🔧 Personalizando a Conexão

### Mudar URL de Produção
Edite `lib/services/api_service.dart`:
```dart
static const String baseUrl = "https://seu-backend-producao.com";
```

### Adicionar Novos Endpoints
Exemplo:
```dart
static Future<Map<String, dynamic>> getProfile() async {
  try {
    final response = await http.get(
      Uri.parse("$userUrl/profile"),
      headers: _getHeaders(),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load profile");
    }
  } catch (e) {
    throw Exception("getProfile error: $e");
  }
}
```

### Usar em uma Screen
```dart
import '../services/api_service.dart';

// Dentro de um botão ou initState
try {
  final profile = await ApiService.getProfile();
  print(profile);
} catch (e) {
  print(e);
}
```

---

## ⚠️ Troubleshooting

### "Connection refused"
- Backend não está rodando
- Verifique: `npm start` no terminal do backend

### "Failed to resolve localhost"
- Usando emulator? Use IP da máquina em vez de localhost
- Verifique a URL em `api_service.dart`

### "401 Unauthorized"
- Token expirou ou não foi salvo
- Faça login novamente

### "CORS error"
- Backend já tem CORS ativado (`cors()` no middleware)
- Se ainda assim falhar, verifique se backend está em `localhost:5000`

---

## 📝 Notas

- Token JWT é salvo automaticamente em SharedPreferences
- Token é enviado em todos os requests (Bearer token no header)
- App carrega token ao iniciar (`ApiService.init()`)
- Ao fazer logout, token é deletado

---

Pronto! Agora a Flutter app está conectada ao backend Node.js! 🎉
