# Postulación ID27 (IDeA I+D 2027, ANID): plan de llenado desde informática

Documento de trabajo, **no versionado todavía**. Se basa en el formulario `Formulario-Postulacion-ID27` (parte en español, que ya trae un borrador en azul con marcas `[PENDIENTE]` y `[CONFIRMAR]`) y en el estado real del repositorio al 15-dic-2026.

**Reglas del formulario que condicionan todo** (portada y encabezados de cada punto):

- Máximo **50 páginas** en total. Los límites por punto suman **40**: 1.1 (1), 1.2 (2), 1.3 (1), 1.4 (5), 1.5.1 (2), 1.5.2 (2), 1.5.3 (3), 2.1.1 (1), 2.1.2 (4), 2.2.1 a 2.2.4 (5), 2.3 (3), 2.4 Gantt (2), 2.5 (3), 2.6 a 2.8 (4 en conjunto), 2.9 (2).
- Se borran las instrucciones en azul. Las citas textuales van entre comillas o en cursiva y con su referencia.
- **Todo uso de IA se declara en el cuerpo del formulario** (punto 2.9). Omitirlo puede evaluarse como omisión relevante.
- Hay que elegir un solo idioma (español o inglés) para formulario, cartas y presupuestos.
- Los **datos que ya trae el borrador** y que no vienen del código (cifras de ENDIDE, SIES, TRL de la calculadora, equipo, montos) **no se verificaron aquí**.

## 1. Dónde puedes aportar

| Nivel | Qué significa |
| --- | --- |
| **Lidera** | Es tu área: tú escribes y respaldas. |
| **Aporta** | Otra persona escribe; tú das datos técnicos y evidencia. |
| **Apoya** | Solo revisas coherencia técnica. |

| Punto del formulario | Nivel | Qué aportas desde informática |
| --- | --- | --- |
| Clasificación, video de presentación | Apoya | Parte técnica del video (app anunciando un beacon, panel editando un mensaje). |
| 1.1 Problema | Apoya | Nada técnico; solo revisar que no contradiga la solución. |
| **1.2 Solución** | **Lidera** | Descripción técnica, condiciones de uso, diagramas, comparación con alternativas, TRL a alcanzar. |
| 1.3 Líneas temáticas | Apoya | Solo si el proyecto es temático; el borrador lo declara **genérico**. |
| **1.4.1 Resultados previos** | **Lidera** | Qué está construido y probado, con evidencia fechada. |
| 1.4.2 Proyectos previos, 1.4.3 (propiedad intelectual y publicaciones) | Aporta | Historial del repositorio y dependencias (licencias). |
| **1.4.3 Fundamentación tecnológica** | **Lidera** | Brechas técnicas reales, avance respecto de lo existente. |
| 1.5.1 Mercado | Aporta | Costo por recinto (dispositivos, instalación, alojamiento). |
| 1.5.2 Impactos | Aporta | Supuestos técnicos del impacto económico y territorial. |
| **1.5.3 Mapa de ruta** | **Aporta** | Etapas técnicas de réplica, riesgos tecnológicos, modelo de operación. |
| 2.1.1 Objetivos | Apoya | Que los tres objetivos específicos sean medibles técnicamente. |
| **2.1.2 Metodología** | **Lidera** | Protocolo técnico de ensayos, instrumentación, métricas y análisis. |
| **2.2.1 Resultado tecnológico** | **Lidera** | Componentes, TRL entrada y salida, validaciones, indicadores y metas, hitos. |
| 2.2.2 Colaboración, 2.2.4 Negocios | Apoya | Requisitos técnicos de la contraparte, supuestos de costo. |
| **2.2.3 Protección** | **Aporta** | Inventario de código, arquitectura y licencias. |
| 2.3 Otros resultados | Aporta | Manuales, documentación, formación técnica de estudiantes. |
| **2.4 Carta Gantt** | **Lidera** (OE2) | Desglose realista de las actividades informáticas. |
| **2.5 Gastos imprescindibles** | **Aporta** | Especificación, cantidad y justificación de equipos; costo de alojamiento. |
| 2.6 y 2.7 Equipo y formación | Aporta | Tu rol, tus horas y las tareas de estudiantes. |
| 2.8 Otros proyectos | Apoya | Solo tus propias dedicaciones. |
| **2.9 Uso de IA** | **Lidera** | Declaración completa y veraz. |

