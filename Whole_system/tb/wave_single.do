onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {Control signals}
add wave -noupdate /AHB_tb_read_write_single/clk
add wave -noupdate /AHB_tb_read_write_single/interrupt_need_res
add wave -noupdate /AHB_tb_read_write_single/rst_n
add wave -noupdate /AHB_tb_read_write_single/start_program
add wave -noupdate /AHB_tb_read_write_single/stop_streaming
add wave -noupdate -divider {CU signals}
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Addr
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/avilable_res
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Burst_en
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Burst_length
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Burst_length_known
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Data
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/Data_size
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/inc_Nwrap
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/RData
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/req_data
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/send_data
add wave -noupdate /AHB_tb_read_write_single/DUT/CU0/stop_burst
add wave -noupdate -divider {Master signals}
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HADDR
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HBURST
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HRDATA
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HReady
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HSIZE
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HTRANS
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/HWDATA
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/next_op_avilable
add wave -noupdate /AHB_tb_read_write_single/DUT/MASTER0/RData
add wave -noupdate -divider {Slave signals}
add wave -noupdate /AHB_tb_read_write_single/DUT/SLAVE0/addr_reg
add wave -noupdate /AHB_tb_read_write_single/DUT/SLAVE0/HRDATA
add wave -noupdate /AHB_tb_read_write_single/DUT/SLAVE0/HREADYOUT
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {125018 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {6601 ps} {138673 ps}
