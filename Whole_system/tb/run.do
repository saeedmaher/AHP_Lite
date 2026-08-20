vlib work
vlog Master.v master_tb.sv 
vsim -voptargs=+acc work.Master_tb
add wave *
run -all