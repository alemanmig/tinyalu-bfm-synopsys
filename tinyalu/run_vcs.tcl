# run_vcs.tcl — Script UCLI para Synopsys VCS
# Equivalente al run.do de Xcelium pero en sintaxis UCLI/TCL de VCS

# Abrir base de datos de formas de onda en formato VPD
dump -file dump.vpd -type VPD

# Capturar todas las señales de toda la jerarquía
dump -add / -depth 0

# Correr hasta $finish
run

quit
