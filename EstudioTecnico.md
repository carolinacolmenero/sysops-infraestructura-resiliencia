# Fase 4. Hibridación Cloud: El Salto a DevOps (Nube vs. Local)

Para proteger la información de la empresa frente a cualquier imprevisto, desde un fallo eléctrico o un robo en la oficina hasta un ataque de *ransomware* que bloquee toda la red, no basta con guardar las copias en un disco dentro del mismo edificio. En este apartado se analiza por qué es necesario llevar una copia a la nube, qué inconvenientes implica y cómo combinar ambos sistemas para lograr una protección real sin perder velocidad en el día a día.

## 1. Ventajas de llevar las copias a la nube

Sacar una copia de seguridad fuera de la oficina hacia servidores en la nube soluciona de raíz los problemas físicos de nuestras instalaciones:

* **Acceso desde cualquier lugar y redundancia geográfica:** Los proveedores *cloud* no guardan los datos en un único sitio, sino que los replican automáticamente en distintos centros de datos separados por cientos de kilómetros. Si ocurre un desastre en nuestra oficina, los datos siguen intactos y podemos acceder a ellos desde cualquier otro lugar con conexión a internet.
* **Crecimiento inmediato sin comprar más hardware:** Si el volumen de información de la empresa aumenta, basta con ampliar el espacio contratado con un par de clics. Nos ahorramos tener que comprar nuevos discos duros, ampliar servidores o gestionar cintas físicas, pagando únicamente por el almacenamiento que realmente usamos cada mes.
* **Protección frente a desastres físicos y ciberataques:** Al estar fuera del edificio, las copias quedan a salvo de incendios, inundaciones o robos. Además, si activamos opciones de almacenamiento inmutable (que impiden borrar o modificar los archivos durante un tiempo fijado), aunque un *ransomware* infecte toda la red de la oficina, no podrá cifrar ni destruir los respaldos de la nube.

## 2. Problemas y desafíos de la nube

Aunque la nube aporta mucha seguridad, depender exclusivamente de ella tiene sus desventajas y riesgos que conviene tener muy claros antes de implantarla:

* **Costes ocultos al descargar los datos (*egress fees*):** Subir información a la nube suele ser barato o incluso gratuito, pero el problema llega cuando ocurre un desastre y hay que descargarla de golpe. Muchos proveedores cobran comisiones elevadas por cada gigabyte que sale de sus servidores, lo que puede suponer una factura inesperada muy alta en el peor momento.
* **Dependencia total de la conexión a internet:** La velocidad a la que hacemos las copias cada noche —y, sobre todo, el tiempo que tardaremos en recuperarlas— depende al 100 % del ancho de banda de nuestra fibra óptica. Si la línea falla o se satura, los respaldos se quedan a medias o ralentizan el trabajo diario de la plantilla.
* **Privacidad y cumplimiento del RGPD:** Al guardar datos personales de clientes o trabajadores en servidores externos, la ley exige garantías estrictas. Debemos asegurarnos de que el proveedor aloje los datos dentro de la Unión Europea y que toda la información viaje y se guarde cifrada con claves que solo controle nuestra empresa.

## 3. El dilema Local vs. Nube: ¿Con cuál nos quedamos?

En realidad, no se trata de elegir uno u otro, porque cada sistema resuelve un problema distinto. La clave está en entender cómo se comportan en cada escenario:

| Aspecto clave | Copia Local (NAS / Servidor interno) | Copia en la Nube (Cloud) |
| :--- | :--- | :--- |
| **Velocidad al restaurar** | Muy rápida (a máxima velocidad por cable de red). | Lenta (depende de la velocidad de internet). |
| **Si hay un incendio o robo** | Se pierde todo junto con los equipos. | Totalmente a salvo en otra ubicación. |
| **Frente a un ataque ransomware** | Vulnerable si el virus salta por la red interna. | Muy segura si se configura como inmutable. |
| **Coste de recuperar datos** | Gratis (no hay tráfico externo). | Puede ser caro por las tarifas de descarga. |
| **Para qué es ideal** | Arreglar fallos rápidos del día a día. | Sobrevivir a una catástrofe grave. |

### ¿Por qué necesitamos los dos sistemas?

1. **Por qué mantener una copia en la oficina:** En la mayoría de los casos reales, como cuando alguien borra una carpeta por error o se estropea un servidor concreto, lo que importa es volver a trabajar cuanto antes. Recuperar varios terabytes desde un NAS local por la red interna lleva apenas unos minutos. Hacer eso mismo descargando los datos desde internet nos tendría paralizados durante días y nos costaría mucho dinero.
2. **Por qué enviar otra copia a la nube:** La nube es nuestro seguro de vida por si ocurre lo peor: un incendio en la sede o un ataque informático que cifre todos los equipos locales. Programando una copia automática cada noche hacia la nube con bloqueo inmutable, nos aseguramos de que, pase lo que pase en la oficina, la empresa podrá reconstruir su información y seguir adelante.

> **En definitiva**, la mejor decisión técnica es apostar por un **modelo híbrido** (siguiendo la conocida **regla de backup 3-2-1**): tener una primera copia en un servidor local dentro de la oficina para restauraciones inmediatas en el día a día, y replicar automáticamente una segunda copia cifrada e inmutable en un proveedor *cloud* europeo para garantizar que ningún desastre físico o ciberataque ponga en riesgo la supervivencia del negocio.