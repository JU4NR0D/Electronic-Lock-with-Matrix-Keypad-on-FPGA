# Guía básica de Markdown para estudiantes

Esta guía te ayudará a **escribir documentos claros y bien presentados en Markdown**, el formato más usado en GitHub, GitLab y proyectos académicos de ingeniería.

---

## 1. ¿Qué es Markdown?

Markdown es un lenguaje de marcado ligero que permite escribir texto estructurado **sin usar editores complejos**. Se convierte fácilmente a PDF, HTML o DOCX.

Se usa para:
- README de proyectos
- Reportes técnicos
- Documentación de código
- Informes académicos

---

## 2. Títulos y secciones

Usa `#` para crear títulos. Entre más `#`, menor nivel del título.

```md
# Título principal
## Sección
### Subsección
#### Detalle
```

**Buenas prácticas:**
- Usa un solo `#` para el título del documento
- Mantén una jerarquía clara

---

## 3. Texto básico

```md
**Negrita**
*Cursiva*
~~Tachado~~
```

Resultado:
- **Negrita**
- *Cursiva*
- ~~Tachado~~

---

## 4. Listas

### Listas con viñetas

```md
- Item 1
- Item 2
  - Subitem
```

### Listas numeradas

```md
1. Paso uno
2. Paso dos
3. Paso tres
```

---

## 5. Código (muy importante en ingeniería)

### Código en línea

```md
Usa el comando `idf.py build`
```

### Bloques de código

```md
```python
for i in range(5):
    print(i)
```
```

Puedes cambiar `python` por `verilog`, `vhdl`, `bash`, `c`, etc.

---

## 6. Enlaces

```md
[Google](https://www.google.com)
```

Resultado: [Google](https://www.google.com)

---

## 7. Imágenes

Las imágenes deben estar en una carpeta del repositorio (ej: `images/`).

```md
![Descripción de la imagen](images/diagrama.png)
```

**Recomendaciones:**
- Usa nombres claros
- Siempre agrega descripción

---

## 8. Separadores

```md
---
```

---

## 9. Estructura típica de un README

```md
# Nombre del proyecto

## Descripción

## Objetivos

## Materiales

## Metodología

## Resultados

## Conclusiones
```

---

## 10. Errores comunes

- No cerrar bloques de código
- No dejar líneas en blanco entre secciones
- Usar imágenes sin descripción

---

## 11. Recomendación final

Escribe siempre pensando en que **otra persona debe entender tu trabajo sin preguntarte nada**.

