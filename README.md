# Simulación BER de M-ASK, M-PSK y M-QAM en canal AWGN

Código y resultados de simulación del trabajo de Comunicaciones Digitales
(Universidad Distrital Francisco José de Caldas): BER simulada frente a
P_b(E_b/N_0) teórica para M-ASK, M-PSK y M-QAM con M = 4, 8 y 16 (9 configuraciones).

## Ejecución

Requiere MATLAB con Communications Toolbox (probado en R2026b); el modelo usa Simulink.

```
matlab -batch "run('src/main.m')"
```

Con `forzar = false` (en `src/main.m`) se reutilizan los resultados guardados en
`results/`. Con `forzar = true` se repite la simulación Monte Carlo (`rng(2026)`) y la
validación en Simulink.

## Contenido

| Archivo | Descripción |
|---|---|
| `src/main.m` | Ejecuta las 9 configuraciones, la tabla resumen y la validación en Simulink |
| `src/montecarlo_ber.m` | Simulación Monte Carlo: modulación, ruido AWGN, detección y conteo de errores |
| `src/constelacion.m` | Constelaciones normalizadas a energía promedio 1 |
| `src/gray_map.m` | Mapeo Gray definido a mano |
| `src/detector_md.m` | Detector de mínima distancia euclidiana |
| `src/teoria_pb.m` | P_b teórica (aproximación con mapeo Gray) |
| `src/ebn0_requerido.m` | E_b/N_0 necesario para una BER dada |
| `src/tabla_resumen.m` | Tabla de los 9 casos (R_s, BW, eficiencia, d_min, E_b/N_0 a 10⁻⁴) |
| `src/crear_modelo_simulink.m` | Crea y corre el modelo de Simulink (M = 16) |
| `src/modelo_tablero.slx` | Modelo de Simulink: fuente → MOD → AWGN → DEMOD → BER → Display |
| `results/ber_results.mat` | BER simulada por punto de E_b/N_0 (errores y bits) |
| `results/tabla_resumen.csv` | E_b/N_0 teórico y simulado a BER = 10⁻⁴ en los 9 casos |
| `results/tabla_simulink.csv` | Simulink frente al script y la teoría |

## Parámetros

- Energía promedio de símbolo 1, E_b = 1/k, σ² = N_0/2 por dimensión.
- Por punto: bloques de 10⁵ símbolos hasta 200 errores de bit o 10⁷ bits; se detiene por debajo de BER = 10⁻⁶.
- E_b/N_0 de 0 a 24 dB en pasos de 0.5 dB.
