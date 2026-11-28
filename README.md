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