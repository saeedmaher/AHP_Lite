vlib work
vlog -f src_files.list 
vsim -voptargs=+acc work.AHB_tb_wrap
do wave_wrap.do
run -all