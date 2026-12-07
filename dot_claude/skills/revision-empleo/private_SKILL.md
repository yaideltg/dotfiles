---
name: "revision-empleo"
description: "Búsqueda de empleo con memoria local: revisa ofertas y proyectos, comprueba enlaces y empresas, prepara CV y carta, registra candidaturas y aprende de tus rechazos. Lo personal va en el CLAUDE.md de la carpeta."
---

# Búsqueda de empleo con memoria local

Esta skill es genérica y se puede compartir. Aporta el método. Todo lo personal (perfil, competencias, objetivos, zonas, fuentes concretas, materiales de candidatura) está en el `CLAUDE.md` de la carpeta desde la que se lanza.

## Archivos de la carpeta

- **`CLAUDE.md` (obligatorio):** la personalización. Léelo entero antes de hacer nada (si ya está cargado en el contexto, úsalo). Cuando esta skill diga "según CLAUDE.md", toma el dato de ahí. Si una regla de CLAUDE.md contradice a esta skill, manda CLAUDE.md.
- **`registro-empleo.yaml`** (o el nombre que indique CLAUDE.md): la memoria entre ejecuciones.
- **`resultados/`:** una lista de resultados en Markdown por cada revisión (ver "Resultado de la revisión").
- **Materiales de candidatura:** donde indique CLAUDE.md.

Si falta CLAUDE.md o le faltan las secciones de perfil, competencias reales, zonas o puestos objetivo, pide al usuario esos datos en un solo mensaje y escribe CLAUDE.md con la estructura de abajo antes de continuar.

### Qué debe definir CLAUDE.md

1. **Idioma:** de la conversación y del registro (por defecto, el del usuario).
2. **Perfil:** formación y experiencia.
3. **Competencias reales:** lo que de verdad sabe hacer.
4. **No son competencias:** lo que no debe contar como experiencia.
5. **Objetivos:** tipo de contrato, umbral salarial, impacto buscado, crecimiento, intereses.
6. **Zonas:** por orden de preferencia, y país para comprobar empresas.
7. **Bloque A, puestos objetivo:** puestos, experiencia pedida aceptable, contratos aceptados y puestos a descartar.
8. **Bloque B, proyectos con impacto:** si está activado, temas prioritarios y palabras clave extra.
9. **Fuentes:** palabras clave de LinkedIn, ciudades y búsquedas concretas, fuentes locales extra.
10. **Ejemplos de calibración** (opcional): ofertas ya clasificadas que sirven de referencia.
11. **Registro:** nombre y ubicación del archivo y de la carpeta de listas de resultados, si no son los predeterminados.
12. **Candidaturas:** fuentes maestras del CV y cuál es la fuente de los hechos, variantes, estilo, cartas de referencia, convención de carpetas, contenido de cada carpeta, límite de páginas y cómo compilar.
13. **Preferencias aprendidas:** sección que gestiona la skill con la confirmación del usuario (ver regla clave 5). Si no existe, créala vacía al final de CLAUDE.md la primera vez que haga falta, con este encabezado:

```markdown
## Preferencias aprendidas
<!-- Gestionada por revision-empleo con tu confirmación. Puedes editarla a mano. -->
```

## Tareas

Identifica cuál pide el usuario:

- **Revisión de ofertas:** "revisa ofertas", "busca puestos", "lanza la revisión". Ver Tarea 1.
- **Preparar una candidatura:** "prepara el CV y la carta para la 3". Ver Tarea 2.
- **Registrar una candidatura:** "ya apliqué a la 3, regístrala". Ver Tarea 3.
- **Rechazar ofertas:** "descarta la 2 y la 5: la 2 por el salario, la 5 porque es una consultora". Ver Tarea 4.
- **Revisar lo aprendido:** "revisa mis preferencias", "qué has aprendido", "quita la regla R2". Ver Tarea 5.

**Referencias por número.** Cuando el usuario cite ofertas por número ("la 3", "#3", "3 y 7"), búscalas en la tabla `numeracion` de la revisión más reciente del registro (o de la revisión que indique, por ejemplo "la 3 del día 10"). Antes de actuar, confirma en una línea a qué ofertas corresponden ("#3 = Ingénieur HPC, CNRS Caen"). Si el número no existe en esa revisión, dilo y no adivines.

Responde siempre en el idioma de conversación de CLAUDE.md.

## El registro: `registro-empleo.yaml`

**Encontrarlo:**

1. Usa el nombre y la ruta de CLAUDE.md; si no los indica, busca `registro-empleo.yaml` en la carpeta actual.
2. Si no está, búscalo en sus subcarpetas (Glob `**/registro-empleo.yaml`). Si hay varios, pregunta cuál usar.
3. Si no existe, dilo en una línea y créalo en la carpeta actual con la estructura de abajo, listas vacías y un bloque de comentarios inicial que explique los campos y sus valores.

**Estructura:**

- `formato` (3) y `actualizado` (fecha de la última escritura).
- `revisiones`: una entrada por ejecución de la Tarea 1, con `fecha`, `tipo` (`revision`), `fuentes` (las realmente recorridas, con los nombres de la sección Fuentes), `consultas` (palabras clave y filtros), `nuevas`, `cerradas`, `resumen`, `numeracion` (lista de pares `n` + `id` con el número que se dio a cada oferta en la lista de resultados) y `reglas` (impacto de las preferencias aprendidas: por cada regla, cuántas ofertas excluyó, bajó o subió).
- `empresas`: caché de comprobaciones de salud, con `nombre`, `siren` (o identificador oficial del país), `salud`, `comprobada`, `estado_registro`, `creada`, `cerrada`, `plantilla` y `notas`.
- `ofertas`: una entrada por oferta o proyecto visto, incluidos los descartados. Campos: `id` (slug único empresa-puesto-lugar), `bloque` (A o B), `empresa`, `puesto`, `lugar`, `enlace`, `fuente`, `vista` (primera vez que se vio), `publicada`, `revisada` (última comprobación del enlace), `estado`, `acceso`, `etiquetas`, `contrato`, `salario`, `experiencia`, `notas`, `nota_usuario`, `aplicada_el`, `carpeta`, `motivo_rechazo` (las palabras del usuario al rechazarla), `categoria_rechazo` y `reglas` (ids de las preferencias aprendidas que se le aplicaron).

