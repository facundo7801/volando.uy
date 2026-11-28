# Ejecutar Volando.uy en Windows

Desde la carpeta que contiene el `pom.xml` principal, ejecutá en PowerShell

```powershell
.\iniciar.bat
```

El comando compila con Maven, ejecuta las pruebas, genera el JAR de ServidorCentral y despliega los dos WAR en Tomcat. Mantené la consola abierta. Cuando Tomcat informe que terminó el arranque, abrí [ServidorWeb](http://localhost:8080/ServidorWeb/) o [ServidorMobile](http://localhost:8080/ServidorMobile/).

## Preparar otra computadora desde cero

1. Copiá o extraé el proyecto completo en una carpeta donde puedas escribir. La compilación parte del código fuente de los tres módulos. Podés usar una ruta con espacios.
2. Instalá un **JDK 17** y **Apache Maven 3.9.x**. Configurá `JAVA_HOME` con la carpeta del JDK que contiene `bin\javac.exe` y agregá el directorio `bin` de Maven al `PATH`. También podés indicar la carpeta de Maven con `MAVEN_HOME`.
3. Para verificar las herramientas en una consola nueva, ejecutá `& "$env:JAVA_HOME\bin\javac.exe" -version` y `mvn.cmd -version`. Si configuraste solo `MAVEN_HOME`, usá `& "$env:MAVEN_HOME\bin\mvn.cmd" -version`. En el equipo del curso el lanzador también reconoce las instalaciones de Java y Maven bajo `D:\Fing\TProg`.
4. Dejá libres los puertos locales **8080** (Tomcat), **9130** (SOAP) y **8005** (apagado de Tomcat). En la primera compilación Maven necesita acceso a sus repositorios para descargar las dependencias que falten. Si existe `runtime\m2`, el script usa esa caché.
5. Ejecutá `.\iniciar.bat`. Para el primer arranque, el lanzador descarga la distribución binaria de Tomcat **10.1.62**, verifica el SHA-512 publicado por Apache y la extrae bajo `runtime`. Los siguientes arranques reutilizan la instalación.

Si ya tenés Tomcat 10.1, podés configurar `CATALINA_HOME` con la ruta de su distribución binaria antes de arrancar. Otra opción es dejar un ZIP binario oficial `apache-tomcat-10.1.X.zip` junto a `iniciar.bat` o en la carpeta superior. El ZIP de fuentes que termina en `-src.zip` sirve para construir Tomcat y el lanzador lo omite. La configuración y las aplicaciones de este proyecto quedan en su propia carpeta `runtime\volando-<versión>` o `runtime\volando-externo`.

## Primer ingreso

1. Abrí cualquiera de los dos sitios y pulsá **Cargar datos de ejemplo** en la pantalla de ingreso. Ambos consultan el mismo ServidorCentral. Podés repetir la carga después de que termine.
2. Para ingresar como cliente en web o mobile, usá **anarod87** con la contraseña **bgt5nhy6**. En la web también podés ingresar como aerolínea con **aerolineas** y **zaq1xsw2**, o elegir **Ingresar como visitante**.
3. Desde el inicio, elegí **Leer más** en una ruta y después **Listar vuelos**. Las cuentas de ejemplo provienen de `ServidorCentral/src/data/java/uy/edu/fing/volandouy/datos/2024Usuarios.csv`.

Los cambios y los datos de ejemplo viven en memoria. Después de reiniciar ServidorCentral, volvé a cargar los ejemplos. Ambos sitios están configurados para el navegador de la computadora que ejecuta Tomcat. Los estilos de Bootstrap y algunos íconos se descargan desde Internet.

## Abrir la interfaz Swing junto con web y mobile

Por defecto, `.\iniciar.bat` arranca ServidorCentral sin mostrar la ventana de administración. Si web y mobile ya están corriendo, abrí PowerShell en otra ventana y detené la instancia actual. En este equipo podés usar estos comandos:

```powershell
cd "D:\Documentos\CV 2026\volando.uy-main\volando.uy-main"
.\iniciar.bat -Detener
```

Esperá a que termine el apagado. Desde la misma carpeta, arrancá los tres componentes con los paquetes ya compilados:

```powershell
.\iniciar.bat -SinCompilar -ConVentana
```

Si es la primera ejecución y todavía no compilaste el proyecto, usá `.\iniciar.bat -ConVentana`. Cuando se abra Swing, pulsá **Cargar datos** si querés usar los ejemplos. La carga también queda disponible para web y mobile.

Dejá abierta la ventana de Swing mientras usás los sitios. Si la cerrás, se apaga ServidorCentral y ambos sitios pierden el acceso a sus datos, aunque Tomcat siga corriendo. Para apagar todo, ejecutá `.\iniciar.bat -Detener` desde otra consola.

## Compilar, reiniciar y detener

| Acción | Comando desde la raíz, en PowerShell |
| --- | --- |
| Compilar, probar, desplegar y arrancar | `.\iniciar.bat` |
| Solo compilar y probar los tres módulos | `.\Generar\generar-todos.bat` |
| Compilar un módulo | `.\Generar\generar-servidor-web.bat`, `.\Generar\generar-servidor-mobile.bat` o `.\Generar\generar-servidor-central.bat` |
| Desplegar y arrancar con los últimos paquetes compilados | `.\iniciar.bat -SinCompilar` |
| Arrancar también la interfaz Swing del servidor central | `.\iniciar.bat -ConVentana` |
| Apagar Tomcat y ServidorCentral desde otra consola | `.\iniciar.bat -Detener` |

Para desplegar cambios con el sistema en uso, detenelo, esperá a que termine la consola del servidor y ejecutá de nuevo `.\iniciar.bat`. Usá la misma configuración de Tomcat al arrancar y detener.

Maven genera `ServidorCentral/target/ServidorCentral-0.0.1-SNAPSHOT-jar-with-dependencies.jar`, `ServidorWeb/target/ServidorWeb.war` y `ServidorMobile/target/ServidorMobile.war`. El lanzador copia los WAR a `webapps` de la instancia del proyecto y ejecuta el JAR por separado.

## Si el arranque falla

- **Puerto ocupado.** Ejecutá `Get-NetTCPConnection -State Listen | Where-Object LocalPort -in 8005,8080,9130`. Si es una instancia previa de este proyecto, detenela con el comando de la tabla.
- **Error de Maven.** Revisá el primer bloque `[ERROR]` de la consola. Los resultados de las pruebas de ServidorCentral quedan en `ServidorCentral/target/surefire-reports`.
- **Error en el servidor central.** Consultá `logs/central.err.log` y `logs/central.out.log` en la instancia de Tomcat del proyecto. Con el backend activo, [el WSDL de login](http://localhost:9130/LoginService?wsdl) debe devolver XML.
- **Error en una página.** Revisá los archivos `catalina.*.log` y `localhost.*.log` en el mismo directorio de logs. Entrá por las direcciones completas de los dos sitios indicadas arriba.
