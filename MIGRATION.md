# Guía de Migración a Flutter API v1.0.0

## 📋 Tabla de Contenidos

1. [Introducción](#introducción)
2. [Cambios Principales](#cambios-principales)
3. [Métodos Obsoletos](#métodos-obsoletos)
4. [Migración Paso a Paso](#migración-paso-a-paso)
5. [Ejemplos de Migración](#ejemplos-de-migración)
6. [Preguntas Frecuentes](#preguntas-frecuentes)

---

## Introducción

Flutter API v1.0.0 introduce mejoras significativas manteniendo **100% de compatibilidad hacia atrás**. Tu código existente seguirá funcionando sin cambios, pero te recomendamos migrar a los nuevos métodos para aprovechar todas las características mejoradas.

### ✅ Garantías de Compatibilidad

- ✅ Todo el código existente funciona sin modificaciones
- ✅ No hay breaking changes
- ✅ Los métodos antiguos seguirán funcionando (marcados como `@Deprecated` en futuras versiones)
- ✅ Puedes migrar gradualmente, endpoint por endpoint

---

## Cambios Principales

### 1. Nuevas Características Disponibles

| Característica | Versión Antigua | Nueva Disponible |
|----------------|-----------------|------------------|
| Timeouts configurables | ❌ | ✅ Por request y global |
| Reintentos automáticos | ❌ | ✅ Configurables |
| Interceptores | ❌ | ✅ Request y Response |
| Información de respuesta | Limitada | ✅ Status, Headers, etc. |
| Manejo de errores | Básico | ✅ Con códigos HTTP |
| Logging avanzado | Básico | ✅ Debug y Verbose |
| Widget builders | Básicos | ✅ Con retry y errors |
| Tipos de respuesta | Generic | ✅ List y Map especializados |

### 2. Métodos que Permanecen Iguales

Estos métodos funcionan exactamente igual, pero ahora aceptan **parámetros opcionales adicionales**:

```dart
// ANTES (sigue funcionando)
Api.get<Map>('/usuarios');
Api.set<Map>('/usuarios', args: {...});
Api.put<Map>('/usuarios/1', args: {...});

// AHORA (con opciones adicionales)
Api.get<Map>('/usuarios', timeout: Duration(seconds: 15), retries: 2);
Api.set<Map>('/usuarios', args: {...}, timeout: Duration(seconds: 20));
Api.put<Map>('/usuarios/1', args: {...}, headers: {...});
```

---

## Métodos Obsoletos

### ⚠️ Métodos que se Marcarán como `@Deprecated` en v1.1.0

> **Nota**: Estos métodos seguirán funcionando, pero recibirás advertencias en el IDE para migrar a las nuevas alternativas.

#### 1. Manejo de Errores Antiguo

```dart
// ⚠️ OBSOLETO (v0.x)
Api.onError = (url, error) {
  print('Error en $url: $error');
};

// ✅ RECOMENDADO (v1.0.0+)
Api.onErrorEnhanced = (url, error, statusCode) {
  print('Error en $url: $error (código: $statusCode)');
  // Ahora tienes acceso al código HTTP
};
```

**Por qué migrar:**
- ✅ Acceso al código de estado HTTP
- ✅ Mejor manejo de diferentes tipos de errores
- ✅ Permite lógica condicional por código

#### 2. Configuración de Logging

```dart
// ⚠️ MÉTODO ANTIGUO (sigue funcionando)
Api.printRequests = true;
Api.printResponses = true;

// ✅ MÉTODO NUEVO (más control)
Api.debugMode = true;           // Logging general
Api.verboseLogging = true;      // Logging detallado
Api.printRequests = true;       // Específico para requests
Api.printResponses = true;      // Específico para responses
```

**Por qué migrar:**
- ✅ Más niveles de control
- ✅ Debug mode para desarrollo
- ✅ Verbose logging para debugging profundo

#### 3. Acceso Simple a Datos

```dart
// ⚠️ FORMA ANTIGUA (puede lanzar excepciones)
var userData = response.data;  // Lanza si no hay datos

// ✅ FORMA NUEVA (acceso seguro)
var userData = response.dataOrNull;  // Retorna null si no hay
var userData = response.dataOrDefault({});  // Con valor por defecto
```

**Por qué migrar:**
- ✅ Código más seguro y robusto
- ✅ Evita excepciones inesperadas
- ✅ Valores por defecto flexibles

---

## Migración Paso a Paso

### Paso 1: Actualizar la Versión

```yaml
# pubspec.yaml
dependencies:
  flutter_api: ^1.0.0  # Actualizar a la versión 1.0.0
```

```bash
flutter pub get
```

### Paso 2: Actualizar la Configuración Inicial

#### Antes (v0.x)

```dart
void main() {
  Api.baseUri = Uri.parse('https://api.ejemplo.com');
  Api.headers['Authorization'] = 'Bearer token';
  
  Api.onError = (url, error) {
    print('Error: $error');
  };
  
  runApp(MyApp());
}
```

#### Después (v1.0.0)

```dart
void main() {
  // Configuración básica (igual que antes)
  Api.baseUri = Uri.parse('https://api.ejemplo.com');
  Api.headers['Authorization'] = 'Bearer token';
  
  // Configuración mejorada (NUEVO)
  Api.setDefaultTimeout(Duration(seconds: 30));
  Api.setRetryConfig(retries: 2, delay: Duration(seconds: 1));
  Api.debugMode = true;
  
  // Error handler mejorado (RECOMENDADO)
  Api.onErrorEnhanced = (url, error, statusCode) {
    print('Error en $url: $error (código: $statusCode)');
    
    // Manejo específico por código
    if (statusCode == 401) {
      // Redirigir al login
    }
  };
  
  // Configurar interceptores (NUEVO)
  Api.addRequestInterceptor((request) async {
    // Agregar headers dinámicos
    return request;
  });
  
  runApp(MyApp());
}
```

### Paso 3: Migrar Peticiones Básicas

#### Antes (v0.x)

```dart
Future<void> loadUser() async {
  var response = await Api.get<Map>('/usuarios/1');
  
  if (response.isSuccess) {
    print('Usuario: ${response.data['name']}');
  } else {
    print('Error: ${response.error}');
  }
}
```

#### Después (v1.0.0) - Opción 1: Básica (sin cambios)

```dart
Future<void> loadUser() async {
  // Funciona exactamente igual que antes
  var response = await Api.get<Map>('/usuarios/1');
  
  if (response.isSuccess) {
    print('Usuario: ${response.data['name']}');
  } else {
    print('Error: ${response.error}');
  }
}
```

#### Después (v1.0.0) - Opción 2: Mejorada

```dart
Future<void> loadUser() async {
  var response = await Api.get<Map>(
    '/usuarios/1',
    timeout: Duration(seconds: 10),  // NUEVO
    retries: 2,                      // NUEVO
  );
  
  if (response.isSuccess) {
    // Acceso seguro a datos (NUEVO)
    var name = response.data['name'];
    
    // Información adicional (NUEVO)
    print('Status: ${response.statusCode}');
    print('Headers: ${response.responseHeaders}');
  } else {
    print('Error: ${response.error}');
  }
}
```

### Paso 4: Migrar Listas

#### Antes (v0.x)

```dart
Future<void> loadUsers() async {
  var response = await Api.get<List>('/usuarios');
  
  if (response.isSuccess) {
    for (var user in response.data) {
      print(user['name']);
    }
  }
}
```

#### Después (v1.0.0) - Mejorado con ApiResponseList

```dart
Future<void> loadUsers() async {
  // Usar tipo especializado para listas
  var response = await Api.getList<Map>('/usuarios');
  
  if (response.isSuccess) {
    print('Total: ${response.count}');
    print('Vacío: ${response.isEmpty}');
    
    // Métodos mejorados
    for (var user in response.items) {
      print(user['name']);
    }
    
    // Acceso seguro por índice (NUEVO)
    var firstUser = response.itemAt(0);
    
    // Métodos funcionales (NUEVO)
    var activeUsers = response.where((u) => u['active'] == true);
    var names = response.map((u) => u['name']);
  }
}
```

### Paso 5: Migrar Widgets

#### Antes (v0.x) - Widget Manual

```dart
class UserPage extends StatefulWidget {
  @override
  _UserPageState createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  bool _isLoading = true;
  Map? _userData;
  String? _error;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    var response = await Api.get<Map>('/usuarios/1');
    
    setState(() {
      _isLoading = false;
      if (response.isSuccess) {
        _userData = response.data;
      } else {
        _error = response.error;
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }
    
    return Text('Usuario: ${_userData?['name']}');
  }
}
```

#### Después (v1.0.0) - Con ApiBuilder

```dart
class UserPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ApiBuilder<Map>(
      url: '/usuarios/1',
      timeout: Duration(seconds: 10),
      retries: 2,
      
      // Widget de carga personalizado
      loading: Center(child: CircularProgressIndicator()),
      
      // Manejo de errores con retry (NUEVO)
      errorBuilder: (error, retry) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              ElevatedButton(
                onPressed: retry,  // Reintenta la petición
                child: Text('Reintentar'),
              ),
            ],
          ),
        );
      },
      
      // Builder principal
      builder: (response) {
        if (!response.isSuccess) {
          return Text('Error: ${response.error}');
        }
        
        return Text('Usuario: ${response.data['name']}');
      },
    );
  }
}
```

**Ventajas de ApiBuilder:**
- ✅ Menos código boilerplate
- ✅ Manejo automático de estados
- ✅ Retry incorporado
- ✅ Error handling mejorado

---

## Ejemplos de Migración

### Ejemplo 1: Sistema de Autenticación

#### Antes (v0.x)

```dart
class AuthService {
  static Future<bool> login(String email, String password) async {
    var response = await Api.set<Map>(
      '/auth/login',
      args: {'email': email, 'password': password},
    );
    
    if (response.isSuccess) {
      final token = response.data['token'];
      await _saveToken(token);
      
      // Configurar header global
      Api.headers['Authorization'] = 'Bearer $token';
      return true;
    }
    return false;
  }
  
  static Future<void> _saveToken(String token) async {
    // Guardar en storage
  }
}
```

#### Después (v1.0.0) - Con Interceptores

```dart
class AuthService {
  static Future<bool> login(String email, String password) async {
    var response = await Api.set<Map>(
      '/auth/login',
      args: {'email': email, 'password': password},
      timeout: Duration(seconds: 15),  // NUEVO
      retries: 1,                      // NUEVO
    );
    
    if (response.isSuccess) {
      final token = response.data['token'];
      await _saveToken(token);
      
      // Usar interceptor en lugar de header global (MEJOR)
      _setupAuthInterceptor(token);
      return true;
    }
    return false;
  }
  
  static void _setupAuthInterceptor(String token) {
    Api.clearInterceptors();  // Limpiar interceptores anteriores
    
    // Agregar interceptor de autenticación (NUEVO)
    Api.addRequestInterceptor((request) async {
      request.headers['Authorization'] = 'Bearer $token';
      return request;
    });
    
    // Agregar interceptor para refrescar token (NUEVO)
    Api.addResponseInterceptor((response) async {
      if (response.statusCode == 401) {
        await refreshToken();
      }
      return response;
    });
  }
  
  static Future<void> _saveToken(String token) async {
    // Guardar en storage
  }
  
  static Future<void> refreshToken() async {
    // Lógica de refresh
  }
}
```

### Ejemplo 2: Lista con Paginación

#### Antes (v0.x)

```dart
class ProductsPage extends StatefulWidget {
  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<Map> _products = [];
  bool _isLoading = false;
  int _page = 1;
  
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  
  Future<void> _loadProducts() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    
    var response = await Api.get<List>(
      '/productos',
      args: {'page': _page.toString()},
    );
    
    setState(() {
      _isLoading = false;
      if (response.isSuccess) {
        _products.addAll(List<Map>.from(response.data));
        _page++;
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        return ListTile(title: Text(_products[index]['name']));
      },
    );
  }
}
```

#### Después (v1.0.0) - Con ApiResponseList y Mejoras

```dart
class ProductsPage extends StatefulWidget {
  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<Map> _products = [];
  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;
  int _page = 1;
  
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  
  Future<void> _loadProducts() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    
    // Usar getList en lugar de get (MEJOR)
    var response = await Api.getList<Map>(
      '/productos',
      args: {'page': _page.toString()},
      timeout: Duration(seconds: 15),  // NUEVO
      retries: 2,                      // NUEVO
    );
    
    setState(() {
      _isLoading = false;
      if (response.isSuccess) {
        // Métodos mejorados de lista (NUEVO)
        _products.addAll(response.items);
        _page++;
        
        // Información adicional (NUEVO)
        print('Status: ${response.statusCode}');
        print('Total items: ${response.count}');
      } else {
        _hasError = true;
        _errorMessage = response.error;
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $_errorMessage'),
            ElevatedButton(
              onPressed: () {
                _page = 1;
                _products.clear();
                _loadProducts();
              },
              child: Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: _products.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _products.length) {
          return Center(child: CircularProgressIndicator());
        }
        return ListTile(title: Text(_products[index]['name']));
      },
    );
  }
}
```

### Ejemplo 3: Upload de Archivos

#### Antes (v0.x)

```dart
Future<void> uploadImage(File file) async {
  var multipartFile = await http.MultipartFile.fromPath(
    'image',
    file.path,
  );
  
  var response = await Api.set<Map>(
    '/upload',
    files: [multipartFile],
  );
  
  if (response.isSuccess) {
    print('URL: ${response.data['url']}');
  }
}
```

#### Después (v1.0.0) - Con Mejoras

```dart
Future<void> uploadImage(File file) async {
  var multipartFile = await http.MultipartFile.fromPath(
    'image',
    file.path,
    filename: 'avatar.jpg',
  );
  
  var response = await Api.set<Map>(
    '/upload',
    files: [multipartFile],
    timeout: Duration(seconds: 60),  // NUEVO: Timeout mayor para uploads
    retries: 1,                      // NUEVO: Reintentar si falla
    headers: {                       // NUEVO: Headers específicos
      'X-Upload-Type': 'avatar',
    },
  );
  
  if (response.isSuccess) {
    // Acceso seguro (NUEVO)
    var url = response.data['url'];
    var statusCode = response.statusCode;
    
    print('Imagen subida: $url (Status: $statusCode)');
  } else {
    print('Error: ${response.error}');
  }
}
```

---

## Plan de Migración Recomendado

### Fase 1: Preparación (Sin cambios en código)
1. ✅ Actualizar a `flutter_api: ^1.0.0`
2. ✅ Ejecutar tests para confirmar compatibilidad
3. ✅ Revisar esta guía de migración

### Fase 2: Configuración Global (1-2 horas)
1. ✅ Actualizar configuración inicial con nuevos parámetros
2. ✅ Migrar `Api.onError` a `Api.onErrorEnhanced`
3. ✅ Agregar timeouts y retry configuración
4. ✅ Configurar interceptores si es necesario
5. ✅ Habilitar debug mode en desarrollo

### Fase 3: Migración Gradual (Por módulo/feature)
1. ✅ Seleccionar un módulo para migrar
2. ✅ Agregar timeouts y retries a peticiones críticas
3. ✅ Cambiar `Api.get<List>` por `Api.getList<T>`
4. ✅ Usar acceso seguro (`dataOrNull`, `dataOrDefault`)
5. ✅ Probar el módulo migrado
6. ✅ Repetir con siguiente módulo

### Fase 4: Widgets (Opcional pero recomendado)
1. ✅ Identificar widgets con lógica de API manual
2. ✅ Migrar a `ApiBuilder`, `ApiListBuilder`, `ApiMapBuilder`
3. ✅ Aprovechar retry y error builders

### Fase 5: Optimización
1. ✅ Implementar caché con interceptores
2. ✅ Ajustar timeouts según endpoints
3. ✅ Configurar retry solo donde tenga sentido
4. ✅ Monitorear y ajustar configuración

---

## Checklist de Migración

### Configuración Inicial
- [ ] Actualizar versión en `pubspec.yaml`
- [ ] Migrar `Api.onError` a `Api.onErrorEnhanced`
- [ ] Configurar timeouts globales
- [ ] Configurar retry global
- [ ] Agregar interceptores de autenticación
- [ ] Habilitar debug mode en desarrollo

### Peticiones API
- [ ] Agregar timeouts a peticiones lentas
- [ ] Agregar retry a peticiones críticas
- [ ] Cambiar `get<List>` por `getList<T>`
- [ ] Cambiar `get<Map>` de configs por `getMap<K,V>`
- [ ] Usar acceso seguro `dataOrNull` en lugar de `data`
- [ ] Agregar headers específicos donde sea necesario

### Widgets
- [ ] Identificar StatefulWidgets con lógica de API
- [ ] Migrar a `ApiBuilder` cuando sea apropiado
- [ ] Agregar error builders con retry
- [ ] Usar `ApiListBuilder` para listas
- [ ] Usar `ApiMapBuilder` para configuraciones

### Testing
- [ ] Ejecutar todos los tests después de cada cambio
- [ ] Probar manejo de errores mejorado
- [ ] Verificar funcionamiento de interceptores
- [ ] Probar timeouts y retry en escenarios reales

---

## Preguntas Frecuentes

### ¿Tengo que cambiar todo mi código?

**No.** Tu código existente seguirá funcionando sin cambios. La migración es opcional pero recomendada para aprovechar las mejoras.

### ¿Cuándo se marcarán los métodos como @Deprecated?

Los métodos antiguos se marcarán como `@Deprecated` en la versión 1.1.0 (próxima release), pero seguirán funcionando por varias versiones más.

### ¿Qué pasa si no migro?

Tu app seguirá funcionando perfectamente. Sin embargo, te perderás:
- ✅ Mejor manejo de errores
- ✅ Timeouts configurables
- ✅ Reintentos automáticos
- ✅ Interceptores
- ✅ Widgets mejorados

### ¿Debo migrar todo de una vez?

**No.** Puedes migrar gradualmente, módulo por módulo o endpoint por endpoint.

### ¿Los interceptores afectan el rendimiento?

El impacto es mínimo. Los interceptores se ejecutan de forma asíncrona y eficiente.

### ¿Puedo usar métodos antiguos y nuevos juntos?

**Sí.** Puedes mezclar libremente métodos antiguos y nuevos en tu código.

### ¿Cómo pruebo que la migración funciona?

1. Ejecuta tus tests existentes
2. Prueba manualmente las funcionalidades críticas
3. Habilita `Api.debugMode` para ver logs detallados

### ¿Qué pasa si encuentro problemas?

1. Revisa esta guía
2. Revisa los [ejemplos en GitHub](https://github.com/luxomansilla/flutter_api/tree/master/example)
3. Abre un [issue en GitHub](https://github.com/luxomansilla/flutter_api/issues)

---

## Soporte y Recursos

- **Documentación completa**: [USAGE.md](USAGE.md)
- **GitHub**: https://github.com/luxomansilla/flutter_api
- **Issues**: https://github.com/luxomansilla/flutter_api/issues
- **Changelog**: [CHANGELOG.md](CHANGELOG.md)

---

## Conclusión

La migración a Flutter API v1.0.0 es gradual y segura. Puedes:

1. ✅ Seguir usando tu código actual sin cambios
2. ✅ Migrar gradualmente cuando tengas tiempo
3. ✅ Aprovechar las nuevas características según las necesites
4. ✅ Mejorar tu app sin riesgo de romper funcionalidad existente

**Recomendación**: Comienza migrando la configuración global y luego ve módulo por módulo según tus prioridades.
