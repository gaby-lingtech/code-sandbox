# code-sandbox 🧪

**English**

Welcome to my coding sandbox. This repository is a space for continuous learning, practice, and technical exploration.

Here you will find:
* Practical labs from FreeCodeCamp.
* Guided exercises from GitHub Skills.
* Personal experiments and code snippets.

## Portfolio experiment: exercise log

I built a browser-based exercise log inspired by the bookmark manager from [Idea to Merge with the Copilot App](https://github.com/gaby-lingtech/skills-idea-to-merge-with-the-copilot-app). Each entry links to an exercise and records its tools and technologies, programming languages, and learned skills. A local Ruby server saves entries to `portfolio/exercises.json` and refreshes the portfolio tables in this README. It uses Ruby's standard library and needs no gem installation or external service.

Run it from the repository root:

```bash
ruby portfolio/server.rb
```

Open <http://127.0.0.1:4567>. Adding or deleting an exercise updates the local repository files. To share those changes, commit and push them to GitHub:

```bash
git add README.md portfolio/exercises.json
git commit -m "Update exercise portfolio"
git push
```

The [app source](./portfolio/) is included in this repository.

## Exercise portfolio

<!-- EXERCISES_EN:START -->
| Priority | Exercise | Tools and technologies | Languages | Skills learned |
| --- | --- | --- | --- | --- |
| 1 | [FreeCodeCamp: Travel Weather Planner](https://github.com/gaby-lingtech/code-sandbox/blob/3a2cbb02627319f1dabd383a4932fd6aa4a8c01b/free-code-camp/travel_weather_planner.py) | FreeCodeCamp, Python 3 | Python | Lógica booleana, Condicionales if/elif/else, Elegir transporte según distancia y clima |
| 2 | [Build and test a multi-tier application with GitHub Copilot](https://github.com/gaby-lingtech/skills-build-applications-w-copilot-agent-mode) | GitHub Codespaces, Copilot Agent Mode, npm, GitHub Actions, React, Express, MongoDB/Mongoose | TypeScript, JavaScript, TSX | Arquitectura multicapa, Desarrollo guiado por pruebas, Diseño de APIs REST, Modelado de datos, Integración frontend/backend |
| 3 | [Idea to Merge with the Copilot App](https://github.com/gaby-lingtech/skills-idea-to-merge-with-the-copilot-app) | GitHub Copilot App, GitHub Issues, Ramas y pull requests, GitHub Actions, Astro | TypeScript, JavaScript, HTML, CSS | Convertir una idea en un plan, Colaborar con un agente de programación, Revisar cambios, Completar el flujo de pull request |
<!-- EXERCISES_EN:END -->

---

**Español**

Te doy la bienvenida a mi espacio de pruebas de código. Este repositorio está dedicado al aprendizaje continuo, la práctica y la exploración técnica.

Aquí encontrarás:
* Laboratorios prácticos de FreeCodeCamp.
* Ejercicios guiados de GitHub Skills.
* Experimentos personales y fragmentos de código.

## Experimento de portafolio: bitácora de ejercicios

Creé una bitácora web inspirada en el bookmark manager de [Idea to Merge with the Copilot App](https://github.com/gaby-lingtech/skills-idea-to-merge-with-the-copilot-app). Cada registro enlaza un ejercicio e incluye herramientas y tecnologías, lenguajes de programación y habilidades aprendidas. Un servidor local en Ruby guarda los registros en `portfolio/exercises.json` y actualiza las tablas de este README. Usa la biblioteca estándar de Ruby: no necesita instalar gems ni conectarse a servicios externos.

Para ejecutarla desde la raíz del repositorio:

```bash
ruby portfolio/server.rb
```

Abre <http://127.0.0.1:4567>. Al agregar o eliminar un ejercicio, se actualizan los archivos locales del repositorio. Para compartir esos cambios en GitHub, haz commit y push:

```bash
git add README.md portfolio/exercises.json
git commit -m "Update exercise portfolio"
git push
```

El [código fuente de la aplicación](./portfolio/) está incluido en este repositorio.

## Portafolio de ejercicios

<!-- EXERCISES_ES:START -->
| Prioridad | Ejercicio | Herramientas y tecnologías | Lenguajes | Habilidades aprendidas |
| --- | --- | --- | --- | --- |
| 1 | [FreeCodeCamp: Travel Weather Planner](https://github.com/gaby-lingtech/code-sandbox/blob/3a2cbb02627319f1dabd383a4932fd6aa4a8c01b/free-code-camp/travel_weather_planner.py) | FreeCodeCamp, Python 3 | Python | Lógica booleana, Condicionales if/elif/else, Elegir transporte según distancia y clima |
| 2 | [Build and test a multi-tier application with GitHub Copilot](https://github.com/gaby-lingtech/skills-build-applications-w-copilot-agent-mode) | GitHub Codespaces, Copilot Agent Mode, npm, GitHub Actions, React, Express, MongoDB/Mongoose | TypeScript, JavaScript, TSX | Arquitectura multicapa, Desarrollo guiado por pruebas, Diseño de APIs REST, Modelado de datos, Integración frontend/backend |
| 3 | [Idea to Merge with the Copilot App](https://github.com/gaby-lingtech/skills-idea-to-merge-with-the-copilot-app) | GitHub Copilot App, GitHub Issues, Ramas y pull requests, GitHub Actions, Astro | TypeScript, JavaScript, HTML, CSS | Convertir una idea en un plan, Colaborar con un agente de programación, Revisar cambios, Completar el flujo de pull request |
<!-- EXERCISES_ES:END -->