## 2. Cinco alertas antes de escribir

1. **El borrador describe un estado anterior del sistema.** Dice que a agosto de 2026 «la API, el despliegue PostgreSQL y su integración con la aplicación seguían pendientes». Hoy hay una API pública en producción (`proyectosignal.cl`), PostgreSQL en Supabase, un panel con roles y auditoría, catálogo versionado con `ETag` que la app guarda para orientar sin conexión, y pruebas automáticas. Actualiza 1.2, 1.4.1 y 2.2.1 con lo real y con fechas. **Qué nivel TRL corresponde lo decide la calculadora de madurez** y su evidencia, no esta lista: no subas la declaración sin respaldo, ni la dejes por debajo de lo demostrable.
2. **El Gantt y el presupuesto pueden estar sobredimensionados.** «Diseño e integración Android–BLE, API, BD y gestor» (OE2, meses 4 a 12) describe construir lo que en gran parte ya existe. Reformúlalo como consolidación, instrumentación y validación (ver 2.4).
3. **Declara tu uso de asistentes de IA para programar.** La tabla 12 solo menciona ChatGPT para las secciones 1 y 2. Si parte del prototipo, de su documentación o de este formulario se hizo con un asistente (por ejemplo Claude Code), debe figurar con herramienta, sección, propósito y criterio de control (revisión humana, pruebas automáticas). Una nota: la protección de propiedad intelectual de código generado con ayuda de IA es un tema que la unidad de transferencia debe evaluar antes de afirmar titularidad.
4. **Datos personales y ética.** El piloto es con 30 personas ciegas o con baja visión: datos sensibles (discapacidad). Las bases piden certificado de ética y un **Plan de Gestión y Protección de Datos Personales** (Ley 21.719). Tú defines el flujo técnico de datos (qué registra la app, dónde, con qué seudónimo, quién accede, cuánto se guarda). Aparte, el sistema ya guarda datos personales ajenos al estudio (cuentas del panel, mensajes de contacto y suscriptores del boletín): decláralos en el plan.
5. **No queda claro quién es el equipo informático en la tabla 9.** El Gantt asigna «equipo informático» a OE2 y OE3, pero solo las tres primeras filas de la tabla describen funciones y ninguna dice «informática». Debe aparecer tu nombre, cargo, rol, funciones críticas, HH/mes y $/HH, o el cargo a contratar.

## 3. Evidencia del repositorio que puedes citar

Actualízalo con los comandos antes de entregar; los números cambian.

| Dato | Valor al 15-dic-2026 | Cómo se verifica |
| --- | --- | --- |
| Inicio y actividad | Primer commit 26-jul-2026, 78 commits | `git log` |
| App Android | Kotlin y Compose; lee iBeacon, AltBeacon y Eddystone; ventana deslizante de RSSI y distancia por modelo log-distancia; voz (TTS), vibración configurable, umbral de activación ajustable (0,5 a 10 m), historial, catálogo sin conexión; reanuncio con enfriamiento de 8 s | `BeaconsAndroid/app/src/main/java/…` |
| Servidor y panel | Express 5, Prisma 7 y PostgreSQL; roles, auditoría, secciones editables, recursos, galería | `server/`, `apps/web/` |
| Despliegue | Cloudflare Pages + droplet (Caddy) + Supabase, dominio propio | `docs/despliegue-droplet.md` |
| Pruebas | Servidor 612, web 114, paquete compartido 43, e2e 53; Lighthouse móvil 96 a 98 de rendimiento y 100 de accesibilidad | `npm test`, `npm run e2e`, `npm run lighthouse` |
| Accesibilidad web | WCAG 2.1 AA verificada con axe; revisión con lector de pantalla pendiente | `docs/revision-lector-pantalla.md` |
| Brecha visible | La app Android tiene una sola prueba unitaria real (`CatalogoBeaconsTest`) y no hay registro estructurado de eventos para experimentos | Revisar `BeaconsAndroid/app/src/test` |

## 4. Plan por punto

