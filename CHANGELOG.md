# Changelog

Todos los cambios importantes de este proyecto estarán documentados en este archivo.

## [1.0.0] - 2025-11-07

### 🚀 Primera Versión Estable - Completamente Retrocompatible

Esta versión incluye mejoras significativas manteniendo 100% de compatibilidad hacia atrás. Todo el código existente seguirá funcionando sin modificaciones.

### ✅ Añadido

#### Configuración Avanzada
- **Timeouts configurables**: Ahora puedes configurar timeouts por request o globalmente
- **Reintentos automáticos**: Sistema de retry con delay personalizable
- **Debug mode mejorado**: Logging detallado con diferentes niveles
- **Error handling avanzado**: Callbacks de error con códigos de estado HTTP

#### Interceptores
- **Request interceptors**: Modifica requests antes de enviarlos
- **Response interceptors**: Procesa responses antes de devolverlos
- **Gestión de interceptores**: Agregar, remover y limpiar interceptores

#### API Mejorada
- Parámetros `timeout` y `retries` en todos los métodos de request
- Soporte completo para null safety
- Manejo de errores más robusto con códigos de estado
- Timeout específico para conexión vs request

#### Respuestas Enriquecidas
- `statusCode`: Código de estado HTTP de la respuesta
- `responseHeaders`: Headers de la respuesta
- `isEmpty`: Verificación si la respuesta está vacía
- `dataOrNull`: Acceso seguro a los datos
- `dataOrDefault()`: Obtener datos con valor por defecto
- Métodos utilitarios mejorados en listas y mapas

#### Widget Builders Mejorados
- **Error builders**: Widgets personalizados para manejar errores
- **Retry functionality**: Capacidad de reintentar requests fallidos
- **Configuración avanzada**: Timeouts y retries en widgets
- **Estados mejorados**: Mejor gestión de estados de carga y error

### 🔧 Mejorado

#### Performance
- Mejor gestión de conexiones HTTP con timeouts específicos
- Optimización de manejo de errores
- Logging más eficiente

#### Desarrollador UX
- Mensajes de error más descriptivos en español
- Logging mejorado con información detallada
- Mejor debugging con verbose logging
- Documentación exhaustiva con ejemplos

#### Robustez
- Manejo mejorado de timeouts y errores de conexión
- Validación de respuestas JSON más robusta
- Gestión de errores de red mejorada

### 🔄 Compatibilidad

#### 100% Retrocompatible
- Todos los métodos existentes funcionan igual
- No hay breaking changes
- Los parámetros nuevos son opcionales
- El comportamiento por defecto no ha cambiado

### 📋 Nuevas Configuraciones

```dart
// Timeouts
Api.requestTimeout = Duration(seconds: 30);
Api.connectionTimeout = Duration(seconds: 10);

// Retry
Api.maxRetries = 3;
Api.retryDelay = Duration(seconds: 1);

// Logging avanzado
Api.debugMode = true;
Api.verboseLogging = true;

// Error handler mejorado
Api.onErrorEnhanced = (url, error, statusCode) {
  // Tu lógica de manejo de errores
};
```

### 🛠️ Métodos Nuevos

```dart
// Configuración
Api.setDefaultTimeout(Duration timeout)
Api.setRetryConfig({int? retries, Duration? delay})
Api.addRequestInterceptor(RequestInterceptor interceptor)
Api.addResponseInterceptor(ResponseInterceptor interceptor)
Api.clearInterceptors()

// Respuestas mejoradas
response.statusCode
response.responseHeaders
response.isEmpty
response.dataOrNull
response.dataOrDefault(defaultValue)
```

## [0.0.3-dev.1] - Versión Anterior

* Null-Safety changes.
* changes in http requests methods.
* add globalQueryParams.

## [0.0.2+2]

* readme documentation.

## [0.0.2+1]

## [0.0.2+1]

* minor changes.

## [0.0.2]

* Null-Safety support.
* Web and Linux support.

## [0.0.1]

* initial release.

---

## Notas de Migración

### Para Usuarios Existentes
1. **No necesitas cambiar nada** - tu código seguirá funcionando
2. **Opcionalmente** puedes agregar las nuevas configuraciones para mejorar la experiencia
3. **Gradualmente** puedes migrar a usar las nuevas características

### Para Nuevos Usuarios
1. Usa la nueva documentación para aprovechar todas las características
2. Configura timeouts y retry según tus necesidades
3. Usa interceptores para funcionalidades comunes como autenticación
4. Aprovecha el nuevo error handling para mejor UX
