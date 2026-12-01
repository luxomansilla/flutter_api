# Flutter API - REST API Connector

Una biblioteca moderna y robusta para conectar proyectos Flutter a cualquier endpoint REST API, con características avanzadas como reintentos automáticos, interceptores, configuración de timeouts y manejo comprehensivo de errores.

## 🚀 Características

### ✅ **Compatibilidad hacia atrás garantizada**
Todo el código existente sigue funcionando sin cambios.

### 🆕 **Nuevas características**
- **Timeouts configurables** por request o globalmente
- **Reintentos automáticos** con delay personalizable
- **Interceptores** para requests y responses
- **Logging mejorado** con diferentes niveles de detalle
- **Error handling avanzado** con códigos de estado HTTP
- **Null safety completo**
- **Widget builders mejorados** con capacidad de retry
- **Información adicional** en respuestas (headers, status codes)

## 📦 Instalación

```yaml
dependencies:
  flutter_api: ^1.0.0
```

## 🔧 Uso Básico (Compatible con versiones anteriores)

```dart
import 'package:flutter_api/api.dart';

// Configuración básica
Api.baseUri = Uri.parse('https://api.ejemplo.com');
Api.headers['Authorization'] = 'Bearer tu_token';

// Realizar peticiones
var response = await Api.get<Map>('/usuarios');
if (response.isSuccess) {
  print(response.data);
} else {
  print('Error: ${response.error}');
}
```

## 🚀 Características Avanzadas

### Configuración Global Mejorada

```dart
// Configurar timeouts
Api.setDefaultTimeout(Duration(seconds: 30));

// Configurar reintentos
Api.setRetryConfig(retries: 3, delay: Duration(seconds: 1));

// Habilitar debug mode
Api.debugMode = true;
Api.verboseLogging = true;

// Error handler mejorado con código de estado
Api.onErrorEnhanced = (url, error, statusCode) {
  print('Error en $url: $error (código: $statusCode)');
  // Enviar a analytics, logging service, etc.
};
```

### Peticiones con Configuración Específica

```dart
var response = await Api.get<Map>(
  '/datos',
  timeout: Duration(seconds: 15),
  retries: 2,
  headers: {'Custom-Header': 'value'},
);

// Información adicional disponible
print('Status Code: ${response.statusCode}');
print('Response Headers: ${response.responseHeaders}');
print('Is empty: ${response.isEmpty}');
```

### Interceptores

```dart
// Interceptor de request para autenticación
Api.addRequestInterceptor((request) async {
  final token = await getAuthToken();
  if (token != null) {
    request.headers['Authorization'] = 'Bearer $token';
  }
  return request;
});

// Interceptor de response para logging
Api.addResponseInterceptor((response) async {
  print('Response received: ${response.statusCode}');
  return response;
});
```

### Widget Builders Mejorados

```dart
ApiBuilder<List>(
  url: '/posts',
  timeout: Duration(seconds: 20),
  retries: 2,
  errorBuilder: (error, retry) => Column(
    children: [
      Text('Error: $error'),
      ElevatedButton(
        onPressed: retry,
        child: Text('Reintentar'),
      ),
    ],
  ),
  builder: (response) {
    if (!response.isSuccess) {
      return Text('Error: ${response.error}');
    }
    
    return ListView.builder(
      itemCount: response.count,
      itemBuilder: (context, index) {
        var item = response.asList()[index];
        return ListTile(
          title: Text(item['title']),
        );
      },
    );
  },
)
```

## 📊 Tipos de Respuesta

### ApiResponse&lt;T&gt;

```dart
var response = await Api.get<Map>('/usuario/1');

// Propiedades básicas (compatibles)
print(response.isSuccess);
print(response.error);
print(response.hasData);
print(response.data);
print(response.count);

// Nuevas propiedades
print(response.statusCode);
print(response.responseHeaders);
print(response.isEmpty);
print(response.dataOrNull); // Safe access
print(response.dataOrDefault({})); // With fallback
```

### ApiResponseList&lt;T&gt;

```dart
var response = await Api.getList<Map>('/usuarios');

// Métodos mejorados
print(response.count);
print(response.isEmpty);

// Acceso seguro
var usuario = response.itemAt(0);

// Métodos funcionales
var activos = response.where((user) => user['active'] == true);
var nombres = response.map((user) => user['name']);
```

