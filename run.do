# ====================================================
# QuestaSim DO file - Compile Only
# ====================================================

# Clean old libraries
vdel -all
vlib work
vmap work work

# ====================================================
# Compile RTL
# ====================================================
vlog memory.sv +cover -covercells

# ====================================================
# Compile Testbench Files
# ====================================================
vlog -sv mem_if.sv
vlog -sv my_package.sv
vlog -sv tb_top.sv

#======================================================
# simulate 
#======================================================
vsim -voptargs=+acc work.mem_testbench
#add wave *
coverage save top.ucdb -onexit -du work.alu
run -all
#return
quit -sim

#vcover report top.ucdb -details -annotate -all -output coverage_rpt.txt