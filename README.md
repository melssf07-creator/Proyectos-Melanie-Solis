# Proyectos Melanie Solis

Repositorio de proyectos de **Melanie Sayuri Solis Fuentes**, estudiante de Ingeniería Mecatrónica en la UDLAP, capitana del equipo de robótica STEM UDLAP y fundadora de Rising Girls.

---

## 🏆 HerLAB — Medalla de bronce en Infomatrix

<p align="center">
  <img src="HerLAB/Assets.xcassets/AppIcon.appiconset/ChatGPT%20Image%20Feb%2027,%202026%20at%2001_00_11%20PM.png" width="180" alt="Ícono de HerLAB">
</p>

Con este proyecto gané la **medalla de bronce en [Infomatrix Latinoamérica](https://infomatrix.lat/convocatoria/)**, competencia de ciencia y tecnología organizada por Solacyt.

**HerLAB** (*"Science for brilliant girls"*) es una app para iPhone/iPad hecha en **SwiftUI**. Enseña a niñas conceptos de programación, lógica digital y ciencia a través de misiones gamificadas, con mujeres pioneras de la computación como guías. El objetivo es cerrar la brecha de género en STEM desde edades tempranas: que las niñas se vean como programadoras, ingenieras y científicas.

### ¿Cómo funciona?

La app tiene un **mapa de misiones** estilo camino (tipo Duolingo). Cada misión se desbloquea al completar la anterior y da XP, estrellas y niveles.

| Misión | Guía | Qué aprende la niña |
|---|---|---|
| **01 · The Message from the Stars** | Ada Lovelace | Historia de la primera programadora y del primer algoritmo (1843), la señal "Wow!" de 1977, y una actividad con la **cámara y ARKit** para "capturar la señal" apuntando al cielo. |
| **02 · The Architects of Logic** | Adele Goldstine | Historia de la ENIAC y las primeras programadoras. Flashcards interactivas de compuertas **AND, OR y NOT**, y un tablero donde arrastra compuertas para reparar circuitos. |
| **Reto de prestigio: The Blackout Paradox** | — | Desafío avanzado opcional de lógica combinada con un esquema de circuito y panel de control (+500 XP). |
| Robotics, Code Lab, Space, Binary Explorer, Sensors Lab, Signal Decoder, Final Launch | — | Misiones planeadas en el mapa (pantalla "Coming Soon"). |

### Funciones principales

- **Gamificación:** XP, niveles con títulos ("Curious Beginner" → "Legendary Master"), estrellas, racha de días y desbloqueo en cascada de misiones.
- **Diario científico:** bitácora de experimentos en 4 pasos siguiendo el método científico (qué quiero descubrir, materiales, procedimiento, resultados). Incluye **dictado por voz** (Speech), **foto de materiales** (PhotosUI), **dibujo a mano** con PencilKit y registro de cómo se sintió.
- **Science Wall:** muro con todos los descubrimientos guardados en el diario.
- **Perfil:** nombre, avatar y estadísticas de la exploradora.
- **Onboarding y splash** animados con frase motivacional.
- **Diseño propio:** tema visual con glassmorphism, tipografía redondeada, animaciones con resorte y retroalimentación háptica.
- Los datos se guardan localmente en el dispositivo (`@AppStorage`), sin cuentas ni servidores.

### Tecnologías

Swift · SwiftUI · Combine · ARKit / SceneKit · AVFoundation · Speech · PencilKit · PhotosUI

### Estructura del código

```
HerLAB/
├── HerLABApp.swift            # Punto de entrada: Splash → Home + Onboarding
├── Core/
│   ├── AllModels.swift        # Modelos, catálogo de misiones y GamificationManager (XP, niveles, progreso)
│   ├── AppConfig.swift        # Tema visual: colores, tipografía, layout y animaciones
│   └── HapticManager.swift    # Retroalimentación háptica
├── UI/
│   ├── App/                   # RootView
│   ├── Splash/                # Pantalla de inicio animada
│   ├── Home/                  # Mapa de misiones, menú lateral, onboarding, Science Wall
│   ├── Mission/               # Misiones 01 y 02, compuertas lógicas, reto de prestigio, captura AR
│   ├── Journal/               # Diario científico (voz, foto, dibujo)
│   ├── Profile/               # Edición de perfil
│   └── Components/            # Componentes reutilizables
└── Assets.xcassets/           # Ícono, ilustraciones de Ada y Adele, ENIAC y compuertas lógicas
```

### Cómo ejecutarlo

Requiere **Xcode 15 o superior** e **iOS 17+**.

1. Crea un proyecto nuevo en Xcode (*iOS App*, interfaz SwiftUI) llamado `HerLAB`.
2. Reemplaza los archivos generados por el contenido de la carpeta `HerLAB/` de este repositorio (código y `Assets.xcassets`).
3. En *Info* del target agrega las descripciones de permisos: cámara (`NSCameraUsageDescription`), micrófono (`NSMicrophoneUsageDescription`), reconocimiento de voz (`NSSpeechRecognitionUsageDescription`) y fotos (`NSPhotoLibraryUsageDescription`).
4. Ejecuta en un iPhone o iPad. La misión de captura AR necesita un dispositivo físico con cámara.

---

## Autora

**Melanie Solis** — Ingeniería Mecatrónica, UDLAP · Capitana de STEM UDLAP · Fundadora de Rising Girls · IEEE Student Member
