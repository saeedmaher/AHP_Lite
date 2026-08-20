vlib work
vlog -f src_files.list 
vsim -voptargs=+acc work.AHB_tb_busy
do wave_busy.do
run -all