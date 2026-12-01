# Tests de Flutter API

Este directorio contiene los tests unitarios y de widgets para el paquete flutter_api.

## Ejecutar Tests

Para ejecutar todos los tests:

```bash
flutter test
```

Para ejecutar un archivo específico:

```bash
flutter test test/api_test.dart
flutter test test/widget_test.dart
```

Para ejecutar con cobertura:

```bash
flutter test --coverage
```

## Estructura de Tests

### `api_test.dart`
Tests unitarios para la funcionalidad core de la API:

- **Api Basic Configuration Tests** (7 tests)
  - Configuración de baseUri
  - Headers globales
  - Parámetros globales
  - Configuración de timeout
  - Configuración de retry
  - Modo debug

- **Api GET Request Tests** (3 tests)
  - Respuestas exitosas
  - Manejo de errores
  - Extracción de datos con paths anidados

- **ApiResponse Tests** (14 tests)
  - Respuestas exitosas y con error
  - Detección de tipos (Map/List)
  - Conteo de elementos
  - Verificación isEmpty
  - Acceso seguro a datos (dataOrNull, dataOrDefault)
  - Conversión asList y asMap
  - toString para debugging
  - Status codes y headers

- **ApiResponseList Tests** (8 tests)
  - Respuestas exitosas y con error
  - Listas vacías
  - Acceso seguro con itemAt
  - Filtrado con where
  - Transformación con map
  - Debugging
  - Paths de datos anidados

- **ApiResponseMap Tests** (7 tests)
  - Respuestas exitosas y con error
  - getValue y getValueOrDefault
  - containsKey
  - Mapas vacíos
  - Debugging

- **Api Interceptor Tests** (4 tests)
  - Agregar request interceptors
  - Agregar response interceptors
  - Limpiar interceptors
  - Múltiples interceptors

- **Api Error Handling Tests** (2 tests)
  - Callback onError
  - Callback onErrorEnhanced con status code

- **Backward Compatibility Tests** (6 tests)
  - Verificación de que todo el código existente funciona
  - Headers y parámetros globales
  - Error handling original

**Total: 49 tests**

### `widget_test.dart`
Tests de widgets para los builders de UI:

- **ApiBuilder Widget Tests** (3 tests)
  - Estado de carga
  - Error builder personalizado
  - Visualización de datos

- **ApiListBuilder Widget Tests** (2 tests)
  - Estado de carga
  - Manejo de listas vacías

- **ApiMapBuilder Widget Tests** (2 tests)
  - Estado de carga
  - Manejo de errores

- **Widget Builder Configuration Tests** (4 tests)
  - Timeout personalizado
  - Configuración de retry
  - Headers personalizados
  - Sin indicador de carga

- **Builder State Management Tests** (1 test)
  - Mantenimiento de estado en rebuild

- **Error Display Tests** (2 tests)
  - Visualización de errores en ApiBuilder
  - Visualización de errores en ApiListBuilder

**Total: 14 tests**

## Resumen Total

- **63 tests en total**
- **Todos los tests pasan ✅**

## Cobertura de Código

Los tests cubren:

1. ✅ Configuración básica de la API
2. ✅ Todas las clases de respuesta (ApiResponse, ApiResponseList, ApiResponseMap)
3. ✅ Interceptores de request y response
4. ✅ Manejo de errores
5. ✅ Widgets builders (ApiBuilder, ApiListBuilder, ApiMapBuilder)
6. ✅ Compatibilidad hacia atrás
7. ✅ Nuevas características (timeout, retry, etc.)

## Tests de Integración

Los tests de widgets incluyen tests de integración que verifican:
- Renderizado correcto de los widgets
- Estados de carga, error y éxito
- Interacción con retry buttons
- Configuración personalizada

**Nota**: Algunos tests de widgets dependen de conectividad de red. En un entorno de producción, se recomienda usar mocks para evitar dependencias externas.

## Mejores Prácticas

1. **Aislamiento**: Cada test es independiente y limpia su estado con `setUp()`
2. **Claridad**: Los nombres de tests describen exactamente qué se está probando
3. **Organización**: Los tests están agrupados lógicamente con `group()`
4. **Cobertura**: Se prueban tanto casos exitosos como de error
5. **Retrocompatibilidad**: Se verifica que el código existente sigue funcionando

## Añadir Nuevos Tests

Al agregar nueva funcionalidad:

1. Crea un nuevo grupo de tests con `group('Nombre del Grupo', () {...})`
2. Usa `setUp()` para preparar el estado
3. Escribe tests descriptivos con `test('debe hacer X', () {...})`
4. Verifica tanto casos exitosos como de error
5. Ejecuta `flutter test` para asegurar que todo pasa

## Comandos Útiles

```bash
# Ejecutar tests con salida detallada
flutter test --verbose

# Ejecutar solo un test específico
flutter test --name "nombre del test"

# Ver cobertura de código
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Continuous Integration

Estos tests se pueden integrar fácilmente en CI/CD:

```yaml
# Ejemplo para GitHub Actions
- name: Run tests
  run: flutter test

# Ejemplo para GitLab CI
test:
  script:
    - flutter test --coverage
```