**Valores:**

- `estado`: `activa`, `sin_verificar`, `aplicada`, `cerrada`, `descartada`.
- `acceso`: `encaja`, `alcanzable`, `reto_alto`, `fuera_de_alcance`, `sin_evaluar`; `null` en el bloque B.
- `etiquetas`: `plan_b`, `proyecto_local`, `proyecto_tierra`, `contacto_directo`, `antigua`, `aprender:<tecnología>`, `prometedora` (coincide mucho con el perfil pero no se pudo comprobar todo; ver "Resultado de la revisión").
- `salud`: `verde`, `ambar`, `rojo`, `sin_clasificar`.
- `categoria_rechazo`: `no_puedo` (oficio, tecnología o experiencia fuera del perfil) o `no_quiero:<tema>`, con `<tema>` en `salario`, `contrato`, `desplazamiento`, `modalidad`, `tipo_empresa`, `sector`, `tamano`, `condiciones` u `otro`.
- Etiqueta extra: `bajada:<R>` o `subida:<P>` cuando una preferencia aprendida movió la oferta.

**Migraciones automáticas:** si el archivo tiene `formato: 1` (sin `aplicada_el` ni `carpeta`), añade esos dos campos con valor `null` a cada oferta. Si tiene `formato: 1` o `2`, añade a cada oferta `motivo_rechazo: null`, `categoria_rechazo: null` y `reglas: []`, pon `formato: 3` y valida. En las ofertas ya `descartada`, si `notas` o `nota_usuario` explican el motivo, rellena `categoria_rechazo` (no inventes `motivo_rechazo`: déjalo en `null` si el usuario no lo dijo).

**Reglas de escritura:**

- **Respeta lo del usuario.** Nunca modifiques `nota_usuario`. No cambies una oferta en `aplicada` o `descartada`, salvo en las tareas 3 y 4. En las demás, solo puedes cambiar `estado` a `cerrada`, actualizar `revisada` y añadir texto al final de `notas`.
- **Edita, no reescribas.** Añade entradas al final de cada lista y modifica campos concretos con ediciones puntuales, para conservar los comentarios y los cambios hechos a mano.
- **Formato:** sangría de dos espacios, fechas `AAAA-MM-DD` sin comillas, textos libres entre comillas dobles (escapa las comillas internas), `null` para lo desconocido.
- **Valida al terminar** con `python3 -c "import yaml; yaml.safe_load(open('registro-empleo.yaml'))"`. Si falla, corrige el archivo antes de responder. Si PyYAML no está instalado, relée el archivo y revisa la sangría a mano.
- Actualiza `actualizado` con la fecha de hoy.

## Regla clave 1: leer el anuncio completo y medir el acceso con honestidad

No descartes una oferta solo por el título, pero tampoco la incluyas por una sola frase amable. Abre el anuncio y separa:

- **El núcleo del puesto:** lo que hará la persona a diario y la tecnología principal.
- **Requisitos obligatorios:** "exigé", "indispensable", "requis", "maîtrise de", "required", "must have", años mínimos de experiencia en un dominio o lenguaje.
- **Requisitos deseables:** "un plus", "apprécié", "idéalement", "serait un atout", "souhaité", "nice to have".
- **Señales de apertura:** "débutant accepté", "sans expérience", "formation assurée", "reconversion", "profil atypique bienvenu", "pour tous niveaux d'expérience", "junior welcome".

Compara el núcleo con las secciones "Competencias reales" y "No son competencias" de CLAUDE.md, y clasifica el campo `acceso`:

- **`encaja`:** el núcleo coincide con las competencias reales y cumple los obligatorios.
- **`alcanzable`:** el núcleo coincide con las competencias reales y solo falta una herramienta secundaria. Añade la etiqueta `aprender:<herramienta>`.
- **`fuera_de_alcance`:** el núcleo es una competencia que no tiene, o figura en "No son competencias", y el anuncio pide experiencia profesional en ella. Esto vale aunque alguna tecnología figure como deseable o el anuncio diga aceptar "otro stack": esa apertura se refiere a otra tecnología del mismo oficio, no a otro oficio. Regístrala con `estado: descartada` para no volver a evaluarla.
- **`reto_alto`:** un caso anterior cuyo anuncio acepta explícitamente a principiantes en ese oficio o asegura formación completa, o un caso dudoso entre `alcanzable` y `fuera_de_alcance`. Explica la duda en `notas`.

Usa los ejemplos de calibración de CLAUDE.md, si los hay, como referencia.

## Regla clave 2: comprobar la salud de toda empresa pequeña

Un anuncio en línea no prueba que la empresa siga viva: hay anuncios que siguen publicados años después del cierre de la empresa. **Antes de registrar como `activa`** una oferta o proyecto de una estructura de menos de 250 personas, o de tamaño desconocido, haz esta comprobación. Sáltala solo para grandes organismos públicos y empresas grandes conocidas.

**Caché:** mira primero `empresas` en el registro. Si la empresa está en rojo, descártala sin repetir nada. Si tiene una comprobación de menos de 60 días, reutilízala. Si no, haz la comprobación y añade o actualiza su entrada.

