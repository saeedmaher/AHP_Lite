vlib work
vlog -f src_files.list 
vsim -voptargs=+acc work.AHB_tb_incr
do wave_incr.do
run -all