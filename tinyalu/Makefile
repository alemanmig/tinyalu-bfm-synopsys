###############################################################################
# Makefile — TinyALU BFM Testbench  |  Synopsys VCS
#
# Flujo: setup → vhdlan → vlogan → vcs (elab+link) → ./simv (sim)
#
# Uso:
#   make          → setup + compila VHDL + compila SV + elabora + simula
#   make sim_cov  → ídem con cobertura + reporte urg
#   make cov      → reporte urg sobre simv.vdb existente
#   make waves    → abre DVE/Verdi con dump.vpd grabado
#   make clean    → borra artefactos generados
###############################################################################

# ---------------------------------------------------------------------------
# Herramientas VCS
# ---------------------------------------------------------------------------
VHDLAN  := vhdlan
VLOGAN  := vlogan
VCS     := vcs
URG     := urg

# ---------------------------------------------------------------------------
# Directorios y nombres
# ---------------------------------------------------------------------------
DUT_DIR   := tinyalu_dut
WORK      := work
TOP       := top
SIMV      := simv
SIMV_COV  := simv_cov
WAVES_VPD := dump.vpd
COV_DB    := simv.vdb
COV_RPT   := coverage_report

# Archivo de configuración de bibliotecas (equivalente a cds.lib en Xcelium)
SETUP_FILE := synopsys_sim.setup

# ---------------------------------------------------------------------------
# Archivos VHDL del DUT  (orden de compilación: sub-bloques antes del top)
# ---------------------------------------------------------------------------
VHDL_SRCS := \
    $(DUT_DIR)/single_cycle_add_and_xor.vhd \
    $(DUT_DIR)/three_cycle_mult.vhd          \
    $(DUT_DIR)/tinyalu.vhd

# ---------------------------------------------------------------------------
# Archivos SystemVerilog del testbench
# ---------------------------------------------------------------------------
SV_SRCS := \
    tinyalu_pkg.sv \
    tinyalu_bfm.sv \
    scoreboard.sv  \
    coverage.sv    \
    tester.sv      \
    top.sv

# ---------------------------------------------------------------------------
# Opciones de compilación VHDL
# ---------------------------------------------------------------------------
# -vhdl08  → estándar VHDL-2008 (cambiar a -vhdl93 si el DUT es VHDL-93 puro)
VHDLAN_OPTS := -vhdl93 \
               -work $(WORK)

# ---------------------------------------------------------------------------
# Opciones de compilación SystemVerilog
# ---------------------------------------------------------------------------
VLOGAN_OPTS := -sverilog \
               -work $(WORK)

# ---------------------------------------------------------------------------
# Opciones de elaboración + linkado (vcs genera el binario ./simv)
# ---------------------------------------------------------------------------
VCS_ELAB_OPTS := -full64                  \
                 -timescale=1ns/1ps       \
                 -debug_access+all        \
                 -o $(SIMV)              \
                 $(WORK).$(TOP)

VCS_ELAB_COV_OPTS := -full64                       \
                     -timescale=1ns/1ps            \
                     -debug_access+all             \
                     -cm line+tgl+branch+fsm       \
                     -o $(SIMV_COV)               \
                     $(WORK).$(TOP)

# ---------------------------------------------------------------------------
# Opciones de simulación (./simv)
# ---------------------------------------------------------------------------
# -ucli -do run_vcs.tcl  → TCL para grabar formas de onda y lanzar la sim
SIMV_OPTS     := -ucli -do run_vcs.tcl \
                 -l sim.log

SIMV_COV_OPTS := -ucli -do run_vcs.tcl        \
                 -cm line+tgl+branch+fsm       \
                 -cm_dir $(COV_DB)            \
                 -cm_name test               \
                 -l sim_cov.log

# ---------------------------------------------------------------------------
# Opciones del generador de reportes de cobertura
# ---------------------------------------------------------------------------
URG_OPTS := -dir $(COV_DB)    \
            -format text       \
            -report $(COV_RPT)

# ---------------------------------------------------------------------------
# Targets
# ---------------------------------------------------------------------------
.PHONY: all setup compile_vhdl compile_sv elab sim sim_cov elab_cov \
        cov waves clean help

all: sim

