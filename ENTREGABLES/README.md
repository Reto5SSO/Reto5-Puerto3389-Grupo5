# Entregables

Documentos oficiales del Reto 5 · Grupo 5 (Quantum Wolves) · ContactoPanamá BPO.

| Archivo | Contenido |
| --- | --- |
| [`Entregable_1_Proyecto_Final_Grupo_5 (1).docx`](Entregable_1_Proyecto_Final_Grupo_5%20%281%29.docx) | Entregable 1 |
| [`Matriz_Definitiva_Flujos_Reto5_Puerto3389_FINAL.docx`](Matriz_Definitiva_Flujos_Reto5_Puerto3389_FINAL.docx) | Matriz de flujos (24 flujos), **versión corregida** |
| [`Informe_Reto5_Puerto3389_Corregido.docx`](Informe_Reto5_Puerto3389_Corregido.docx) | Informe técnico (incluye el Anexo D con las capturas) |
| [`Resumen_Ejecutivo_Reto5_Puerto3389.docx`](Resumen_Ejecutivo_Reto5_Puerto3389.docx) | Resumen ejecutivo |
| [`Guion_Defensa_Reto5.docx`](Guion_Defensa_Reto5.docx) | Guion de la defensa oral |
| [`Guion_Video_Demostrativo_Reto5_8-10_minutos.docx`](Guion_Video_Demostrativo_Reto5_8-10_minutos.docx) | Guion del video demostrativo |
| [Video demostración en YouTube](https://www.youtube.com/watch?v=Ka6NjzQlTuw) | Video demostrativo del laboratorio (enlace externo) |
| [`Reto5_Informe_de_Avance (1).docx`](Reto5_Informe_de_Avance%20%281%29.docx) | Informe de avance |
| [`reto-5-puerto-3389.pptx`](reto-5-puerto-3389.pptx) | Presentación |

## Corrección de la matriz

Se corrigió la matriz para que coincida con la topología real: **ATK01** pertenece a VMnet2 y se conectó temporalmente a VMnet3 (`10.10.3.30`) para las auditorías; el **tránsito** entre administración y servidores lo realiza el host anfitrión; y el enrutamiento por SRV-LNX01 con un adaptador adicional queda como **diseño objetivo (mejora pendiente)**. La versión original está en [`referencias/`](referencias/).

## Referencias

| Archivo | Nota |
| --- | --- |
| [`referencias/Matriz_Definitiva_Flujos_Reto5_Puerto3389_ORIGINAL_sin_corregir.docx`](referencias/Matriz_Definitiva_Flujos_Reto5_Puerto3389_ORIGINAL_sin_corregir.docx) | Matriz tal como estaba antes de la corrección |
| [`referencias/Informe_de_Avance_Reto5_original.docx`](referencias/Informe_de_Avance_Reto5_original.docx) | Informe de avance original; su contenido difiere del `Reto5_Informe_de_Avance (1).docx` |
| [`referencias/Indice_Inventario_Proyecto_Final_SSO.docx`](referencias/Indice_Inventario_Proyecto_Final_SSO.docx) | Índice del paquete local previo a esta reorganización (rutas antiguas) |

La guía para replicar el laboratorio está en el [README principal](../README.md).
