# Origen de los datos de los senderos

- **Trazados:** © colaboradores de [OpenStreetMap](https://www.openstreetmap.org/copyright), licencia ODbL.
  Obtenidos con la API Overpass el 29/12/2026.
- **Altitud:** API de elevación de [Open-Meteo](https://open-meteo.com/) (modelo Copernicus de 90 m).
  Es aproximada y suele quedar por debajo de la altura real en las cumbres.
- **Duración y dificultad:** estimaciones del equipo.

Ningún trazado está verificado en campo.

| Archivo | Recorrido | Vías de OpenStreetMap |
|---|---|---|
| `limpiopungo.geojson` | "vuelta a la laguna" (abierto: falta un tramo de unos 470 m) | 148010603, 465034730, 465034731 |
| `pasochoa.geojson` | "Ruta al Pasochoa", lado norte, solo ida | 363780387, 363780391, 1075545948, 1075545950, 81524532, 1075545949, 363780389, 118398960, 118398959 |
| `rucu_pichincha.geojson` | Cruz Loma a la cumbre, solo ida, sin el Paso de la Muerte | principalmente "Sendero Cumbre Rucu Pichincha" y "Arenal Subida" |
| `chaupitena.geojson` | Iglesia El Señor del Jardín a calle Imbabura, por calles del barrio | calles Cacha, N26D, Av. Huancavilcas y Azuay |
| `chaquinan.geojson` | El Chaquiñán, tramo Tumbaco – Cumbayá, solo ida | "El Chaquiñán" y "Puente del Chaquiñán" |
| `ilalo.geojson` | Cumbre del Ilaló desde el suroeste, solo ida | "camino a la Cruz del Ilaló" y senderos sin nombre |
| `ruminahui.geojson` | Laguna de Limpiopungo a la base de la cumbre central, sin escalada | "vuelta a la laguna" y "Ruta al Rumiñahui Central" |

Para agregar un sendero: guardar el `.geojson` en esta carpeta y añadirlo a la lista de
`lib/data/datasources/assets/sendero_asset_datasource.dart`.

El formato que lee la app está en `lib/data/services/geo_format_service.dart`.