Marca cada casilla al terminarla. **Orden recomendado**: A (evidencia y alertas) → B (técnico) → C (tablas y presupuesto) → D (cierre y coherencia).

### A. Primero: evidencia y datos de partida

- [ ] **A1.** Congelar una **versión de referencia** (etiqueta de git, fecha, build de la app) para que todo el formulario cite el mismo estado.
- [ ] **A2.** Escribir una página «Estado actual del sistema» (qué existe, qué falta) con evidencia fechada. Es la base de 1.2, 1.4.1 y 2.2.1.
- [ ] **A3.** Inventario de licencias de las dependencias (npm y Gradle) para 1.4.2 (tabla 3), 2.2.3 y la libertad de operación.
- [ ] **A4.** Resolver con la dirección las preguntas de la sección 5 de este documento.
- [ ] **A5.** Decidir quién es la persona del equipo informático y cuántas HH/mes dedica (alerta 5).

### B. Texto técnico

**1.2 Solución (máx. 2 págs.) — lidera**

- [ ] Definir el sistema en 3 componentes: balizas BLE, app Android, gestor de contenidos con API.
- [ ] Condiciones de uso: Android compatible (versión mínima 8.0), Bluetooth y permisos, sin red para orientar (catálogo local).
- [ ] Indicadores de desempeño (los del borrador): activaciones correctas, omisiones, repeticiones, latencia mediana y P90, comprensión.
- [ ] Comparación con alternativas (el borrador cita Lazarillo, NavCog3 y la patente US9983289B2): tabla de 4 columnas (qué hace, qué requiere, qué no resuelve, diferencia de SIGNAL). Cuida las citas: textual entre comillas.
- [ ] Actualizar la **Figura 1** o agregar una de arquitectura (hay diagramas base en `docs/diagramas/`; actualizar el hosting).
- [ ] Reescribir el párrafo del estado de desarrollo según A2.
- [ ] Resolver el `[CONFIRMAR]` de la entidad asociada con la dirección (qué aporta y qué activa).

**1.4.1 Resultados previos (parte de 1.4, máx. 5 págs.) — lidera**

- [ ] Tabla 1: fila de «prueba de concepto» actualizada. Nivel de validación = lo que de verdad se probó (laboratorio o recinto), con fecha y quién lo hizo.
- [ ] Añadir filas si corresponde: sistema integrado en producción, panel de contenidos, accesibilidad web, pruebas automáticas.
- [ ] Para cada resultado: quién lo logró, cómo se validó, cómo aporta al TRL de entrada. **No repetir la evidencia técnica**: va en la calculadora y en el documento «Evidencia TRL».
- [ ] Tabla 2 (proyectos previos): completar el período y la fuente de financiamiento de Conocimiento 2030 (`CON24E20019`), hoy `[PENDIENTE]`.
- [ ] Tabla 3: con A3, redactar los activos de software (código, arquitectura, contenidos, documentación) y su titularidad (`[PENDIENTE]`).

**1.4.3 Fundamentación tecnológica — lidera**

- [ ] Redactar **brechas técnicas concretas** a partir de lo que falta hoy. Candidatas (verifica cada una antes de escribirla):
  - estimación de distancia por RSSI sin validar entre modelos de teléfono ni entre recintos;
  - ausencia de registro estructurado para experimentos;
  - pruebas automáticas mínimas en Android;
  - gestor pensado para un solo recinto (réplica en otro exige soporte de varios);
  - monitoreo del estado de las balizas (por ejemplo la batería): no lo encontré en el código, confírmalo.
- [ ] Para cada brecha: por qué impide hoy la implementación y qué actividad del Gantt la cierra.
- [ ] Alinear con el riesgo del punto 1.5.3 (variación BLE, desactualización de mensajes).

**1.5.3 Mapa de ruta (parte técnica, máx. 3 págs.) — aporta**

- [ ] Etapas técnicas de réplica en un segundo recinto: diagnóstico, instalación, calibración, mantención.
- [ ] Modelo de operación: quién mantiene el servidor (droplet + Supabase), quién edita mensajes, quién repone baterías, costo anual aproximado.
- [ ] Riesgos tecnológicos y respuesta (variación BLE, compatibilidad de teléfonos, continuidad del servicio, seguridad).
- [ ] Condición de avance medible para la tabla (la columna «Condición para avanzar»).

