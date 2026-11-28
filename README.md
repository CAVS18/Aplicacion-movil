# Aplicacion-movil
por Velasco

TripWallet — Organizador Móvil de Gastos de Viaje 

Autor: Camilo Andrés Velasco Saldarriaga 
Stack Tecnológico: Flutter SDK (Dart) • Persistencia Local JSON • fastFOREX REST API 
Fecha de Documentación: Noviembre de 2026 

1. Identificación de la Aplicación, Autor y Problema que Resuelve 
2. Usuarios Objetivo y Alcance Funcional (Qué hace y Qué no hace) 
3. Diseño de Interfaz: Bocetos y Prototipos de Pantallas 
4. Flujo de Navegación y Transferencia de Datos entre Pantallas 
5. Modelo de Datos y Mecanismo de Persistencia en Archivo .JSON 
6. Integración con API Externa: fastFOREX API 
7. Dependencias del Proyecto (pubspec.yaml) y Propósito Técnico 
8. Instrucciones Completas y Probadas de Ejecución 
9. Fuentes, Documentación Oficial y Ayudas Utilizadas 
10. Limitaciones Actuales y Posibles Mejoras Futuras 

## 1. NOMBRE DE LA APLICACIÓN, AUTOR Y DESCRIPCIÓN DEL PROBLEMA 

Nombre de la aplicación: TripWallet (Gestor de Presupuesto y Gastos de Viaje Multi-Moneda). 

Autor del proyecto: Camilo Andrés Velasco Saldarriaga. 

Plataforma y tecnología: Aplicación móvil multiplataforma (Android / iOS) desarrollada en Flutter (Dart), con almacenamiento local en archivos JSON y consumo de tasas de cambio en tiempo real mediante fastFOREX API. 

### Descripción del problema que resuelve 

Durante los viajes internacionales o desplazamientos fuera del país de origen, los viajeros enfrentan tres dificultades recurrentes al gestionar sus finanzas personales: 

Fragmentación y cálculo mental constante: Pagar en divisas extranjeras (EUR, MXN, JPY, GBP, etc.) dificulta dimensionar cuánto dinero se está gastando realmente respecto al presupuesto definido en la moneda de origen (por ejemplo, USD o COP). 

Dependencia de conectividad permanente: Muchas aplicaciones financieras exigen crear cuentas en la nube o requieren conexión constante a internet para registrar un gasto, lo cual falla en aeropuertos, vuelos, zonas rurales o lugares sin roaming de datos. 

Pérdida de trazabilidad por categoría: Sin un registro estructurado al momento del pago (alimentación, transporte, alojamiento, ocio), los viajeros suelen exceder su presupuesto antes de finalizar el itinerario. 

TripWallet resuelve este problema permitiendo registrar gastos de forma inmediata directamente en el almacenamiento interno del teléfono (mediante archivos .json estructurados) y realizando la conversión automática a la moneda base del viaje a través de fastFOREX API, manteniendo un respaldo de la última tasa obtenida para operar incluso sin conexión.

## 2. USUARIOS OBJETIVO Y ALCANCE DEL SISTEMA 

### Perfil de los usuarios 

Turistas y viajeros internacionales: Personas que visitan uno o varios países y necesitan controlar su presupuesto diario en moneda local con equivalencia inmediata a su divisa habitual. 

Viajeros de negocios y estudiantes de intercambio: Usuarios que requieren llevar un historial ordenado y exportable de sus consumos por categoría durante estancias temporales en el exterior. 

Usuarios que priorizan la privacidad offline-first: Personas que prefieren que su información financiera resida localmente en su dispositivo sin registros obligatorios ni servidores de terceros. 

### Alcance funcional: Qué HACE y Qué NO HACE 
*  LO QUE HACE LA APLICACIÓN (IN-SCOPE) 
/Crear, editar y eliminar múltiples viajes con nombre, destino, fecha, moneda base y presupuesto límite. 
/Registrar, editar y eliminar gastos asociados a cada viaje con monto, divisa de pago, categoría y fecha. 
/Consultar tasas de cambio actualizadas en tiempo real mediante peticiones HTTP GET a fastFOREX API. 
/Persistir toda la estructura de viajes y gastos en un archivo local .json dentro del dispositivo. 
/Calcular automáticamente el total gastado, el saldo restante y el porcentaje de presupuesto consumido. 

* LO QUE NO HACE LA APLICACIÓN (OUT-OF-SCOPE)
/No sincroniza datos en la nube ni entre múltiples dispositivos (sin cuentas de usuario ni Firebase). 
/No se conecta directamente a cuentas bancarias, tarjetas de crédito ni pasarelas de pago reales. 
/No ejecuta transacciones de compra/venta de divisas ni actúa como billetera electrónica real. 
/No soporta división automática de cuentas grupales multiusuario en tiempo real (Splitwise). 
/No incluye escaneo OCR de facturas físicas mediante cámara ni geolocalización GPS automática. 

