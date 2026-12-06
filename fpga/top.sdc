create_clock -name sys_clk -period 20.000 -waveform {0 10} [get_ports {sys_clk}]
set_false_path -from [get_ports {btn_rst_n btn_rec sw_play sw_demo sw_note[*]}]
set_false_path -to [get_ports {led_note[*] led_count[*] led_beat buzzer_out}]
