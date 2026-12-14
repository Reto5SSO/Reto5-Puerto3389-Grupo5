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
La matriz oficial refleja la topología de trabajo del laboratorio: **ATK01** pertenece a VMnet2 (red de usuarios), **jump01** a VMnet4 (red de administración), mientras que **SRV-LNX01** y **DC01** permanecen en VMnet3 (red de servidores). Los flujos administrativos documentados y validados utilizan SSH con llave hacia SRV-LNX01 y RDP hacia DC01 mediante jump01. El proxy alojado en SRV-LNX01 es una vía contemplada en el diseño y no debe confundirse con esos mecanismos ya validados.

La guía para replicar el laboratorio está en el [README principal](../README.md).