**2.1.2 Metodología (máx. 4 págs.) — lidera**

- [ ] **Definiciones operativas** (lo que hoy falta para medir): qué es «activación correcta», «omisión», «repetición» y «aviso incorrecto»; cómo se mide la **latencia** (de la primera detección sobre el umbral al inicio de la voz).
- [ ] **Distancia de activación y tiempo de anticipación.** Se estima como velocidad de marcha por (latencia + duración del mensaje). Con 1 m/s y un mensaje de 3 s se necesitan unos 3 m. En la app hoy el umbral de activación es un ajuste de la persona usuaria (de 0,5 a 10 m, 1,5 m por defecto): para los ensayos conviene fijarlo por punto y registrarlo. Es un ejemplo para plantear la pregunta: mide con tus datos y fija la meta antes de los ensayos finales, como pide el borrador.
- [ ] **Matriz de ensayos:** modelos de teléfono × puntos × distancias × obstáculos × repeticiones. El borrador pide al menos 3 teléfonos y 10 repeticiones por combinación: calcula cuántas corridas son.
- [ ] **Instrumentación:** especificar un registro de eventos (marca de tiempo, baliza, RSSI, distancia estimada, decisión, mensaje, latencia) con identificador seudonimizado, que se pueda exportar y analizar.
- [ ] Análisis: qué se calcula (proporciones, mediana, P90, intervalo de confianza del 95 %) y con qué herramienta.
- [ ] Diagrama de la metodología por fases (las tres del borrador).
- [ ] Tu parte del **protocolo de datos** para el comité de ética (flujo, seudonimización, acceso, plazo de conservación).

**2.2.1 Resultado tecnológico (máx. 5 págs. con 2.2.2 a 2.2.4) — lidera**

- [ ] **Componentes:** listado final y versionado (balizas, app, API, base, gestor, catálogo, documentación).
- [ ] **Protección previa:** el borrador dice IPRL 2 y deja titularidad pendiente: depende de A3 y de la unidad de transferencia.
- [ ] **TRL de entrada:** lo que fije la calculadora, con la evidencia de A2.
- [ ] **TRL de salida (meta 6 al mes 24):** qué demostración integrada y en qué «entorno relevante» (qué recinto, qué condiciones).
- [ ] **Hitos** (máx. 2): reformularlos según lo que realmente falta. Un hito es un logro verificable, no una actividad. Al menos uno debe cumplirse en el primer año (el borrador tiene TRL 4 al mes 12).
- [ ] **Indicadores y atributos de aceptación:** las metas del borrador (≥ 90 % de activaciones, ≤ 10 % de omisiones o errores, ≥ 80 % de comprensión, mejora de ≥ 15 puntos porcentuales) se confirman cuando haya una línea base medida.

**2.9 Uso de IA (máx. 2 págs.) — lidera**

- [ ] Una fila por herramienta: **ChatGPT** (como ya está) y, si aplica, el **asistente de programación** usado en el desarrollo y la documentación del prototipo.
- [ ] Por fila: sección donde se usó, propósito concreto y criterio técnico (revisión humana, pruebas automáticas, qué se verificó).
- [ ] Confirmar con la dirección el texto final y que lo declarado coincida con lo hecho.

### C. Tablas, Gantt y presupuesto

**2.4 Carta Gantt (máx. 2 págs. y archivo aparte con el formato de la plataforma) — lidera OE2**

- [ ] Partir de lo que ya existe y reescribir OE2 en paquetes realistas. Propuesta de desglose:
  1. Registro de eventos e instrumentación de la app.
  2. Herramienta y procedimiento de calibración por baliza y por recinto.
  3. Reglas de activación y filtrado (evaluación y ajuste de las existentes).
  4. Compatibilidad entre modelos Android (matriz).
  5. Gestor de contenidos: versionado, flujo de actualización, auditoría y manual.
  6. Pruebas automáticas y accesibilidad de la app (TalkBack).
  7. Seguridad, respaldos y operación del servicio.
  8. Documentación, manuales y protocolo de instalación.