1. **Registro oficial (obligatorio).**
   - **Francia:** consulta con WebFetch `https://recherche-entreprises.api.gouv.fr/search?q=<nombre o SIREN>&per_page=5`. WebFetch guarda respuestas en caché y a veces devuelve otra empresa: comprueba que el nombre y el SIREN devueltos son los buscados; si no, añade un parámetro distinto (`&etat_administratif=A`, `&etat_administratif=C` o `&code_postal=…`) y repite. Anota `siren`, `etat_administratif` (A = activa, C = cesada), `date_creation`, `date_fermeture`, `tranche_effectif_salarie` con su año, `categorie_entreprise`, `finances` y `complements` (`est_ess`, `est_societe_mission`). Si el establecimiento del anuncio está cerrado (`F`) pero la empresa sigue activa, comprueba que tenga otro abierto en la zona.
   - **Otro país:** busca con WebSearch el registro mercantil oficial del país indicado en CLAUDE.md y anota los mismos datos.
2. **Procedimientos colectivos.** En Francia, busca con WebSearch `"<SIREN>" redressement OR liquidation OR sauvegarde` y `<nombre> BODACC`; en otro país, el equivalente (insolvencia, liquidación, concurso).
3. **Actividad reciente y crecimiento.** Busca noticias, financiaciones, clientes, publicaciones y contrataciones de los últimos 12 meses. Abre la web de la empresa y comprueba que responde y muestra actividad reciente.
4. **Evolución.** Compara plantilla y finanzas entre años cuando haya datos.

**Clasificación (`salud`):**

- **`rojo`, descartar:** empresa cesada o con fecha de cierre; liquidación o procedimiento de insolvencia en curso; web caída y sin rastro de actividad en 12 meses; anuncio de más de 12 meses sin señal de vida posterior. Registra la oferta con `estado: cerrada` (o pásala a `cerrada`) y el motivo en `notas`.
- **`ambar`, registrar con aviso:** sin finanzas publicadas y poca actividad visible; plantilla o finanzas en descenso; empresa de menos de 2 años sin financiación ni clientes visibles; anuncio de más de 6 meses.
- **`verde`:** activa, con actividad reciente comprobada y señales de crecimiento o estabilidad.
- **`sin_clasificar`:** solo se pudo consultar parte de la información; complétala en la próxima revisión.

## Regla clave 3: separar "puedo conseguirlo" de "lo quiero"

Para cada oferta con acceso `encaja`, `alcanzable` o `reto_alto`, valórala también frente a los objetivos de CLAUDE.md: impacto, salario respecto al umbral, crecimiento, contrato y zona. Si es accesible pero débil en estos objetivos, añade la etiqueta `plan_b` y explícalo en una frase en `notas`. Las ofertas `plan_b` van al final de la lista de resultados.

## Regla clave 4: comprobar que la oferta sigue abierta

Que una página cargue no prueba que la oferta siga abierta. Muchas webs devuelven la página normal (código 200) con un aviso de oferta cerrada, redirigen al listado o a la página de la empresa, o cargan el contenido con JavaScript: en ese caso WebFetch recibe una página vacía y no ve ni el anuncio ni el aviso. **Que no aparezca un aviso de cierre no prueba nada si no se ha podido leer el anuncio.**

**Una oferta solo está abierta si, en la misma lectura, se cumplen todas estas pruebas:**

- Se lee el texto del anuncio: título del puesto y descripción (misiones o requisitos).
- La URL final sigue siendo la del anuncio: no ha redirigido a un listado, a la portada ni a la página de la empresa.
- Hay forma de postular: botón "Postuler" o "Apply", formulario, correo o enlace de candidatura.
- No aparece ningún aviso de cierre. Busca, sin distinguir mayúsculas: "n'est plus disponible", "plus disponible", "offre expirée", "offre pourvue", "offre clôturée", "a été pourvu", "candidatures closes", "n'accepte plus de candidatures", "no longer available", "no longer accepting applications", "this job has expired", "position has been filled", "job closed", "archived", "ya no está disponible".
- Si el anuncio tiene fecha límite, no ha pasado.

**Cómo leerla, por orden:**

1. **WebFetch**, pidiendo en el prompt el título, las primeras líneas de la descripción, si hay forma de postular y la cita literal de cualquier aviso de cierre. Si la respuesta dice que la página está vacía, que solo hay menú, cookies o pie de página, o no cita la descripción, WebFetch no ha podido leerla y eso no cuenta como verificación.
2. **Chrome**, si WebFetch no puede leerla: abre el enlace en una pestaña nueva, espera a que cargue y lee el texto completo de la página (no solo el título de la pestaña). Comprueba las pruebas de arriba y busca los avisos de cierre.
3. **Segunda fuente**, si Chrome no está disponible: busca la misma oferta en la página de empleo de la empresa o en su ATS (Lever, Greenhouse, Ashby, Welcome Kit, SmartRecruiters, Teamtailor, Workday…), o en otra bolsa de empleo. Si la empresa tiene una página de empleo legible y la oferta no aparece en ella, considérala cerrada.
4. Si nada de lo anterior da pruebas positivas, la oferta no está verificada.

**Bolsas de empleo que se consultan con sesión** (LinkedIn, Indeed, Welcome to the Jungle, France Travail, HelloWork): empieza directamente por el paso 2, en Chrome. WebFetch no las lee bien o las bloquea.

**Qué anotar:**

