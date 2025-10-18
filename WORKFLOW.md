
# 🧭 Guía de trabajo en equipo — Proyecto Flutter

Esta guía define el flujo de trabajo estándar para colaborar en este repositorio.  
Sigue estos pasos para mantener el código ordenado, sincronizado y sin conflictos.

---

## 🚀 1. Antes de comenzar a trabajar
Siempre asegúrate de tener el código más reciente desde la rama principal:

```bash
git checkout main
git pull origin main
```

---

## 🌱 2. Crear una nueva rama para tu tarea
Cada nueva funcionalidad o corrección debe desarrollarse en una rama separada.

```bash
git checkout -b feature/nombre-de-tu-tarea
```

**Ejemplos:**
- `feature/pantalla-login`
- `fix/error-validacion`
- `update/ui-home`

> 💡 **Nunca trabajes directamente sobre `main`.**

---

## 💻 3. Realizar cambios y guardarlos
Una vez realizados los cambios:

```bash
git add .
git commit -m "Descripción corta de los cambios"
```

**Ejemplo:**
```bash
git commit -m "Agrega validación en formulario de registro"
```

> ✍️ Mantén los mensajes de commit claros y específicos.  

---

## ☁️ 4. Subir tu rama al repositorio remoto

```bash
git push -u origin feature/nombre-de-tu-tarea
```

Esto envía tus cambios a GitHub y deja la rama lista para revisión.

---

## 🔀 5. Crear un Pull Request (PR)

1. Entra al repositorio en GitHub.  
2. Haz clic en **“Compare & pull request”**.  
3. Describe brevemente los cambios realizados y su propósito.  
4. Asigna revisores si aplica.  
5. Envía el PR hacia la rama **`main`**.

> 🧩 Los PR permiten revisar el código antes de integrarlo al proyecto principal.

---

## 🧱 6. Revisión y aprobación

- Otro colaborador debe revisar el Pull Request antes del merge.  
- Si hay observaciones, realiza los ajustes en la **misma rama** y vuelve a hacer `git push`.  
- Una vez aprobado, se realiza el **merge** hacia `main`.

---

## 🔄 7. Actualizar tu entorno después del merge

Cuando se haya completado el merge:

```bash
git checkout main
git pull origin main
```

Así tu entorno local queda sincronizado con el repositorio remoto.

---

## 🧹 8. Eliminar ramas locales integradas (opcional)

Mantén tu entorno limpio:

```bash
git branch -d feature/nombre-de-tu-tarea
```

---

## 🏷️ 9. Nomenclatura de ramas recomendada

| Tipo de cambio         | Prefijo   | Ejemplo                        |
|------------------------|-----------|---------------------------------|
| Nueva funcionalidad    | `feature/` | `feature/pantalla-login`        |
| Corrección de error    | `fix/`     | `fix/error-validacion`          |
| Actualización menor    | `update/`  | `update/ui-home`                |
| Pruebas o experimentos | `test/`    | `test/api-nueva`                |

---

## 💡 Consejos finales

- 🕓 **Haz `git pull`** antes de comenzar a trabajar cada día.  
- 🧠 **Haz commits pequeños y descriptivos.**  
- 🤝 **No hagas push directo a `main`.**  
- 🧩 **Usa ramas por tarea o módulo.**  
- 🚧 Si hay conflictos, consulta antes de resolverlos manualmente.  
- 📄 Mantén este flujo en mente:  
  `pull → branch → add → commit → push → PR → merge → pull`

---

✍️ **Última actualización:** Octubre 2025  
👨‍💻 Proyecto mantenido por: *Equipo de desarrollo Proyecto-DAMN-7CV3*
