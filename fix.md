# Correcciones y verificación del despliegue

Validado en Windows con OpenJDK 17.0.9, Maven 3.9.9 y la distribución binaria oficial de Apache Tomcat 10.1.62.

## Compilación y arranque

- `iniciar.bat` ahora ejecuta el ciclo completo desde la raíz del proyecto. Toma de los scripts Linux la compilación `clean package` y el despliegue de ambos WAR con sus nombres originales. En Windows, el reactor Maven construye los tres módulos en una sola ejecución. Un fallo de Maven interrumpe el despliegue.
- El lanzador acepta `-SinCompilar`, `-ConVentana` y `-Detener`, y devuelve el código de salida a la consola. Conservé los cuatro BAT de `Generar` como puntos de entrada para compilaciones independientes.
- Ajusté la selección de herramientas para dar prioridad al JDK configurado o disponible en el PATH y admitir Maven mediante `MAVEN_HOME`. Se conserva la instalación del curso como alternativa en este equipo.
- El despliegue predeterminado usa el binario oficial de Tomcat. También admite una distribución instalada mediante `CATALINA_HOME` y conserva el soporte para ZIP locales. La instancia tiene su propio directorio de configuración, aplicaciones y logs bajo `runtime`.
- Añadí el control del puerto de apagado además de los de HTTP y SOAP. Una instancia recién creada recibe su propia clave de apagado. Al detener Tomcat, el lanzador también cierra el proceso de ServidorCentral que abrió.
- ServidorCentral puede publicar SOAP sin crear un JFrame. Ese modo permite levantar los dos sitios sin abrir el escritorio Swing. El JAR conserva su interfaz gráfica al ejecutarlo directamente. La salida y los errores del backend quedan en `logs/central.out.log` y `logs/central.err.log`.

## Web, mobile y datos de ejemplo

- La raíz de cada aplicación abre el servlet de ingreso directamente. La entrada HTML alternativa usa una URL relativa y las imágenes de las vistas usan el contexto de la aplicación. El buscador codifica el texto ingresado al armar su URL.
- El login mobile ahora llama a `getSessionMobile`. Antes llamaba al login web y asignaba el rol de cliente incluso a una aerolínea con credenciales válidas.
- Agregué **Cargar datos de ejemplo** a ambas pantallas de ingreso. Quité el JavaScript que intentaba desactivar un botón inexistente mediante `localStorage`. El estado de carga ahora pertenece al backend y se reinicia junto con los datos.
- Swing y SOAP comparten una única rutina de carga que también importa seguidores y seguidos. Las solicitudes simultáneas se serializan y una carga completada se puede repetir sin duplicar los datos. Los sitios confirman el éxito en pantalla y propagan los fallos de carga como errores del servidor.

## Qué se probó

| Verificación | Resultado observado |
| --- | --- |
| Compilación limpia del reactor | `BUILD SUCCESS`. ServidorCentral ejecutó 126 pruebas, con 0 fallos, 0 errores y 0 omitidas. |
| Despliegue desde cero de la instancia oficial | Se descargó y verificó Tomcat, se creó su configuración y arrancaron ambos contextos. El SHA-256 de cada WAR desplegado coincidió con el del WAR de Maven. |
| Compilación de vistas | Jasper compiló las 24 JSP de web y las 11 de mobile con 0 errores. |
| Backend | Los diez servicios publicaron sus WSDL en el puerto 9130. |
| Web y mobile | Se comprobó el formulario de ingreso, el rechazo de una clave incorrecta, el ingreso de un cliente, la portada con datos, la búsqueda, el detalle de ruta, la lista y el detalle de vuelo, una imagen PNG y la vuelta al login al cerrar sesión. |
| Roles y páginas web | La misma cuenta de aerolínea ingresó en web y fue rechazada en mobile. Web mostró la lista de usuarios, la lista de paquetes, el formulario de compra y el de modificación del perfil. |
| Ciclo de operación | Se ejecutó `-Detener`, se reinició con `-SinCompilar` y se enviaron solicitudes de carga simultáneas desde los dos sitios. Ambos confirmaron la carga y permitieron iniciar sesión. |

La verificación funcional cubrió los recorridos de la tabla. Las operaciones de escritura de todos los casos de negocio, como completar una compra o emitir una tarjeta de embarque, quedan fuera de esa prueba de extremo a extremo.