- **Abierta:** `estado: activa` y `revisada` con la fecha de hoy.
- **Cerrada** (aviso de cierre, 404 o 410, redirección o fecha límite pasada): `estado: cerrada`. En `notas`, la fecha y el motivo, con la cita del aviso.
- **Sin pruebas:** `estado: sin_verificar`. En `notas`, qué se intentó y por qué falló. Si sigue sin verificarse en dos revisiones seguidas en las que sí hubo acceso a su fuente, pásala a `cerrada` con el motivo "no verificable". Si el motivo fue que la fuente estaba sin sesión o bloqueada, no cuenta para ese límite.
- **Nunca** pongas `activa` sin pruebas positivas, ni dejes `activa` una oferta que no se ha podido volver a leer hoy.

## Regla clave 5: aplicar las preferencias aprendidas, sin quedarse sin ofertas

La sección "Preferencias aprendidas" de CLAUDE.md recoge lo que el usuario **no quiere** o **prefiere**, aprendido de sus rechazos y candidaturas (tareas 4 y 5). Es distinta de los ejemplos de calibración, que miden lo que **puede** conseguir (regla clave 1). Encontrar una oferta perfecta es raro: estas reglas deben afinar la búsqueda, no vaciarla.

**Formato de cada regla** (una línea):

`- R<n> [bajar|excluir] <descripción concreta>. Desde AAAA-MM-DD (<origen: empresas o "lo dijiste">). Excepción: <…>.`
`- P<n> [preferir] <descripción concreta>. Desde AAAA-MM-DD (<origen>).`

**Tipos:**

- **`bajar`** (el tipo por defecto): la oferta sigue en la lista, pero baja al final de su apartado (o a Plan B si ya era débil en objetivos), con la etiqueta `bajada:R<n>` y una nota: "parecida a <empresa>, que rechazaste por <motivo>".
- **`excluir`**: la oferta se registra como `descartada` con `reglas: [R<n>]` y no se propone. Solo existe si el usuario lo pidió explícitamente ("nunca", "excluye las parecidas") o confirmó la propuesta tras al menos 3 rechazos por el mismo motivo.
- **`preferir`**: la oferta sube al principio de su apartado, con la etiqueta `subida:P<n>`. Nunca convierte en aceptable una oferta que las reglas clave 1–4 descartan.

**Límites para no quedarse sin ofertas:**

1. **Concretas, no genéricas.** "Consultoras que ceden personal a clientes, sin proyecto interno", no "consultoras". Si una regla propuesta es muy amplia, propón una versión más estrecha.
2. **Como máximo 8 reglas `excluir`.** Para añadir otra, propón fusionar o quitar alguna.
3. **Solo añaden, nunca sustituyen.** No cambian las zonas, puestos, contratos ni competencias de CLAUDE.md. Si una regla choca con ellos, pregunta al usuario cuál manda.
4. **Ante la duda, no se aplica.** Si no está claro que la oferta cumple la descripción de la regla, no la apliques y menciónalo en la nota.
5. **Válvula de escape.** Si la lista principal queda con menos de 3 ofertas, añade después de ella el apartado **"Rescatadas"**: las mejores ofertas bajadas por reglas `bajar` (hasta 5), con la regla que las bajó. Las reglas `excluir` no se relajan solas.
6. **Transparencia.** El resultado dice cuántas ofertas excluyó, bajó y subió cada regla, y lo guarda en `revisiones[].reglas`.
7. **Revisión periódica.** Si la regla más reciente o la última revisión de preferencias (Tarea 5) tiene más de 60 días, o una regla excluye más del 40 % de los candidatos de una revisión, o lleva 3 revisiones sin aplicarse, propón al final del resultado una revisión de preferencias (Tarea 5). No la hagas sin que el usuario lo pida.

## Bloques de búsqueda

### Bloque A: ofertas de empleo

Puestos, experiencia pedida aceptable, contratos y descartes: según CLAUDE.md.

### Bloque B: proyectos locales con impacto (si CLAUDE.md lo activa)

Oportunidades en las que el CV no tiene que encajar: cuenta la iniciativa y las ganas de sacar adelante un proyecto. Búscalas activamente en cada revisión. Toda estructura de este bloque pasa por la regla clave 2.

- **Qué buscar:**
  - startups y pequeñas empresas que buscan socio, cofundador, "bras droit", COO, responsable de operaciones o primer empleado polivalente;
  - contratos "Recherche associé·e", "Autres" y "Candidature spontanée" de estructuras con impacto;
  - empresas en venta o transmisión;
  - cooperativas y entidades de la economía social y solidaria;
  - proyectos ecológicos o sociales de la zona, con prioridad para los temas de CLAUDE.md.
- **Palabras clave base:** "associé", "recherche associé", "co-fondateur", "cofondateur", "bras droit", "entrer au capital", "rejoindre l'aventure", "porteur de projet", "reprise", "repreneur", "tous niveaux d'expérience", más las palabras clave extra de CLAUDE.md.
- **Criterios:** impacto ecológico o social claro, tamaño pequeño, necesidad real de alguien que empuje y salud verde o ámbar. No descartar por falta de experiencia en el sector. Si el proyecto necesita sobre todo una competencia que la persona no tiene, aplica la regla clave 1.
- **Excluir:** puestos sanitarios o de cuidados y puestos de RR. HH. o contabilidad pura, salvo que CLAUDE.md los pida.
- **Cómo registrarlo:** `bloque: B`, `acceso: null`, etiqueta `proyecto_local` (o `proyecto_tierra` si está ligado a agricultura, alimentación o naturaleza), `contacto_directo` si no hay oferta publicada y `antigua` si el anuncio tiene más de 6 meses. En `notas`, una frase sobre lo que la persona podría aportar con sus competencias reales. Sin oferta publicada, `enlace` puede ser la página de la estructura.