### ApiResponseMap&lt;K, V&gt;

```dart
var response = await Api.getMap<String, dynamic>('/configuracion');

// Acceso seguro
var valor = response.getValue('config_key');
var valorConDefault = response.getValueOrDefault('key', 'default');
bool existe = response.containsKey('key');
```

## 🔄 Migración desde Versión Anterior

**¡No necesitas cambiar nada!** Tu código existente seguirá funcionando. Las mejoras son opcionales:

```dart
// Código anterior - SIGUE FUNCIONANDO
Api.baseUri = Uri.parse('https://api.ejemplo.com');
var response = await Api.get<Map>('/data');

// Opcionalmente, puedes agregar nuevas funcionalidades
Api.setDefaultTimeout(Duration(seconds: 30)); // NUEVO
Api.debugMode = true; // NUEVO

var enhancedResponse = await Api.get<Map>(
  '/data',
  timeout: Duration(seconds: 15), // NUEVO
  retries: 2, // NUEVO
);
```

## 📋 Métodos Disponibles

| Método | Descripción | Nuevos Parámetros |
|--------|-------------|-------------------|
| `Api.get<T>()` | GET request | `timeout`, `retries` |
| `Api.set<T>()` | POST request | `timeout`, `retries` |
| `Api.put<T>()` | PUT request | `timeout`, `retries` |
| `Api.getList<T>()` | GET para listas | `timeout`, `retries` |
| `Api.getMap<K,V>()` | GET para mapas | `timeout`, `retries` |

## 🛠️ Configuración Avanzada

```dart
class ApiService {
  static void initialize() {
    // Configuración básica
    Api.baseUri = Uri.parse('https://api.ejemplo.com');
    Api.debugMode = kDebugMode;
    
    // Configurar timeouts
    Api.setDefaultTimeout(Duration(seconds: 30));
    Api.setRetryConfig(retries: 2, delay: Duration(seconds: 1));
    
    // Error handling global
    Api.onErrorEnhanced = (url, error, statusCode) {
      // Log a servicio de analytics
      Analytics.logError(url, error, statusCode);
    };
    
    // Interceptor de autenticación
    Api.addRequestInterceptor(_addAuthHeader);
    
    // Interceptor de response para refresh token
    Api.addResponseInterceptor(_handleTokenRefresh);
  }
  
  static Future<Request> _addAuthHeader(Request request) async {
    final token = await AuthService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    return request;
  }
  
  static Future<Response> _handleTokenRefresh(Response response) async {
    if (response.statusCode == 401) {
      await AuthService.refreshToken();
    }
    return response;
  }
}
```

## 🐛 Debugging

```dart
// Habilitar logging detallado
Api.debugMode = true;
Api.verboseLogging = true;

// Los logs mostrarán:
// - Requests enviados (URL, método, headers, parámetros)
// - Responses recibidos (status code, headers, body)
// - Errores de conexión
// - Reintentos automáticos
```

## 💡 Ejemplos Prácticos

### Ejemplo 1: Sistema de Autenticación

```dart
class AuthApi {
  static Future<bool> login(String email, String password) async {
    var response = await Api.set<Map>(
      '/auth/login',
      args: {'email': email, 'password': password},
      timeout: Duration(seconds: 10),
    );
    
    if (response.isSuccess) {
      final token = response.data['token'];
      await saveToken(token);
      return true;
    }
    return false;
  }
  
  static Future<Map?> getProfile() async {
    var response = await Api.get<Map>(
      '/auth/profile',
      retries: 2,
      headers: {'Authorization': 'Bearer ${await getToken()}'},
    );
    
    return response.dataOrNull;
  }
}
```

### Ejemplo 2: Lista de Productos con Filtros

```dart
class ProductsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ApiListBuilder<Map>(
      url: '/products',
      args: {'category': 'electronics', 'limit': '20'},
      timeout: Duration(seconds: 15),
      retries: 3,
      errorBuilder: (error, retry) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text('Error al cargar productos'),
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
      builder: (response) {
        if (response.isEmpty) {
          return Center(child: Text('No hay productos'));
        }
        
        return ListView.builder(
          itemCount: response.count,
          itemBuilder: (context, index) {
            final product = response.itemAt(index);
            return ProductCard(
              name: product?['name'] ?? '',
              price: product?['price'] ?? 0,
              image: product?['image'],
            );
          },
        );
      },
    );
  }
}
```

