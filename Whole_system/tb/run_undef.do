vlib work
vlog -f src_files.list 
vsim -voptargs=+acc work.AHB_tb_undef
do wave_undef.do
run -all