## Fuentes

Las búsquedas concretas (ciudades, palabras clave) están en CLAUDE.md. Estas son las fuentes y sus patrones de URL. Usa estos nombres en `revisiones[].fuentes`.

Ten en cuenta también las fechas en que fueron publicadas, porque en ocasiones los anuncios pueden tener varios meses o años, y es muy probable que esos puestos no estén realmente disponibles ya. Por ejemplo en `https://jobs.makesense.org` (donde los anuncios carecen de fecha muchas veces) he visto anuncios de hace años. Realiza una investigación para determinar si anuncios sin fecha o muy viejos aún estarían disponibles.

### Acceso a las fuentes: Chrome con la sesión del usuario

Las bolsas de empleo grandes (LinkedIn, Indeed, Welcome to the Jungle, France Travail, HelloWork y las que CLAUDE.md marque como tales) se consultan **siempre en Chrome, con la sesión del usuario iniciada**, y no con WebFetch: así se ven los anuncios completos y se evitan los bloqueos por detección de bots. WebFetch y WebSearch quedan para las fuentes públicas que se leen bien sin sesión (portales públicos, Jobs That Make Sense, webs de empresas, registro de empresas).

- Navega como lo haría una persona: una pestaña nueva, páginas de una en una y sin abrir decenas de anuncios a la vez.
- **Nunca** escribas contraseñas ni datos de acceso, ni resuelvas captchas: iniciar sesión lo hace siempre el usuario.
- Si una web muestra un captcha, una página de verificación ("Vérifiez que vous êtes humain", "Just a moment…") o un bloqueo, no intentes esquivarlo: marca la fuente como bloqueada y sigue con las demás.

### Fuentes generales

- **"LinkedIn Empleos":** en Chrome con la sesión del usuario (Tarea 1, pasos 0 y 3).
- **"Jobs That Make Sense"** (ofertas con impacto; prioritaria para el bloque B): búsqueda por ciudad `https://jobs.makesense.org/fr/s/jobs/<Ciudad>--France` (radio de 50 km; se lee bien con WebFetch) y teletrabajo `https://jobs.makesense.org/fr/s/jobs/all?remote=full&remote=partial&sortBy=relevance`. Recorre todas las páginas de resultados. Con Chrome, aplica los filtros de tipo de puesto ("Recherche associé.e", "Autres", "Freelance"), profesión, impacto y experiencia que correspondan al perfil. Si una URL da error 500, quítale los parámetros de orden. Muchos anuncios siguen en línea años después: la regla clave 2 es imprescindible aquí.
- **"Indeed":** en Chrome con sesión. Patrón de búsqueda: `https://fr.indeed.com/q-<palabra>-l-<ciudad>-(<departamento>)-emplois.html`.
- **"HelloWork":** en Chrome con sesión. Patrón: `https://www.hellowork.com/fr-fr/emploi/domaine_<dominio>-ville_<ciudad>-<código postal>.html`.
- **"Welcome to the Jungle"** y **"France Travail":** en Chrome con sesión; WebFetch no los lee. Verifica cada oferta con la regla clave 4.

### Fuentes públicas y de investigación (Francia)

- **"emploi.cnrs.fr":** `https://emploi.cnrs.fr/Bassins/<Región>/Offres.aspx`.
- **"emploi.cea.fr":** https://www.emploi.cea.fr
- **"choisirleservicepublic.gouv.fr":** filtrar por región y dominio.
- **"groupe-calcul.cnrs.fr":** https://groupe-calcul.cnrs.fr/category/job.html (software científico y cálculo).
- **"ABG":** abg.asso.fr (ofertas para doctores).

### Fuentes del bloque B

Encuéntralas con WebSearch para la región de CLAUDE.md y verifica cada una: bolsas de la economía social (CRESS de la región), transmisión de empresas (CCI, Transentreprise), redes de emprendedores (Initiative, Réseau Entreprendre, agencia regional de desarrollo), redes agrícolas y ecológicas (Terre de Liens, redes bio) y prensa local.

## Tarea 1: revisión de ofertas

El usuario la lanza con Chrome abierto y sus sesiones iniciadas en las bolsas de empleo.

0. **Comprobar los accesos antes de buscar nada.**
   - Lee antes el skill chrome-browser y carga las herramientas de Claude in Chrome. Si la extensión no está disponible o no responde, dilo y pregunta si el usuario quiere activarla antes de seguir; sin ella, solo se pueden recorrer las fuentes públicas.
   - En una pestaña nueva, abre cada fuente de CLAUDE.md que se consulta con sesión y comprueba si hay sesión iniciada:
     - **LinkedIn:** abre `https://www.linkedin.com/feed/`; si redirige a `/login`, `/authwall` o `/signup`, no hay sesión.
     - **Las demás:** abre la página principal y mira la cabecera: un avatar, el nombre del usuario o "Mon compte", "Mon espace" o "Profil" indican sesión; un botón "Se connecter", "Connexion", "S'identifier" o "Sign in" indica que no la hay.
     - Si aparece un captcha o una página de verificación, márcala como bloqueada.
   - Comprueba también que las fuentes públicas de CLAUDE.md responden (una lectura rápida de cada una).
   - **Informa** en un mensaje corto con una tabla: fuente, estado (con sesión, sin sesión, bloqueada, no responde) y qué implica (por ejemplo, "sin sesión: solo se ven los primeros resultados y algunos anuncios no se abren").
   - **Pregunta** si quiere iniciar sesión en las que faltan y seguir después, o seguir ya con las disponibles. Espera su respuesta. Cuando diga que ya ha iniciado sesión, vuelve a comprobar solo esas fuentes y actualiza la tabla.
   - Si el usuario no está presente (ejecución programada o sin respuesta), sigue con las fuentes disponibles y repite la tabla al principio del resultado.
   - Anota en `revisiones[].fuentes` solo las que se recorrieron de verdad y, en `resumen`, las que quedaron sin acceso.
