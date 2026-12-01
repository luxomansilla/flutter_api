# Flutter API - Guía de Uso Completa

## 📚 Tabla de Contenidos

1. [Instalación](#instalación)
2. [Configuración Inicial](#configuración-inicial)
3. [Uso Básico](#uso-básico)
4. [Características Avanzadas](#características-avanzadas)
5. [Widget Builders](#widget-builders)
6. [Manejo de Errores](#manejo-de-errores)
7. [Referencia de API](#referencia-de-api)
8. [Mejores Prácticas](#mejores-prácticas)

---

## Instalación

Agrega el paquete a tu `pubspec.yaml`:

```yaml
dependencies:
  flutter_api: ^1.0.0
```

Ejecuta:

```bash
flutter pub get
```

---

## Configuración Inicial

### Configuración Básica

```dart
import 'package:flutter_api/api.dart';

void main() {
  // Configurar la URL base de tu API
  Api.baseUri = Uri.parse('https://api.ejemplo.com');
  
  // Headers globales (aplicados a todas las peticiones)
  Api.headers['Content-Type'] = 'application/json';
  Api.headers['Accept'] = 'application/json';
  
  // Parámetros globales (agregados a todas las URLs)
  Api.globalParams['api_version'] = 'v1';
  Api.globalParams['app_id'] = 'mi_app_123';
  
  runApp(MyApp());
}
```

### Configuración Avanzada

```dart
class ApiConfig {
  static void initialize() {
    // Configuración básica
    Api.baseUri = Uri.parse('https://api.ejemplo.com');
    
    // Configurar timeouts
    Api.setDefaultTimeout(Duration(seconds: 30));
    Api.connectionTimeout = Duration(seconds: 10);
    
    // Configurar reintentos automáticos
    Api.setRetryConfig(
      retries: 3,
      delay: Duration(seconds: 2),
    );
    
    // Habilitar logging (solo en desarrollo)
    Api.debugMode = true;
    Api.verboseLogging = true;
    Api.printRequests = true;
    Api.printResponses = true;
    
    // Rutas de datos y errores por defecto
    Api.globalDataPath = 'data';
    Api.globalErrorPath = 'error';
    
    // Error handler global
    Api.onErrorEnhanced = (url, error, statusCode) {
      print('❌ Error en $url');
      print('   Mensaje: $error');
      print('   Código HTTP: $statusCode');
      
      // Enviar a servicio de analytics/logging
      // Analytics.logError(url, error, statusCode);
    };
    
    // Configurar interceptores
    _setupInterceptors();
  }
  
  static void _setupInterceptors() {
    // Interceptor de autenticación
    Api.addRequestInterceptor((request) async {
      final token = await _getAuthToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      return request;
    });
    
    // Interceptor de logging
    Api.addResponseInterceptor((response) async {
      print('📥 Response ${response.statusCode} de ${response.request?.url}');
      return response;
    });
  }
  
  static Future<String?> _getAuthToken() async {
    // Obtener token del storage
    return 'tu_token_aqui';
  }
}
```

---

## Uso Básico

### GET Request

```dart
// GET simple
var response = await Api.get<Map>('/usuarios/1');

if (response.isSuccess) {
  print('Usuario: ${response.data['name']}');
  print('Email: ${response.data['email']}');
} else {
  print('Error: ${response.error}');
}

// GET con parámetros
var response = await Api.get<Map>(
  '/usuarios',
  args: {
    'page': '1',
    'limit': '10',
    'sort': 'name',
  },
);

// GET con configuración específica
var response = await Api.get<Map>(
  '/productos',
  timeout: Duration(seconds: 15),
  retries: 2,
  headers: {'X-Custom-Header': 'valor'},
);
```

### POST Request (Crear datos)

```dart
// POST simple
var response = await Api.set<Map>(
  '/usuarios',
  args: {
    'name': 'Juan Pérez',
    'email': 'juan@ejemplo.com',
    'age': '30',
  },
);

if (response.isSuccess) {
  print('Usuario creado con ID: ${response.data['id']}');
}

// POST con timeout y retry
var response = await Api.set<Map>(
  '/ordenes',
  args: {
    'product_id': '123',
    'quantity': '2',
  },
  timeout: Duration(seconds: 20),
  retries: 3,
);
```

### PUT Request (Actualizar datos)

```dart
var response = await Api.put<Map>(
  '/usuarios/1',
  args: {
    'name': 'Juan Pérez Actualizado',
    'email': 'juan.nuevo@ejemplo.com',
  },
);

if (response.isSuccess) {
  print('Usuario actualizado');
}
```

### DELETE Request

```dart
var response = await Api.get<Map>(
  '/usuarios/1',
  method: 'delete',
);

if (response.isSuccess) {
  print('Usuario eliminado');
}
```

### Upload de Archivos

```dart
import 'package:http/http.dart' as http;
import 'dart:io';

Future<void> uploadImage(File imageFile) async {
  // Crear multipart file
  var multipartFile = await http.MultipartFile.fromPath(
    'image',
    imageFile.path,
    filename: 'avatar.jpg',
  );
  
  // Enviar
  var response = await Api.set<Map>(
    '/usuarios/avatar',
    files: [multipartFile],
    args: {
      'user_id': '123',
      'type': 'avatar',
    },
    timeout: Duration(seconds: 60),
  );
  
  if (response.isSuccess) {
    print('Imagen subida: ${response.data['url']}');
  }
}
```

---

## Características Avanzadas

### 1. Tipos de Respuesta Especializados

#### ApiResponseList<T>

Para endpoints que retornan listas/arrays:

```dart
// GET de lista de usuarios
var response = await Api.getList<Map>('/usuarios');

if (response.isSuccess) {
  print('Total usuarios: ${response.count}');
  print('Lista vacía: ${response.isEmpty}');
  
  // Iterar sobre los items
  for (var user in response.items) {
    print('- ${user['name']}');
  }
  
  // Acceso seguro por índice
  var firstUser = response.itemAt(0);
  if (firstUser != null) {
    print('Primer usuario: ${firstUser['name']}');
  }
  
  // Filtrar items
  var activeUsers = response.where((user) => user['active'] == true);
  print('Usuarios activos: ${activeUsers.length}');
  
  // Mapear items
  var names = response.map((user) => user['name'] as String);
  print('Nombres: ${names.join(', ')}');
}
```

#### ApiResponseMap<K, V>

Para endpoints que retornan objetos/diccionarios:

```dart
// GET de configuración
var response = await Api.getMap<String, dynamic>('/config/app');

if (response.isSuccess) {
  print('Total configuraciones: ${response.count}');
  
  // Acceso seguro a valores
  var theme = response.getValue('theme');
  print('Theme: $theme');
  
  // Valor con default
  var language = response.getValueOrDefault('language', 'es');
  print('Idioma: $language');
  
  // Verificar si existe una clave
  if (response.containsKey('notifications')) {
    var notifications = response.getValue('notifications');
    print('Notificaciones: $notifications');
  }
  
  // Acceso al mapa completo
  var allConfig = response.map;
  allConfig.forEach((key, value) {
    print('$key: $value');
  });
}
```

### 2. Información Adicional de Respuestas

```dart
var response = await Api.get<Map>('/usuarios/1');

// Código de estado HTTP
print('Status Code: ${response.statusCode}');

// Headers de respuesta
print('Content-Type: ${response.responseHeaders?['content-type']}');
print('X-Rate-Limit: ${response.responseHeaders?['x-rate-limit-remaining']}');

// Verificar si está vacío
if (response.isEmpty) {
  print('Respuesta vacía');
}

// Acceso seguro a datos
var data = response.dataOrNull;
if (data != null) {
  print('Datos disponibles');
}

// Datos con valor por defecto
var userData = response.dataOrDefault({'name': 'Usuario Desconocido'});
print('Nombre: ${userData['name']}');
```

### 3. Nested Data Paths

Cuando tu API retorna datos anidados:

```dart
// API retorna:
// {
//   "status": "success",
//   "metadata": { "timestamp": "..." },
//   "payload": {
//     "user": {
//       "id": 1,
//       "name": "Juan"
//     }
//   }
// }

var response = await Api.get<Map>(
  '/usuarios/1',
  dataPath: 'payload/user',
  errorPath: 'error/message',
);

// Accede directamente a payload.user
print('ID: ${response.data['id']}');
print('Nombre: ${response.data['name']}');
```

### 4. Interceptores

#### Interceptor de Request (Autenticación)

```dart
Api.addRequestInterceptor((request) async {
  // Agregar token de autenticación
  final token = await getTokenFromStorage();
  if (token != null) {
    request.headers['Authorization'] = 'Bearer $token';
  }
  
  // Agregar timestamp
  request.headers['X-Request-Time'] = DateTime.now().toIso8601String();
  
  // Logging
  if (Api.debugMode) {
    print('🔹 Request: ${request.method} ${request.url}');
  }
  
  return request;
});
```

#### Interceptor de Response (Logging y Transformación)

```dart
Api.addResponseInterceptor((response) async {
  // Logging de respuesta
  print('📥 Response ${response.statusCode}');
  
  // Renovar token si es necesario
  if (response.statusCode == 401) {
    await refreshAuthToken();
  }
  
  // Transformar respuesta
  if (response.headers['content-type']?.contains('text/html') == true) {
    // Convertir HTML a JSON si es necesario
  }
  
  return response;
});
```

#### Gestionar Interceptores

```dart
// Limpiar todos los interceptores
Api.clearInterceptors();

// Agregar múltiples interceptores (se ejecutan en orden)
Api.addRequestInterceptor(authInterceptor);
Api.addRequestInterceptor(loggingInterceptor);
Api.addRequestInterceptor(compressionInterceptor);
```

### 5. Reintentos Automáticos

```dart
// Configuración global de reintentos
Api.setRetryConfig(
  retries: 3,
  delay: Duration(seconds: 2),
);

// Reintentos para una petición específica
var response = await Api.get<Map>(
  '/api/datos-importantes',
  retries: 5,
  timeout: Duration(seconds: 10),
);

// Desactivar reintentos para una petición
var response = await Api.get<Map>(
  '/api/no-retry',
  retries: 0,
);
```

### 6. Manejo de Timeouts

```dart
// Timeout global
Api.setDefaultTimeout(Duration(seconds: 30));
Api.connectionTimeout = Duration(seconds: 10);

// Timeout específico por request
var response = await Api.get<Map>(
  '/api/operacion-lenta',
  timeout: Duration(minutes: 2),
);

// Timeout corto para endpoints rápidos
var response = await Api.get<Map>(
  '/api/health-check',
  timeout: Duration(seconds: 3),
);
```

---

## Widget Builders

### ApiBuilder<T>

Widget que construye UI basado en el resultado de una petición API:

```dart
class UserProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Perfil de Usuario')),
      body: ApiBuilder<Map>(
        url: '/usuarios/1',
        timeout: Duration(seconds: 10),
        retries: 2,
        
        // Widget de carga personalizado
        loading: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando perfil...'),
            ],
          ),
        ),
        
        // Builder para errores con opción de reintentar
        errorBuilder: (error, retry) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 60, color: Colors.red),
                SizedBox(height: 16),
                Text('Error al cargar el perfil'),
                Text(error, style: TextStyle(color: Colors.grey)),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: Icon(Icons.refresh),
                  label: Text('Reintentar'),
                  onPressed: retry,
                ),
              ],
            ),
          );
        },
        
        // Builder principal con los datos
        builder: (response) {
          if (!response.isSuccess) {
            return Center(child: Text('Error: ${response.error}'));
          }
          
          if (!response.hasData) {
            return Center(child: Text('No hay datos'));
          }
          
          final user = response.data;
          
          return Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nombre: ${user['name']}',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Email: ${user['email']}'),
                Text('Teléfono: ${user['phone']}'),
                Text('Ciudad: ${user['address']?['city'] ?? 'N/A'}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

### ApiListBuilder<T>

Widget especializado para listas:

```dart
class ProductsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Productos')),
      body: ApiListBuilder<Map>(
        url: '/productos',
        args: {
          'category': 'electronics',
          'limit': '50',
        },
        timeout: Duration(seconds: 15),
        
        errorBuilder: (error, retry) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: $error'),
                ElevatedButton(
                  onPressed: retry,
                  child: Text('Reintentar'),
                ),
              ],
            ),
          );
        },
        
        builder: (response) {
          if (!response.isSuccess) {
            return Center(child: Text('Error: ${response.error}'));
          }
          
          if (response.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No hay productos disponibles'),
                ],
              ),
            );
          }
          
          return ListView.builder(
            itemCount: response.count,
            itemBuilder: (context, index) {
              final product = response.itemAt(index);
              if (product == null) return SizedBox.shrink();
              
              return ListTile(
                leading: Image.network(
                  product['image'] ?? '',
                  width: 50,
                  height: 50,
                  errorBuilder: (_, __, ___) => Icon(Icons.image),
                ),
                title: Text(product['name'] ?? 'Sin nombre'),
                subtitle: Text('\$${product['price']}'),
                trailing: Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navegar a detalle
                },
              );
            },
          );
        },
      ),
    );
  }
}
```

### ApiMapBuilder<K, V>

Widget para datos tipo mapa/diccionario:

```dart
class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: ApiMapBuilder<String, dynamic>(
        url: '/config/app',
        builder: (response) {
          if (!response.isSuccess) {
            return Center(child: Text('Error: ${response.error}'));
          }
          
          return ListView(
            children: [
              SwitchListTile(
                title: Text('Notificaciones'),
                value: response.getValueOrDefault('notifications', true),
                onChanged: (value) {
                  // Actualizar configuración
                },
              ),
              ListTile(
                title: Text('Tema'),
                subtitle: Text(response.getValueOrDefault('theme', 'light')),
                trailing: Icon(Icons.arrow_forward_ios),
              ),
              ListTile(
                title: Text('Idioma'),
                subtitle: Text(response.getValueOrDefault('language', 'es')),
                trailing: Icon(Icons.arrow_forward_ios),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

---

## Manejo de Errores

### Error Handler Global

```dart
void setupErrorHandling() {
  Api.onErrorEnhanced = (url, error, statusCode) {
    // Manejo por código de estado
    switch (statusCode) {
      case 400:
        showSnackbar('Solicitud inválida');
        break;
      case 401:
        handleUnauthorized();
        break;
      case 403:
        showSnackbar('No tienes permisos para esta acción');
        break;
      case 404:
        showSnackbar('Recurso no encontrado');
        break;
      case 429:
        showSnackbar('Demasiadas solicitudes. Intenta más tarde.');
        break;
      case 500:
      case 502:
      case 503:
        showSnackbar('Error del servidor. Intenta más tarde.');
        logToSentry(error, url, statusCode);
        break;
      default:
        if (statusCode == null) {
          showSnackbar('Error de conexión. Verifica tu internet.');
        } else {
          showSnackbar('Error inesperado: $statusCode');
        }
    }
  };
}

void handleUnauthorized() async {
  // Limpiar sesión
  await clearAuthToken();
  
  // Navegar al login
  navigatorKey.currentState?.pushReplacementNamed('/login');
}

void logToSentry(String error, String url, int? statusCode) {
  // Enviar a servicio de tracking
  // Sentry.captureException(Exception(error), ...)
}
```

### Manejo de Errores Específicos

```dart
Future<void> loadUserData() async {
  try {
    var response = await Api.get<Map>(
      '/usuarios/1',
      timeout: Duration(seconds: 10),
      retries: 2,
    );
    
    if (response.isSuccess) {
      // Procesar datos exitosos
      final user = response.data;
      print('Usuario: ${user['name']}');
    } else {
      // Manejo de errores del servidor
      print('Error del servidor: ${response.error}');
      
      // Verificar código de estado si está disponible
      if (response.statusCode == 404) {
        print('Usuario no encontrado');
      }
    }
  } on TimeoutException {
    print('La solicitud tardó demasiado');
  } catch (e) {
    print('Error inesperado: $e');
  }
}
```

---

## Referencia de API

### Métodos Principales

#### `Api.get<T>()`

Realiza una petición GET.

```dart
Future<ApiResponse<T>> get<T>(
  String endpoint, {
  Map<String, String>? args,
  String method = 'get',
  String? dataPath,
  String? errorPath,
  Map<String, String>? headers,
  Duration? timeout,
  int? retries,
})
```

**Parámetros:**
- `endpoint`: URL relativa o absoluta
- `args`: Query parameters
- `method`: Método HTTP (default: 'get')
- `dataPath`: Ruta a los datos en la respuesta JSON
- `errorPath`: Ruta al mensaje de error en la respuesta JSON
- `headers`: Headers específicos para esta petición
- `timeout`: Timeout específico
- `retries`: Número de reintentos

#### `Api.set<T>()`

Realiza una petición POST.

```dart
Future<ApiResponse<T>> set<T>(
  String endpoint, {
  Map<String, String>? args,
  List<http.MultipartFile>? files,
  String method = 'post',
  Map<String, String>? headers,
  Duration? timeout,
  int? retries,
})
```

#### `Api.put<T>()`

Realiza una petición PUT.

```dart
Future<ApiResponse<T>> put<T>(
  String endpoint, {
  Map<String, String>? args,
  List<http.MultipartFile>? files,
  String method = 'put',
  Map<String, String>? headers,
  Duration? timeout,
  int? retries,
})
```

#### `Api.getList<T>()`

Realiza una petición GET que retorna una lista.

```dart
Future<ApiResponseList<T>> getList<T>(
  String endpoint, {
  Map<String, String>? args,
  String method = 'get',
  String? dataPath,
  String? errorPath,
  Map<String, String>? headers,
  Duration? timeout,
  int? retries,
})
```

#### `Api.getMap<K, V>()`

Realiza una petición GET que retorna un mapa.

```dart
Future<ApiResponseMap<K, V>> getMap<K, V>(
  String endpoint, {
  Map<String, String>? args,
  String method = 'get',
  String? dataPath,
  String? errorPath,
  Map<String, String>? headers,
  Duration? timeout,
  int? retries,
})
```

### Métodos de Configuración

#### `Api.setDefaultTimeout()`

```dart
static void setDefaultTimeout(Duration timeout)
```

Configura el timeout global para todas las peticiones.

#### `Api.setRetryConfig()`

```dart
static void setRetryConfig({int? retries, Duration? delay})
```

Configura el comportamiento de reintentos.

#### `Api.addRequestInterceptor()`

```dart
static void addRequestInterceptor(RequestInterceptor interceptor)
```

Agrega un interceptor de peticiones.

#### `Api.addResponseInterceptor()`

```dart
static void addResponseInterceptor(ResponseInterceptor interceptor)
```

Agrega un interceptor de respuestas.

#### `Api.clearInterceptors()`

```dart
static void clearInterceptors()
```

Limpia todos los interceptores.

### Propiedades de ApiResponse<T>

```dart
bool isSuccess         // true si no hay error
String? error          // Mensaje de error
bool hasData           // true si hay datos
T data                 // Los datos (lanza si no hay)
int count              // Cantidad de elementos
int? statusCode        // Código HTTP de respuesta
Map<String, String>? responseHeaders  // Headers de respuesta
bool isEmpty           // true si no hay datos o está vacío
T? dataOrNull          // Datos o null
T dataOrDefault(T)     // Datos o valor por defecto
bool isMap             // true si es un Map
bool isList            // true si es una List
List<T> asList<T>()    // Convierte a List
Map<K, V> asMap<K, V>()  // Convierte a Map
```

### Propiedades de ApiResponseList<T>

```dart
bool isSuccess         // true si no hay error
String? error          // Mensaje de error
bool hasData           // true si hay datos
List<T> items          // Los items de la lista
int count              // Cantidad de items
int? statusCode        // Código HTTP de respuesta
bool isEmpty           // true si la lista está vacía
T? itemAt(int index)   // Acceso seguro por índice
List<T> where(bool Function(T))  // Filtrar items
List<U> map<U>(U Function(T))    // Mapear items
```

### Propiedades de ApiResponseMap<K, V>

```dart
bool isSuccess         // true si no hay error
String? error          // Mensaje de error
bool hasData           // true si hay datos
Map<K, V> map          // El mapa de datos
int count              // Cantidad de elementos
int? statusCode        // Código HTTP de respuesta
bool isEmpty           // true si el mapa está vacío
V? getValue(K key)     // Obtiene valor por clave
V getValueOrDefault(K key, V defaultValue)  // Valor con default
bool containsKey(K key)  // Verifica si existe la clave
```

---

## Mejores Prácticas

### 1. Organización del Código

```dart
// lib/api/api_config.dart
class ApiConfig {
  static void initialize() {
    Api.baseUri = Uri.parse(Config.apiUrl);
    Api.debugMode = kDebugMode;
    _setupInterceptors();
    _setupErrorHandling();
  }
}

// lib/api/api_service.dart
class ApiService {
  // Métodos específicos por feature
  static Future<User?> getUser(int id) async {
    var response = await Api.get<Map>('/usuarios/$id');
    return response.isSuccess ? User.fromJson(response.data) : null;
  }
  
  static Future<List<Product>> getProducts({String? category}) async {
    var response = await Api.getList<Map>(
      '/productos',
      args: category != null ? {'category': category} : null,
    );
    return response.isSuccess
        ? response.items.map((json) => Product.fromJson(json)).toList()
        : [];
  }
}
```

### 2. Manejo de Tokens

```dart
class AuthService {
  static Future<void> login(String email, String password) async {
    var response = await Api.set<Map>(
      '/auth/login',
      args: {'email': email, 'password': password},
    );
    
    if (response.isSuccess) {
      final token = response.data['token'];
      await _saveToken(token);
      
      // Configurar interceptor con el nuevo token
      Api.clearInterceptors();
      Api.addRequestInterceptor((request) async {
        request.headers['Authorization'] = 'Bearer $token';
        return request;
      });
    }
  }
}
```

### 3. Caché de Respuestas

```dart
class CacheService {
  static final Map<String, dynamic> _cache = {};
  static final Map<String, DateTime> _cacheTime = {};
  static const Duration cacheDuration = Duration(minutes: 5);
  
  static void setupCacheInterceptor() {
    Api.addResponseInterceptor((response) async {
      if (response.statusCode == 200) {
        final url = response.request?.url.toString();
        if (url != null && _shouldCache(url)) {
          _cache[url] = response.body;
          _cacheTime[url] = DateTime.now();
        }
      }
      return response;
    });
  }
  
  static bool _shouldCache(String url) {
    // Solo cachear GET requests
    return !url.contains('POST') && !url.contains('PUT');
  }
  
  static void clearCache() {
    _cache.clear();
    _cacheTime.clear();
  }
}
```

### 4. Testing

```dart
// test/api_test.dart
void main() {
  group('Api Tests', () {
    setUp(() {
      Api.baseUri = Uri.parse('https://api.test.com');
      Api.clearInterceptors();
      Api.maxRetries = 0;
    });
    
    test('GET request should return success', () async {
      var response = await Api.get<Map>('/test');
      expect(response.isSuccess, true);
    });
    
    test('POST request with data', () async {
      var response = await Api.set<Map>(
        '/users',
        args: {'name': 'Test User'},
      );
      expect(response.isSuccess, true);
      expect(response.data['name'], 'Test User');
    });
  });
}
```

### 5. Manejo de Estados

```dart
// Con Provider o similar
class UserProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  
  Future<void> loadUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    var response = await Api.get<Map>('/usuarios/$id');
    
    if (response.isSuccess) {
      _user = User.fromJson(response.data);
    } else {
      _error = response.error;
    }
    
    _isLoading = false;
    notifyListeners();
  }
}
```

---

## Ejemplos Completos

### Ejemplo 1: Sistema CRUD Completo

```dart
class ProductService {
  // Listar productos
  static Future<List<Product>> list({String? search}) async {
    var response = await Api.getList<Map>(
      '/productos',
      args: search != null ? {'search': search} : null,
      timeout: Duration(seconds: 15),
    );
    
    return response.isSuccess
        ? response.items.map((json) => Product.fromJson(json)).toList()
        : [];
  }
  
  // Obtener un producto
  static Future<Product?> get(int id) async {
    var response = await Api.get<Map>('/productos/$id');
    return response.isSuccess ? Product.fromJson(response.data) : null;
  }
  
  // Crear producto
  static Future<Product?> create(Product product) async {
    var response = await Api.set<Map>(
      '/productos',
      args: product.toJson(),
      timeout: Duration(seconds: 20),
    );
    return response.isSuccess ? Product.fromJson(response.data) : null;
  }
  
  // Actualizar producto
  static Future<Product?> update(int id, Product product) async {
    var response = await Api.put<Map>(
      '/productos/$id',
      args: product.toJson(),
    );
    return response.isSuccess ? Product.fromJson(response.data) : null;
  }
  
  // Eliminar producto
  static Future<bool> delete(int id) async {
    var response = await Api.get<Map>(
      '/productos/$id',
      method: 'delete',
    );
    return response.isSuccess;
  }
}
```

### Ejemplo 2: Paginación

```dart
class PaginatedProductsPage extends StatefulWidget {
  @override
  _PaginatedProductsPageState createState() => _PaginatedProductsPageState();
}

class _PaginatedProductsPageState extends State<PaginatedProductsPage> {
  final List<Map> _products = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }
  
  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    
    setState(() => _isLoading = true);
    
    var response = await Api.getList<Map>(
      '/productos',
      args: {
        'page': _currentPage.toString(),
        'limit': '20',
      },
      timeout: Duration(seconds: 15),
      retries: 2,
    );
    
    setState(() {
      _isLoading = false;
      if (response.isSuccess) {
        _products.addAll(response.items);
        _currentPage++;
        _hasMore = response.count >= 20;
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Productos')),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: _products.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _products.length) {
            return Center(child: CircularProgressIndicator());
          }
          
          final product = _products[index];
          return ListTile(
            title: Text(product['name']),
            subtitle: Text('\$${product['price']}'),
          );
        },
      ),
    );
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
```

---

## Solución de Problemas

### Problema: Timeout constante

```dart
// Aumentar timeouts globales
Api.setDefaultTimeout(Duration(seconds: 60));
Api.connectionTimeout = Duration(seconds: 30);

// O específico por request
var response = await Api.get<Map>(
  '/slow-endpoint',
  timeout: Duration(minutes: 2),
);
```

### Problema: Errores 401 frecuentes

```dart
// Implementar refresh token
Api.addResponseInterceptor((response) async {
  if (response.statusCode == 401) {
    // Intentar refrescar token
    final newToken = await refreshToken();
    if (newToken != null) {
      // Reintentar la petición original con el nuevo token
      final request = response.request;
      if (request != null) {
        request.headers['Authorization'] = 'Bearer $newToken';
        // Reintentar...
      }
    } else {
      // Ir al login
      navigateToLogin();
    }
  }
  return response;
});
```

### Problema: Respuestas lentas

```dart
// Implementar caché
// Usar interceptores para cachear respuestas
// Reducir cantidad de datos solicitados
// Implementar paginación
```

---

## Recursos Adicionales

- **GitHub**: https://github.com/luxomansilla/flutter_api
- **Issues**: https://github.com/luxomansilla/flutter_api/issues
- **Changelog**: [CHANGELOG.md](CHANGELOG.md)
- **Guía de Migración**: [MIGRATION.md](MIGRATION.md)
