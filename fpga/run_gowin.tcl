set_device -name GW5A-25A GW5A-LV25MG121NC1/I0
add_file ../src/sync2ff.v
add_file ../src/debounce.v
add_file ../src/tone_gen.v
add_file ../src/melody_seq.v
add_file ../src/tang_music_top.v
add_file top.cst
add_file top.sdc
set_option -top_module tang_music_top
set_option -output_base_name tang_music_top
set_option -verilog_std sysv2017
set_option -use_cpu_as_gpio 1
set_option -use_sspi_as_gpio 1
set_option -use_ready_as_gpio 1
set_option -use_done_as_gpio 1
run syn
run pnr
