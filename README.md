# Proyecto Final — TangSynth-8: Secuenciador Musical en FPGA

**Estudiante:** Urik Camilo Valenzuela Flynn · **Matrícula:** 20250469  
**Asignatura:** Sistemas Digitales con FPGA (ITLA)  
**Tarjeta:** Sipeed Tang Primer 25K (Gowin GW5A-LV25MG121)

---

## Descripción
Secuenciador musical programable de 8 notas con generador de frecuencias reales (261.6 Hz – 1046.5 Hz) desde el reloj maestro de 50 MHz y melodía DEMO integrada (*Super Mario Bros*).

### Controles y Pines (Mismo montaje del protoboard)

| Señal | Pin FPGA | Conector | Función |
| :--- | :---: | :---: | :--- |
| `sys_clk` | `E2` | Interno | Reloj 50 MHz |
| `btn_rst_n` | `G5` | Dock F5 | Reset / Limpiar canción (a GND) |
| `btn_rec` | `F5` | Dock F5 | Grabar nota actual (con antirebote 20 ms) |
| `sw_play` | `H8` | Dock F5 | `OFF` = Grabar (`REC`) / `ON` = Reproducir (`PLAY`) |
| `sw_demo` | `H7` | Dock F5 | `ON` = Melodía DEMO automática |
| `sw_note[3:0]` | `C11, B11, D11, G11` | Dock G11 | Selector de nota (`0`=Silencio, `1..15`=Do4..Do6) |
| `led_note[3:0]` | `A11, E11, K11, L5` | Dock A11 | LEDs verdes: nota activa |
| `led_count[2:0]` | `E10, L11, A10` | Dock A11 | LEDs rojos: notas grabadas / paso actual |
| `led_beat` | `C10` | Dock G11 | LED azul: pulso de tempo |
| **`buzzer_out`** | **`B10`** | Dock G11 | **Pin `+` del Buzzer Pasivo** (`-` a GND) |

### Tabla de Notas Musicales (`sw_note[3:0]`)
* `0000` (0): Silencio
* `0001` (1): **Do4** (261.6 Hz) · `0010` (2): **Re4** · `0011` (3): **Mi4** · `0100` (4): **Fa4**
* `0101` (5): **Sol4** (392.0 Hz) · `0110` (6): **La4** (440.0 Hz) · `0111` (7): **Si4**
* `1000` (8): **Do5** (523.2 Hz) · `1001` (9): **Re5** · `1010` (10): **Mi5** · `1011` (11): **Fa5**
* `1100` (12): **Sol5** · `1101` (13): **La5** · `1110` (14): **Si5** · `1111` (15): **Do6** (1046.5 Hz)

---

## Estado de Avance
- [x] Estructura inicial del proyecto, mapa de pines y tabla musical
- [x] Módulos de acondicionamiento (`sync2ff.v`, `debounce.v`) y generador de tonos (`tone_gen.v`)
- [x] Secuenciador `melody_seq.v` (RAM 8 notas, FSM `REC`/`PLAY`, ROM `DEMO`)
- [x] Testbench (`tb_music.v`), simulación `iverilog` y linter `verilator`
- [x] Integración física (`tang_music_top.v`), restricciones Gowin (`.cst`, `.sdc`) y bitstream `.fs`
- [ ] Bitácora `AI_LOG.md` y tabla final de commits

### Guía de Conexión Física (DIP Switches y Buzzer Pasivo)
- **Entradas Activo-ALTO (`PULL_MODE=DOWN`, conectar a `3.3V`):** `sw_note[3:0]`, `sw_play` (`H8`), `sw_demo` (`H7`) y `btn_rec` (`F5`). Si usas DIP switch en `F5`, pásalo a `ON` (`0→1`) para grabar una nota y regrésalo a `OFF`.
- **Reset Activo-BAJO (`PULL_MODE=UP`, conectar a `GND`):** `btn_rst_n` (`G5`). Si se deja desconectado, la FPGA permanece en operación normal (`rst = 0`).
- **Audio:** Conectar un **buzzer pasivo** entre `B10` (`+`) y `GND` (`-`). No usar buzzer activo.