## 3. DISEÑO DE INTERFAZ: BOCETOS Y PROTOTIPOS DE PANTALLAS 

La interfaz sigue los lineamientos de Material Design 3 de Flutter, priorizando una jerarquía visual clara, contrastes altos para lectura en exteriores y formularios de captura rápida con menos de cuatro toques por gasto. A continuación se presentan los prototipos estructurales (wireframes) de las tres vistas principales:
![alt text](image.png)

Pantalla 1 — HomeScreen (Lista de Viajes): Muestra las tarjetas de cada viaje registrado con su presupuesto total, monto acumulado gastado y barra de progreso visual. Incluye un botón flotante (+ Nuevo Viaje). 

Pantalla 2 — TripDetailScreen (Detalle del Viaje): Presenta el resumen financiero consolidado en la moneda base del viaje, la tasa de cambio vigente consultada en fastFOREX y el listado cronológico de gastos filtrados por viaje. 

Pantalla 3 — ExpenseFormScreen (Formulario de Registro de Gasto): Permite ingresar concepto, monto, moneda del gasto (ej. EUR) y categoría, mostrando un recuadro de previsualización con el valor convertido a la moneda base (ej. USD) antes de guardar en el archivo JSON. 

## 4. FLUJO ENTRE PANTALLAS Y TRANSFERENCIA DE DATOS 

La navegación entre pantallas se gestiona mediante la pila nativa Navigator 2.0 / Navigator.push de Flutter, pasando instancias tipadas de los modelos de dominio (Trip y Expense) como argumentos de ruta y retornando objetos actualizados al desapilar (Navigator.pop) para refrescar el estado y escribir los cambios en el archivo JSON

![alt text](imagenes/readme/readme/dwaf.PNG)

## 5. MODELO DE DATOS Y MECANISMO DE PERSISTENCIA (.JSON) 

### Mecanismo elegido y justificación técnica 

Para la persistencia local de los datos generados por el usuario se eligió el almacenamiento en archivos planos con formato JSON (JavaScript Object Notation), ubicados en el directorio privado de documentos de la aplicación (ApplicationDocumentsDirectory) obtenido mediante el paquete path_provider y manipulados con la librería estándar dart:io y dart:convert. 

Legibilidad y portabilidad directa: Un archivo .json es auto-descriptivo, legible por humanos y fácilmente exportable o respaldable sin requerir motores externos ni herramientas de migración complejas. 

Alineación nativa con Flutter/Dart y la API REST: Tanto las respuestas de fastFOREX API como los modelos de Dart utilizan serialización JSON (toJson() / fromJson()), eliminando la sobrecarga de mapeo objeto-relacional (ORM) innecesaria para volúmenes de datos personales. 

Cero dependencias nativas pesadas: A diferencia de SQLite o bases de datos binarias, dart:io + dart:convert funciona de forma idéntica en Android, iOS, escritorio y pruebas unitarias sin conflictos de compilación nativa. 

### Estructura del archivo trips_data.json 

Ejemplo de estructura persistida en el dispositivo (/data/user/0/com.camilovelasco.tripwallet/app_flutter/trips_data.json):
{ 
  "version": "1.0", 
  "last_updated": "2026-11-27T20:30:00Z", 
  "cached_rates": { 
    "EUR_USD": 1.0825, 
    "MXN_USD": 0.0492 
  }, 
  "trips": [ 
    { 
      "id": "trip_1732740100", 
      "name": "Viaje a Europa 2026", 
      "destination": "Madrid, España", 
      "base_currency": "USD", 
      "budget": 2500.00, 
      "created_at": "2026-11-20T10:00:00Z", 
      "expenses": [ 
        { 
          "id": "exp_1732740520", 
          "title": "Cena en Madrid", 
          "category": "Alimentación", 
          "original_amount": 45.00, 
          "original_currency": "EUR", 
          "exchange_rate": 1.0825, 
          "converted_amount": 48.71, 
          "date": "2026-11-27T19:15:00Z" 
        } 
      ] 
    } 
  ] 
} 
## 6. API EXTERNA UTILIZADA: FASTFOREX API 

Nombre del servicio: fastFOREX API (Low-Latency Foreign Exchange & Currency Conversion API). 

Dirección base (Base URL): https://api.fastforex.io 

Punto de acceso (Endpoint) consultado: GET /fetch-one 

