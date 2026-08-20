vlib work
vlog -f src_files.list 
vsim -voptargs=+acc work.AHB_tb_read_write_single
do wave_single.do
run -all