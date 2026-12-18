# Aviso Legal y Descargo de Responsabilidad

**Epson Reset — Adjustment Program**  
Proyecto de la comunidad · No oficial · Uso bajo su propio riesgo

---

## 1. Naturaleza del software

Este repositorio distribuye y documenta una herramienta de servicio técnico conocida como **Epson Adjustment Program** (AdjProg), originalmente destinada a técnicos autorizados de Epson.

- **No es un producto oficial de Seiko Epson Corporation** ni de ninguna de sus filiales.
- No existe relación, patrocinio, aprobación ni afiliación entre los mantenedores de este repositorio y Epson.
- El binario principal (`AdjProg.exe` / `AdjProg_Win10_x64ready.exe`) y sus bibliotecas asociadas son software de terceros de origen no oficial, redistribuido únicamente con fines de documentación, soporte técnico comunitario y uso personal legítimo sobre equipos de los que el usuario es propietario.

Los scripts, instaladores, paneles, documentación y utilidades de diagnóstico incluidos en este repositorio (Doctor USB, panel moderno, scripts de verificación, etc.) son obra de los colaboradores del proyecto y se ofrecen bajo los términos que se indiquen en cada archivo o en el repositorio.

---

## 2. Propósito y limitaciones

La función principal de la herramienta es **reiniciar el contador lógico de la almohadilla de tinta residual** (*Waste Ink Pad Counter*) almacenado en la EEPROM de determinados modelos EcoTank.

**Importante:**

- El programa **no reemplaza ni limpia la almohadilla física**. Solo modifica el valor del contador de software.
- Si la almohadilla está saturada o existe derrame de tinta, el reseteo del contador **no elimina el riesgo de daño físico** a la impresora ni de manchas. En esos casos se recomienda el reemplazo físico de la almohadilla o la instalación de un sistema de desfogue externo por un técnico cualificado.
- El uso incorrecto del modelo, la interrupción del proceso (corte de corriente, desconexión USB, cierre forzado) o la ejecución sobre un puerto incorrecto pueden provocar errores de comunicación, corrupción de datos de la EEPROM o, en casos extremos, dejar la impresora inutilizable.

---

## 3. Riesgos y responsabilidades del usuario

Al descargar, instalar o utilizar este software, usted reconoce y acepta que:

1. **Actúa bajo su propia responsabilidad.** Los mantenedores del repositorio no se hacen responsables de ningún daño, pérdida de datos, avería de hardware, pérdida de garantía del fabricante, ni de cualquier consecuencia directa o indirecta derivada del uso de esta herramienta.
2. **Puede anular la garantía** de su impresora. Epson y la mayoría de fabricantes consideran el acceso no autorizado a herramientas de servicio y la modificación de contadores internos como motivo de pérdida de garantía.
3. **Existe riesgo de malware** en cualquier copia no firmada digitalmente con un certificado de confianza. Se recomienda verificar los hashes publicados en las releases oficiales de este repositorio y escanear los archivos con un antivirus actualizado antes de ejecutarlos.
4. **Debe utilizar siempre conexión USB directa** (preferiblemente USB 2.0), con privilegios de administrador, y seguir estrictamente las instrucciones de apagado/encendido indicadas en la documentación.
5. **No debe utilizar la herramienta en impresoras que no sean de su propiedad** ni en entornos corporativos o de terceros sin autorización expresa.

---

## 4. Modelos soportados

Esta distribución está orientada exclusivamente a los siguientes modelos (o variantes regionales equivalentes claramente identificadas):

- Epson EcoTank L1210
- Epson EcoTank L3210
- Epson EcoTank L3250
- Epson EcoTank L3251
- Epson EcoTank L3260
- Epson EcoTank L5290 (versión RAW)

El uso en cualquier otro modelo puede producir errores de comunicación o resultados impredecibles. Es responsabilidad del usuario verificar el modelo exacto de su equipo antes de proceder.

---

## 5. Sin garantías

ESTE SOFTWARE SE PROPORCIONA «TAL CUAL» (*AS IS*), SIN GARANTÍAS DE NINGÚN TIPO, EXPRESAS O IMPLÍCITAS, INCLUIDAS, ENTRE OTRAS, LAS GARANTÍAS DE COMERCIABILIDAD, IDONEIDAD PARA UN PROPÓSITO PARTICULAR Y NO INFRACCIÓN.

EN NINGÚN CASO LOS AUTORES, COLABORADORES O MANTENEDORES DEL REPOSITORIO SERÁN RESPONSABLES POR DAÑOS DIRECTOS, INDIRECTOS, INCIDENTALES, ESPECIALES, EJEMPLARES O CONSECUENTES (INCLUIDOS, ENTRE OTROS, LA PÉRDIDA DE USO, DATOS O BENEFICIOS, O LA INTERRUPCIÓN DEL NEGOCIO) QUE SURJAN DE CUALQUIER FORMA DEL USO DE ESTE SOFTWARE, INCLUSO SI SE HA ADVERTIDO DE LA POSIBILIDAD DE TALES DAÑOS.

---

## 6. Recomendaciones de uso seguro

- Realice siempre una copia de seguridad de su instalación actual antes de actualizar.
- Ejecute el diagnóstico USB (`Doctor-USB`) antes de cualquier intento de reseteo.
- Utilice cable USB de datos de buena calidad, corto y conectado directamente a un puerto USB 2.0 del ordenador.
- No interrumpa el proceso una vez iniciado el *Initialize*.
- Tras el reseteo, apague la impresora completamente (botón de encendido) el tiempo indicado y vuelva a encenderla.
- Si la almohadilla presenta signos de saturación, priorice el reemplazo físico antes de depender únicamente del reseteo del contador.

---

## 7. Contacto y reportes

Para reportar problemas, sugerencias o errores relacionados con la documentación y las utilidades de este repositorio, utilice la sección de **Issues** de GitHub.
No se ofrece soporte oficial de Epson a través de este canal.

Para vulnerabilidades de seguridad de la *capa* del proyecto, ver [SECURITY.md](../SECURITY.md).

---

**Última actualización:** diciembre 2026  
**Proyecto:** [ricker72/Epson-Adjustment-Program](https://github.com/ricker72/Epson-Adjustment-Program)

Al utilizar este software usted confirma que ha leído, comprendido y aceptado este aviso en su totalidad.