- [ ] Asignar a cada actividad mes de inicio y fin, responsable (por rol) y entregable verificable.
- [ ] Marcar los hitos (TRL 4 mes 12, TRL 5 mes 18, TRL 6 mes 24) y que coincidan con 2.2.1.
- [ ] Indicar en qué actividades participa cada entidad asociada, consistente con la carta de compromiso.

**2.5 Gastos imprescindibles (máx. 3 págs.) — aporta**

Recuerda los topes de las bases que muestra el formulario: infraestructura hasta el 20 % del subsidio, los equipos los autoriza la SIA y debes justificar por qué comprar y no arrendar o contratar el servicio; el subsidio es de hasta 230 millones de pesos (115 millones por año), con aporte mínimo de 30 % de la beneficiaria y 15 % de las asociadas.

- [ ] **Tabla 5, balizas BLE:** cantidad (puntos de decisión del recinto más repuestos y balizas de calibración), modelo, protocolo (iBeacon, AltBeacon, Eddystone), duración de batería, cotización.
- [ ] **Tabla 5, teléfonos Android:** cuántos y de qué gamas, justificando por qué no se usan los de las personas participantes ni se arriendan.
- [ ] **Tabla 5, equipamiento informático:** solo si no hay disponibilidad institucional.
- [ ] **Tabla 6, infraestructura:** solo si procede (fijaciones, alimentación); según el recinto.
- [ ] **Tabla 7, subcontratos:** nada que sea investigación central.
- [ ] **Gastos de operación:** alojamiento tecnológico real (droplet, dominio, Supabase, copias de respaldo), con su costo mensual y anual por 24 meses.
- [ ] Verificar que la planilla de costos sea coherente con el Gantt y con la metodología.

**2.6 a 2.8 Equipo, formación y otros proyectos (máx. 4 págs. en conjunto) — aporta**

- [ ] Tu fila en la tabla 9: cargo, rol, funciones críticas, HH/mes y $/HH.
- [ ] Funciones del equipo informático (arquitectura e integración, instrumentación, operación del servicio) y cómo se cubre si una persona falta.
- [ ] 2.7: tareas técnicas supervisadas para estudiantes (pruebas, documentación, calibración), con número, dedicación y supervisión (hoy `[PENDIENTE]`).
- [ ] 2.8: tus dedicaciones a otros proyectos (tablas 10 y 11).

**2.2.3 Protección y 2.3 Otros resultados — aporta**

- [ ] Protección: redactar tipo (derecho de autor o registro de software), alcance y materia con A3; la decisión es de la unidad de transferencia.
- [ ] 2.3 Formación de capacidades: entregables técnicos reproducibles (guía de instalación, de calibración y de actualización de contenidos).

### D. Cierre y coherencia

- [ ] El video de presentación (obligatorio por admisibilidad) incluye una demostración técnica corta y el enlace coincide con el de la plataforma.
- [ ] Mismos nombres, fechas, TRL, plazos y cifras en 1.2, 1.4, 2.1, 2.2, el Gantt y la planilla de costos.
- [ ] Toda cita textual entre comillas y toda referencia en la lista final.
- [ ] Eliminar las instrucciones en azul y las marcas `[PENDIENTE]` y `[CONFIRMAR]`.
- [ ] Contar páginas (≤ 50) y respetar el límite de cada punto.
- [ ] Revisión final del punto 2.9 contra lo realmente usado.

## 5. Preguntas para la dirección (resuélvelas en A4)

1. ¿Qué nivel TRL de entrada declara hoy la calculadora (la del 02-12-2026 decía 3 con TRL 4 sin cumplir) y se reevaluará con el estado actual del sistema?
2. ¿Quién es la entidad asociada y qué aporta exactamente (recinto, personas, recursos)?
3. ¿Cuántos recintos y puntos de decisión tendrá el piloto del Campus Alameda?
4. ¿Cuál es tu cargo y dedicación formal en el proyecto, y quién dirige (la calculadora dice una persona y el proyecto previo otra)?
5. ¿La titularidad del código y la categoría de transferencia (licencia, I+D de interés público, precompetitivo) ya están definidas por la universidad?
6. ¿Hay comité de ética institucional y un plan de datos personales ya aprobado, o hay que preparar ambos?
