# RISC-V Assembly: Estructura de Computadores

Este repositorio contiene una colección de programas desarrollados en ensamblador **RISC-V (RV32I)**. El objetivo del proyecto es demostrar el control de periféricos (LEDs, displays de 7 segmentos y botones) mediante técnicas de **Polling** e **Interrupciones** en un sistema con E/S mapeada en memoria.

## 📂 Estructura del Proyecto

El código se organiza según la metodología de gestión de periféricos y la complejidad de las tareas:

### 1. Núcleo y Utilidades
* **Definiciones de Hardware**: Archivos que contienen las direcciones base (`GPIOBASE: 0xFFFF0100`, `TIMERBASE: 0xFFFF0200`) y los offsets de los registros para el control de pines.
* **Funciones de Tiempo**: Implementación de rutinas de retardo (`wait`) utilizando los registros `MTIME` del sistema para generar esperas precisas en milisegundos.
* **Tareas de Fondo**: Una tarea persistente (`task`) que gestiona un cronómetro visual en los displays de 7 segmentos mientras el procesador atiende otras peticiones.

### 2. Control por Polling (Espera Activa)
Programas que monitorizan el estado de los periféricos mediante bucles continuos:
* **Entrada/Salida Básica**: Control de encendido de LEDs rojos y azules condicionado por el estado de los pulsadores PB0 y PB1.
* **Temporización Multinivel**: Gestión de múltiples hilos lógicos para parpadear diferentes grupos de LEDs a frecuencias independientes (500ms, 700ms, 900ms).
* **Contadores Dinámicos**: Implementación de un contador decimal (00-99) que incrementa con pulsaciones validadas por software.

### 3. Sistema de Interrupciones
Uso de registros de control y estado (CSR) como `utvec`, `uie` y `ustatus` para una gestión eficiente del hardware:
* **Interrupciones Externas**: Manejo de eventos asíncronos generados por botones para cambiar el estado de LEDs sin bloquear la ejecución principal.
* **Interrupciones de Timer**: Uso del comparador del temporizador (`MTIMECMP`) para generar eventos periódicos exactos, como parpadeos o cambios de frecuencia en tiempo real.
* **Gestión Híbrida**: Rutinas de tratamiento de interrupción (ISR) que identifican si la causa del evento fue el temporizador o un periférico externo.

### 4. Actividades de Consolidación
* **Actividades CV (A31-A38)**: Ejercicios progresivos que incluyen desde secuencias de luces tipo "coche fantástico" hasta sistemas de control de displays con memoria de estado.

## 🛠️ Especificaciones Técnicas

### Mapa de Pines (GPIO)
* **LEDs**:
    * Rojos: Pines 0-3.
    * Verdes: Pines 4-7.
    * Azules: Pines 8-11.
* **Displays 7 Segmentos**:
    * Display 0 (Izquierdo): Pines 12-19.
    * Display 1 (Derecho): Pines 20-27.
* **Botones**: PB0 (Pin 28), PB1 (Pin 29), PB2 (Pin 30).

## 🚀 Instrucciones de Uso
1.  Utiliza un simulador compatible con RISC-V RV32I (ej. RARS con configuración de periféricos personalizada).
2.  Carga el archivo `dacio_def.s` para asegurar que las constantes de memoria estén disponibles.
3.  Ensambla y ejecuta el programa deseado. Para los programas de interrupciones, asegúrate de que el simulador tenga habilitado el soporte para excepciones de usuario.

---
*Documentación generada para el repositorio de Estructura de Computadores.*
