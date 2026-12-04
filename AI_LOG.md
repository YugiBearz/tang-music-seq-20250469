# Registro de Asistencia por IA — Sistemas Digitales (ITLA)

**Estudiante:** Urik Camilo Valenzuela Flynn · **Matrícula:** 20250469  
**Asignatura:** Sistemas Digitales con FPGA · Proyecto Final: TangSynth-8 (Secuenciador Musical en FPGA)  

| Fecha | Herramienta | Prompt / Consulta Realizada | Resumen de Acción y Respuesta | Verificación Humana |
| :--- | :--- | :--- | :--- | :--- |
| 2026-12-03 | Antigravity AI | "Definición de arquitectura TangSynth-8 y reutilización de montaje CC14 en Tang Primer 25K" | Diseño modular (sync2ff, debounce, melody_seq, tone_gen, top) reutilizando pines del protoboard y asignando B10 al buzzer pasivo | Revisión de compatibilidad de pines PMOD (Dock F5, G11, A11) y tabla de frecuencias C4–C6 |
| 2026-12-03 | Antigravity AI | "Implementación de sincronizador de dos etapas (sync2ff.v) y antirrebote de 20 ms (debounce.v)" | Creación de sync2ff.v parametrizable sin warnings PROCASSINIT y debounce.v (CNT_MAX=1_000_000 @ 50 MHz) con detector de flanco positivo | Inspección de lógica síncrona y comprobación de polaridad Activo-ALTO/BAJO para switches y pulsadores |
| 2026-12-03 | Antigravity AI | "Diseño de generador de tonos musicales reales a 50 MHz (tone_gen.v)" | Implementación de divisores de semi-periodo para 15 notas temperadas (Do4 261.63 Hz a Do6 1046.50 Hz) + silencio y parámetro SCALE | Cálculo manual de divisores N = 50_000_000 / (2 * f) y verificación de ancho de bus (17 bits) |
| 2026-12-04 | Antigravity AI | "Implementación incremental de melody_seq.v: RAM de 8 notas, modo REC, FSM PLAY y ROM DEMO" | Construcción en 3 etapas: grabación con beep de 150 ms, bucle PLAY con silencio de 30 ms entre notas y melodía DEMO (Super Mario Bros) | Revisión de FSM síncrona, prioridad DEMO > PLAY > REC y análisis sin warnings con Verilator |
| 2026-12-04 | Antigravity AI | "Creación de testbench tb_music.v y automatización de simulación/lint en Makefile" | Verificación de grabación de 3 notas (C4, E4, G4), wrap-around en PLAY, conmutación real de buzzer_out (38 flancos) y modo DEMO | Ejecución local de `make sim` (`PASS 100%`) y `make lint` (0 advertencias en Verilator) |