Parámetros de consulta (Query Parameters): from (código ISO 4217 de la moneda del gasto, ej. EUR), to (código ISO 4217 de la moneda base del viaje, ej. USD) y api_key (llave de autenticación del desarrollador). 

Ejemplo real de solicitud y respuesta JSON de fastFOREX API: 
// Ejemplo de petición HTTP GET realizada desde Flutter: 
GET https://api.fastforex.io/fetch-one?from=EUR&to=USD&api_key=TU_API_KEY_AQUI 
 
// Respuesta HTTP 200 OK (application/json): 
{ 
  "base": "EUR", 
  "result": { 
    "USD": 1.0825 
  }, 
  "updated": "2026-11-27 20:55:00", 
  "ms": 4 
}

## 7. DEPENDENCIAS DEL PROYECTO (PUBSPEC.YAML) 

A continuación se detallan los paquetes declarados en el archivo pubspec.yaml del proyecto Flutter y la función específica que cumple cada uno dentro de la arquitectura: 
![alt text](imagenes/readme/readme/dwf.PNG)

## 8. INSTRUCCIONES COMPLETAS Y PROBADAS DE EJECUCIÓN 

Las siguientes instrucciones han sido verificadas para que cualquier evaluador pueda compilar y ejecutar el proyecto localmente sin errores: 

### Prerrequisitos del entorno 

Flutter SDK: Versión 3.24.0 o superior instalada y agregada al PATH del sistema. 

Dart SDK: Versión 3.5.0 o superior (incluida automáticamente con Flutter). 

Entorno de ejecución: Android Studio con un emulador Android (API 33+) configurado, Xcode (en macOS para simulador iOS) o un dispositivo físico con Depuración USB habilitada. 

Credencial de API: Una clave gratuita o activa obtenida en https://www.fastforex.io. 

### Pasos de instalación y despliegue 

Comandos de terminal paso a paso para ejecutar TripWallet: 

# 1. Ubicarse en la carpeta raíz del proyecto (descomprimida o clonada) 
cd trip_wallet 
 
# 2. Verificar que el entorno de Flutter no presente errores de configuración 
flutter doctor 
 
# 3. Crear el archivo de variables de entorno en la raíz del proyecto 
# (En Windows PowerShell o terminal Unix/macOS) 
echo "FASTFOREX_API_KEY=coloca_aqui_tu_api_key_de_fastforex" > .env 
 
# 4. Descargar e instalar todas las dependencias declaradas en pubspec.yaml 
flutter pub get 
 
# 5. Listar dispositivos o emuladores disponibles 
flutter devices 
 
# 6. Ejecutar la aplicación en modo depuración sobre el dispositivo activo 
flutter run 

 

Nota de verificación para el evaluador: Al iniciar por primera vez, la aplicación detectará la ausencia del archivo trips_data.json y lo inicializará automáticamente en el directorio interno de la app con una estructura JSON vacía válida. Si no se configura una API Key válida en .env, la aplicación mostrará un aviso controlado y utilizará la tasa de respaldo almacenada en caché. 

## 9. FUENTES, DOCUMENTACIÓN OFICIAL Y AYUDAS UTILIZADAS 

En cumplimiento de las normas de transparencia académica y desarrollo de software, se declaran todas las fuentes técnicas, documentaciones oficiales y herramientas de asistencia empleadas en el diseño y construcción de este proyecto:
![
    
](imagenes/readme/readme/dwarfawdd.PNG)

## 10. LIMITACIONES ACTUALES Y POSIBLES MEJORAS FUTURAS 

### Limitaciones identificadas en la versión actual 

Rendimiento en historiales muy extensos: Al reescribir el archivo trips_data.json completo en cada operación de guardado, un volumen superior a varios miles de gastos podría generar latencia frente a una base de datos indexada. 

Dependencia de tasas históricas en modo sin conexión: Si el usuario viaja a un país cuya divisa nunca fue consultada previamente con internet, no existirá una tasa en caché para estimar la conversión hasta recuperar conectividad. 

Ausencia de respaldo externo automático: Si el usuario desinstala la aplicación o pierde el dispositivo físico, el archivo .json almacenado en el sandbox privado se eliminará junto con la app. 

### Hoja de ruta de mejoras futuras (v2.0) 

Exportación e importación manual de respaldos: Agregar un botón para compartir o guardar una copia del archivo trips_data.json o un reporte CSV/PDF en Google Drive o almacenamiento externo mediante el paquete share_plus. 

Gráficos estadísticos por categoría: Incorporar visualización de distribución de gastos (alimentación, transporte, hospedaje) mediante gráficos circulares con fl_chart. 

Soporte multi-tasa histórica por fecha: Consultar el endpoint /historical de fastFOREX API para aplicar la tasa exacta correspondiente al día en que se efectuó cada compra. 