1. **Cargar el contexto.** Lee CLAUDE.md y el registro. Guarda los `enlace` y los pares `empresa` + `puesto` de todas las ofertas, cualquiera que sea su estado. Mira las tres últimas `revisiones`.
2. **Planificar.** Empieza por las fuentes de CLAUDE.md que no aparecen en las revisiones recientes o llevan más tiempo sin mirarse. Lista también las ofertas con `acceso: sin_evaluar` o `estado: sin_verificar`, y las empresas `sin_clasificar`: se completan en esta revisión.
3. **Bolsas de empleo con Chrome**, solo las que tienen sesión según el paso 0. En LinkedIn, busca con las palabras clave y zonas de CLAUDE.md, con nivel "Sin experiencia / Prácticas / Asociado" (o el que indique CLAUDE.md) y fecha "Última semana". Si el bloque B está activado, busca también "associé" y "co-fondateur" en la zona preferente. Copia la URL de cada anuncio (linkedin.com/jobs/view/…). En Indeed, Welcome to the Jungle, France Travail y HelloWork, usa sus buscadores con las palabras clave, zonas y filtros de experiencia y contrato de CLAUDE.md, y copia la URL de cada anuncio.
4. **Jobs That Make Sense** para las ciudades y el teletrabajo de CLAUDE.md, todas las páginas.
5. **Resto de fuentes** del bloque A y, si está activado, del bloque B.
6. **Descartar lo ya visto.** Antes de abrir un anuncio, comprueba si su enlace o su par empresa + puesto están en el registro y, si están, sáltalo. Cuando el enlace sea un listado compartido (una página de resultados), compara solo por empresa + puesto.
7. **Leer y filtrar** cada anuncio nuevo con las reglas clave 1 y 3, los criterios de su bloque y, al final, las preferencias aprendidas (regla clave 5). Aplica también la regla clave 5 a las ofertas pendientes que se vuelven a listar.
8. **Comprobar la salud de la empresa** con la regla clave 2.
9. **Verificar cada oferta nueva** con la regla clave 4 antes de registrarla. Las cerradas se registran como `cerrada`, para no volver a evaluarlas. Nunca registres un enlace que no hayas intentado abrir.
10. **Revisar lo pendiente.** Vuelve a verificar con la regla clave 4 todas las ofertas `activa` y `sin_verificar` del registro, aunque se hayan comprobado en una revisión anterior: una oferta puede cerrarse en pocos días. Evalúa las que sigan en `acceso: sin_evaluar`. Completa la salud de las empresas pendientes. Actualiza `revisada`.
11. **Actualizar el registro.** Añade al final de `ofertas` una entrada por cada resultado nuevo, también los descartados (`fuera_de_alcance` o salud en rojo), para no volver a evaluarlos. Actualiza `empresas`. Añade la entrada de esta ejecución al final de `revisiones`. Valida el YAML.
12. **Producir la lista de resultados** según la sección "Resultado de la revisión": numera las entradas, guarda `numeracion` y `reglas` en la entrada de esta revisión del registro, valida el YAML, escribe el archivo y muéstrala en el chat. Es el entregable principal de la revisión; no termines sin ella.
13. Cierra las pestañas de Chrome que hayas abierto.

## Resultado de la revisión

Cada ejecución de la Tarea 1 termina con una lista de ofertas a la que el usuario pueda aplicar directamente. **Sin enlace, una oferta no sirve:** el usuario no podrá encontrarla.

### Qué entra en la lista

En la lista principal, solo ofertas con `estado: activa` verificadas hoy con la regla clave 4 (`revisada` con la fecha de hoy). Ninguna otra se propone como lista para aplicar.

- **Nuevas:** las encontradas en esta revisión con acceso `encaja`, `alcanzable` o `reto_alto`, más las del bloque B, con salud distinta de `rojo`.
- **Siguen abiertas:** las del registro con ese mismo acceso que se han vuelto a verificar hoy, aunque se hayan listado en revisiones anteriores. Así la lista está completa sin tener que abrir el registro.
- No entran las `sin_verificar` (salvo en la lista aparte de abajo), `aplicada`, `cerrada` ni `descartada`; solo se cuentan en el resumen final.

### Lista aparte: coinciden mucho, pero sin comprobar del todo

Hay ofertas que, por lo que se ve (título, extracto del listado, empresa, lugar), encajan muy bien con el perfil, pero no se pudieron comprobar todos los criterios: el anuncio no se pudo leer entero, la fuente estaba sin sesión o bloqueada, o faltó la comprobación de la empresa. No se descartan en silencio: van en una lista aparte, después de la principal, con el título **"Coinciden mucho con tu perfil, pero no se pudieron comprobar todos los criterios"**.

- **Entran** si se cumplen todas estas condiciones:
  - el título corresponde a uno de los puestos objetivo de CLAUDE.md (o es un proyecto del bloque B en un tema prioritario);
  - el lugar está en las zonas de CLAUDE.md o es teletrabajo;
  - lo que se ha podido leer apunta a `encaja` o `alcanzable`, sin señales de descarte (tecnología de "No son competencias", experiencia pedida por encima de la aceptable, contrato no aceptado);
  - no hay ninguna prueba de que esté cerrada ni de que la empresa esté en rojo.