# ---------------------------------------------------------------------------
# 0. Crear synopsys_sim.setup y el directorio de biblioteca
# ---------------------------------------------------------------------------
setup: $(SETUP_FILE) $(WORK)

$(SETUP_FILE):
	@echo ">>> Generando $(SETUP_FILE)..."
	@printf 'WORK > DEFAULT\nDEFAULT : ./$(WORK)\n' > $(SETUP_FILE)

$(WORK):
	@echo ">>> Creando directorio de biblioteca '$(WORK)'..."
	mkdir -p $(WORK)

# ---------------------------------------------------------------------------
# 1. Compilar VHDL con vhdlan
# ---------------------------------------------------------------------------
compile_vhdl: setup
	@echo ">>> Compilando VHDL..."
	$(VHDLAN) $(VHDLAN_OPTS) $(VHDL_SRCS)

# ---------------------------------------------------------------------------
# 2. Compilar SystemVerilog con vlogan
# ---------------------------------------------------------------------------
compile_sv: compile_vhdl
	@echo ">>> Compilando SystemVerilog..."
	$(VLOGAN) $(VLOGAN_OPTS) $(SV_SRCS)

# ---------------------------------------------------------------------------
# 3a. Elaborar (sin cobertura) → genera ./simv
# ---------------------------------------------------------------------------
elab: compile_sv
	@echo ">>> Elaborando..."
	$(VCS) $(VCS_ELAB_OPTS)

# ---------------------------------------------------------------------------
# 4a. Simular
# ---------------------------------------------------------------------------
sim: elab
	@echo ">>> Simulando..."
	./$(SIMV) $(SIMV_OPTS)

# ---------------------------------------------------------------------------
# 3b. Elaborar con cobertura → genera ./simv_cov
# ---------------------------------------------------------------------------
elab_cov: compile_sv
	@echo ">>> Elaborando con cobertura..."
	$(VCS) $(VCS_ELAB_COV_OPTS)

# ---------------------------------------------------------------------------
# 4b. Simular con cobertura + reporte urg
# ---------------------------------------------------------------------------
sim_cov: elab_cov
	@echo ">>> Simulando con cobertura..."
	./$(SIMV_COV) $(SIMV_COV_OPTS)
	@echo ">>> Generando reporte de cobertura con urg..."
	$(URG) $(URG_OPTS)
	@echo ">>> Reporte guardado en $(COV_RPT)/"

# ---------------------------------------------------------------------------
# Reporte de cobertura sobre un simv.vdb existente
# ---------------------------------------------------------------------------
cov:
	@echo ">>> Generando reporte de cobertura..."
	$(URG) $(URG_OPTS)

# ---------------------------------------------------------------------------
# Abrir formas de onda
#   · Con Verdi (VCS 2019+): verdi -vpd dump.vpd
#   · Con DVE   (legacy)   : dve -vpd dump.vpd
# ---------------------------------------------------------------------------
waves:
	@echo ">>> Abriendo formas de onda..."
	@if command -v verdi >/dev/null 2>&1; then \
	    verdi -vpd $(WAVES_VPD) &; \
	else \
	    dve -vpd $(WAVES_VPD) &; \
	fi

# ---------------------------------------------------------------------------
# Limpieza
# ---------------------------------------------------------------------------
clean:
	@echo ">>> Limpiando artefactos..."
	rm -rf $(WORK) $(SIMV) $(SIMV_COV) $(SIMV).daidir $(SIMV_COV).daidir \
	       $(SETUP_FILE) $(WAVES_VPD) $(COV_DB) $(COV_RPT) \
	       csrc/ vc_hdrs.h ucli.key inter.vpd \
	       *.log *.fsdb *.vpd *.vdb AN.DB \
	       .vcs/ vcs.filelist

# ---------------------------------------------------------------------------
# Ayuda
# ---------------------------------------------------------------------------
help:
	@echo ""
	@echo "  Targets disponibles:"
	@echo "    make          → compile VHDL → compile SV → elab → sim"
	@echo "    make sim_cov  → compile → elab con coverage → sim → reporte urg"
	@echo "    make cov      → reporte urg sobre simv.vdb existente"
	@echo "    make waves    → abre Verdi/DVE con dump.vpd"
	@echo "    make clean    → borra todos los artefactos"
	@echo ""