### Ejemplo 3: Configuración de la App

```dart
class AppConfig {
  static Future<void> loadSettings() async {
    var response = await Api.getMap<String, dynamic>(
      '/app/settings',
      timeout: Duration(seconds: 5),
    );
    
    if (response.isSuccess) {
      final theme = response.getValueOrDefault('theme', 'light');
      final language = response.getValueOrDefault('language', 'es');
      final notifications = response.getValue('notifications') ?? true;
      
      if (response.containsKey('features')) {
        final features = response.getValue('features');
        print('Features disponibles: $features');
      }
      
      await applySettings(theme, language, notifications);
    }
  }
}
```

### Ejemplo 4: Upload de Archivos

```dart
import 'package:http/http.dart' as http;

Future<bool> uploadAvatar(File imageFile) async {
  var multipartFile = await http.MultipartFile.fromPath(
    'avatar',
    imageFile.path,
  );
  
  var response = await Api.set<Map>(
    '/user/avatar',
    files: [multipartFile],
    timeout: Duration(seconds: 30),
    retries: 1,
  );
  
  if (response.isSuccess) {
    print('Avatar subido. URL: ${response.data['url']}');
    return true;
  } else {
    print('Error: ${response.error}');
    return false;
  }
}
```

### Ejemplo 5: Sistema de Caché con Interceptores

```dart
class CacheInterceptor {
  static final Map<String, dynamic> _cache = {};
  
  static void setup() {
    Api.addResponseInterceptor((response) async {
      if (response.statusCode == 200) {
        final url = response.request?.url.toString();
        if (url != null) {
          _cache[url] = response.body;
        }
      }
      return response;
    });
    
    Api.addRequestInterceptor((request) async {
      final url = request.url.toString();
      if (_cache.containsKey(url)) {
        print('Usando caché para: $url');
      }
      return request;
    });
  }
}
```

### Ejemplo 6: Manejo Avanzado de Errores

```dart
class ApiErrorHandler {
  static void setup() {
    Api.onErrorEnhanced = (url, error, statusCode) {
      switch (statusCode) {
        case 400:
          showSnackbar('Solicitud inválida');
          break;
        case 401:
          navigateToLogin();
          break;
        case 403:
          showSnackbar('No tienes permisos');
          break;
        case 404:
          showSnackbar('Recurso no encontrado');
          break;
        case 500:
          showSnackbar('Error del servidor');
          logToSentry(error, url);
          break;
        default:
          if (statusCode == null) {
            showSnackbar('Error de conexión');
          } else {
            showSnackbar('Error: $statusCode');
          }
      }
    };
  }
  
  static void logToSentry(String error, String url) {
    // Integración con Sentry u otro servicio
  }
}
```

### Ejemplo 7: Paginación

```dart
class PaginatedListPage extends StatefulWidget {
  @override
  _PaginatedListPageState createState() => _PaginatedListPageState();
}

class _PaginatedListPageState extends State<PaginatedListPage> {
  List<Map> items = [];
  int currentPage = 1;
  bool isLoading = false;
  
  @override
  void initState() {
    super.initState();
    loadMore();
  }
  
  Future<void> loadMore() async {
    if (isLoading) return;
    
    setState(() => isLoading = true);
    
    var response = await Api.getList<Map>(
      '/items',
      args: {'page': currentPage.toString(), 'limit': '20'},
      timeout: Duration(seconds: 10),
      retries: 2,
    );
    
    setState(() {
      if (response.isSuccess) {
        items.addAll(response.items);
        currentPage++;
      }
      isLoading = false;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == items.length) {
          loadMore();
          return Center(child: CircularProgressIndicator());
        }
        return ListTile(title: Text(items[index]['name']));
      },
    );
  }
}
```

## 🤝 Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## 🔄 Changelog

### v1.0.0 - Primera Versión Estable (Retrocompatible)
- ✅ **Compatibilidad 100% hacia atrás**
- 🆕 Timeouts configurables
- 🆕 Reintentos automáticos
- 🆕 Interceptores de request/response
- 🆕 Error handling mejorado con códigos de estado
- 🆕 Logging avanzado
- 🆕 Widget builders con retry
- 🆕 Null safety completo
- 🆕 Información adicional en respuestas
- 🆕 Métodos utilitarios en respuestas