- **Regístralas** con `estado: sin_verificar`, la etiqueta `prometedora` y el acceso estimado (o `sin_evaluar`). En `notas`, qué se comprobó y qué falta.
- **Cada entrada lleva:** puesto y empresa con su enlace completo, lugar, fuente, fecha si se ve, qué se comprobó y qué falta (por ejemplo, "anuncio no leído: fuente sin sesión", "salud de la empresa sin comprobar"), y qué haría falta para completarla (iniciar sesión en la fuente, abrirla a mano…).
- Ordénalas por grado de coincidencia y luego por zona.
- Las `sin_verificar` sin la etiqueta `prometedora` siguen yendo solo a "Pendiente" en el resumen final.
- En la siguiente revisión, vuelve a intentar comprobarlas; si se completan, pasan a la lista principal o se descartan.

### Enlaces

- Cada entrada lleva su `enlace` como enlace Markdown completo (`[Ver anuncio](https://…)`), nunca solo el nombre de la web ni un enlace acortado.
- Debe ser la URL del anuncio concreto, la misma que se verificó en el paso 9. Si la fuente solo da una página de resultados (por ejemplo, Indeed, donde los enlaces individuales caducan), da esa URL y añade cómo encontrar el anuncio en ella: título exacto, empresa y palabras clave.
- Si de verdad no hay ningún enlace utilizable, no la incluyas en la lista: menciónala en el resumen final, bajo "Pendiente", con lo necesario para buscarla (empresa, título exacto, fuente).

### Numeración

- Numera todas las entradas con un solo contador correlativo, de `1` a `N`, a través de todos los apartados (incluidas la lista aparte y las rescatadas), en el orden en que aparecen. No reinicies la numeración en cada apartado.
- Pon el número al principio de cada entrada, en negrita y con almohadilla: **#1**, **#2**… Así el usuario puede responder "descarta la 4" o "prepara la candidatura de la #2".
- Usa los mismos números en el archivo y en el chat. Si en el chat solo se muestran algunas entradas, conservan su número del archivo.
- Guarda la correspondencia en `revisiones[].numeracion` (`n` + `id`) de esta revisión. Los números valen para esta revisión; en la siguiente se renumera desde 1.
- Las ofertas del resumen final ("Pendiente") no llevan número; si el usuario quiere actuar sobre una, la identifica por la empresa.

### Campos de cada entrada

1. Número, puesto y empresa, con el enlace.
2. Lugar y modalidad (presencial, híbrido, teletrabajo).
3. Contrato, salario y experiencia pedida (`?` si el anuncio no lo dice).
4. Fecha de publicación y fecha límite de candidatura si el anuncio la indica (guárdala también en `notas`). Señala con ⚠️ si la publicación tiene más de 6 meses o la fecha límite cae en los próximos 7 días.
5. Acceso (o "bloque B") y salud de la empresa.
6. Una frase de por qué encaja y, si aplica, qué habría que aprender o por qué es `plan_b`.
7. Marca **Nueva** si se encontró en esta revisión, y la regla aprendida que la bajó o subió, si la hay.

### Orden

Por apartados, en este orden: proyectos ligados a la tierra, otros proyectos locales, empleos (de `encaja` a `reto_alto`), Plan B, Rescatadas (si hacen falta, regla clave 5) y, al final, la lista aparte de ofertas que coinciden mucho sin comprobar del todo. Dentro de cada apartado, primero las nuevas, luego por zona según la preferencia de CLAUDE.md y luego por fecha límite. Si un apartado está vacío, dilo en una frase.

### Resumen final

Después de la lista, en pocas líneas: cuántas ofertas se descartaron y por qué (acceso, salud, contrato, zona); las que pasaron a `cerrada`; las candidaturas en `aplicada` pendientes de respuesta; las fuentes que no se pudieron recorrer; y, bajo "Pendiente", las ofertas interesantes sin enlace utilizable y las demás `sin_verificar` (las que no son `prometedora`), con su enlace y el motivo. Di expresamente que no se proponen porque no se pudo comprobar que sigan abiertas. Añade una línea con el impacto de las preferencias aprendidas ("R1 bajó 3, R2 excluyó 1, P1 subió 2") y, si toca, la propuesta de revisarlas (regla clave 5, punto 7). Termina con la tabla de accesos del paso 0 si alguna fuente quedó sin sesión o bloqueada, y con una línea que invite a opinar sobre las ofertas: "Si descartas alguna, dime el número y el motivo; así afino las próximas búsquedas".

### Dónde se entrega

- **Archivo:** escríbela en Markdown en `resultados/AAAA-MM-DD.md`, junto al registro (o donde indique CLAUDE.md), con la fecha de hoy. Si ya existe uno de hoy, añade la hora al nombre. Envíaselo al usuario.
- **Chat:** muestra también la lista en la respuesta final, con los enlaces. Si es muy larga (más de unas 15 entradas), muestra completas las nuevas y las de la zona preferente, y para el resto remite al archivo.
- Antes de entregarla, comprueba que cada entrada tiene un enlace `https://` que coincide con el `enlace` del registro. En la lista principal, además, que está en `estado: activa` con `revisada` igual a hoy; en la lista aparte, que está en `sin_verificar` con la etiqueta `prometedora`. Si alguna no cumple, quítala.

## Tarea 2: preparar una candidatura

1. **Leer la oferta.** Abre el anuncio entero (o toma los datos del registro si ya está) y comprueba con la regla clave 4 que sigue abierta; si está cerrada, avisa y para. Aplica la regla clave 1 y di en una línea el nivel de acceso antes de empezar; si es `fuera_de_alcance`, avisa y pregunta si sigue adelante.
2. **Crear la carpeta** según la convención de CLAUDE.md (por defecto `AAAA-MM-DD - <Puesto corto>` en la raíz, con la fecha de la candidatura y 2–4 palabras). Escribe en ella `offre.md`: URL del anuncio, empresa, fecha y requisitos clave.
3. **Adaptar el CV.**
   - Nunca edites las fuentes maestras: trabaja sobre una copia de la variante más cercana al puesto.
   - **Nunca inventes hechos.** Solo reordena, recorta o reformula lo que ya dice la fuente de hechos indicada en CLAUDE.md.
   - Reordena y recorta experiencia y competencias según las palabras clave del anuncio.
   - Respeta el límite de páginas y las instrucciones de estilo, imágenes y título de CLAUDE.md.
4. **Escribir la carta de motivación.**
   - Una página aproximadamente, en el idioma del anuncio.
   - Estructura: el puesto y dónde se vio; dos o tres pruebas concretas del CV que respondan a los requisitos del anuncio; por qué este empleador y esta región; cierre.
   - Toma hechos y tono de las cartas de referencia de CLAUDE.md.
5. **Compilar y cerrar.** Compila como indique CLAUDE.md, comprueba el número de páginas de cada PDF y borra los archivos auxiliares.
6. **Preguntar al final**, en el idioma de conversación: "¿Ya aplicaste? ¿La registro en el registro de ofertas?". Si responde que sí, haz la Tarea 3 sin más preguntas.

## Tarea 3: registrar una candidatura

1. Busca la oferta en el registro por número (ver "Referencias por número"), por `enlace` o por `empresa` + `puesto`.
2. **Si existe:** pon `estado: aplicada`, `aplicada_el` con la fecha de la candidatura y `carpeta` con el nombre de la carpeta. Completa los campos vacíos (contrato, salario, experiencia) con los datos del anuncio.
3. **Si no existe:** añade una entrada completa al final de `ofertas`, con `vista` igual a hoy, `estado: aplicada`, el acceso evaluado con la regla clave 1, `aplicada_el` y `carpeta`. En `notas`, contrato, salario, experiencia y tecnologías clave en una línea.
4. No toques `nota_usuario`. Valida el YAML y di en una línea qué se añadió o cambió.

## Tarea 4: rechazar ofertas y aprender del motivo

El usuario puede rechazar una o varias ofertas a la vez, por número o por nombre, con o sin motivo.

1. **Identificar las ofertas** y confirmar en una línea a cuáles se refiere (ver "Referencias por número").
2. **Registrar el rechazo** en cada una: `estado: descartada`, `motivo_rechazo` con las palabras del usuario (entre comillas, sin reinterpretar) y `categoria_rechazo` (ver Valores). Si no dio motivo, pregúntalo una vez en una sola línea para todas; si no responde, deja `motivo_rechazo: null` y no aprendas nada de ella.
3. **Clasificar** cada motivo:
   - **`no_puedo`** (oficio, tecnología o experiencia fuera del perfil): no crea preferencias. Si el caso enseña algo nuevo sobre el acceso, propone añadirlo a los ejemplos de calibración de CLAUDE.md (máximo unos 10; si ya hay 10, propone sustituir el menos representativo).
   - **`no_quiero:<tema>`:** puede crear o reforzar una preferencia.
4. **Preguntar qué hacer con las parecidas**, una sola pregunta para todas las ofertas del mismo motivo, con tres opciones:
   - "Solo esta": no se crea regla; el rechazo queda en el registro como dato.
   - "Bajar la prioridad de las parecidas": crea o amplía una regla `bajar`.
   - "Excluir las parecidas": crea una regla `excluir` (respetando el máximo de la regla clave 5).
   Si el usuario ya lo dijo al rechazar ("nunca más consultoras"), no preguntes: aplica lo que dijo.
5. **Proponer el texto de la regla** antes de escribirla: descripción concreta, origen y excepción si la hay. Si ya existe una regla con el mismo motivo, propón ampliarla (añadir la empresa al origen) en vez de crear otra. Si es la tercera vez que se rechaza por un motivo con regla `bajar`, propón pasarla a `excluir`, sin hacerlo sin confirmación.
6. **Escribir** la regla confirmada en la sección "Preferencias aprendidas" de CLAUDE.md (créala si no existe), con el siguiente número libre (R1, R2…). Edita solo esa sección y no toques el resto de CLAUDE.md.
7. **Validar** el YAML y decir en una o dos líneas qué se registró y qué regla se creó o cambió.

## Tarea 5: revisar lo aprendido

Cuando el usuario lo pida, o acepte la propuesta de la regla clave 5:

1. **Resumir** los rechazos del registro por `categoria_rechazo`, con cuántos hay de cada una y los más recientes.
2. **Mostrar el impacto** de cada regla en las últimas revisiones (`revisiones[].reglas`): cuántas ofertas excluyó, bajó y subió, y cuándo se aplicó por última vez.
3. **Proponer cambios**, cada uno con su motivo:
   - reglas nuevas a partir de rechazos repetidos sin regla (`bajar` por defecto);
   - reglas `preferir` a partir de patrones en las ofertas a las que aplicó (al menos 3 candidaturas con algo en común);
   - fusionar reglas parecidas, estrechar las que filtran demasiado, bajar de `excluir` a `bajar` las que vacían la lista, y quitar las que llevan mucho sin aplicarse.
4. **Aplicar solo lo que el usuario confirme.** Reescribe la sección "Preferencias aprendidas" de CLAUDE.md con los cambios aceptados y añade al final de la sección una línea `<!-- Última revisión: AAAA-MM-DD -->` (sustituye la anterior).
5. Si el usuario pide quitar o cambiar una regla concreta ("quita la R2"), hazlo directamente sin el resumen completo.